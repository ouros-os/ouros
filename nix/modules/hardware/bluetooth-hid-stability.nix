{
  config,
  lib,
  pkgs,
  ...
}: {
  # Keep Bluetooth HID peripherals (e.g. RD 75-1 keyboard, BT5.4 Mouse) active
  # across idle windows and disable USB autosuspend on the Realtek 0bda:4852
  # Bluetooth controller immediately on activation and on udev add/change.
  environment.etc."bluetooth/input.conf".source = lib.mkForce (
    pkgs.writeText "bluetooth-input.conf" "[General]\nIdleTimeout=0\nUserspaceHID=true\n"
  );

  hardware.bluetooth.settings.LE = {
    MinConnectionInterval = lib.mkDefault 6;
    MaxConnectionInterval = lib.mkDefault 15;
    ConnectionLatency = lib.mkDefault 0;
    ConnectionSupervisionTimeout = lib.mkDefault 600;
  };

  boot.extraModprobeConfig = ''
    options rtw89_core disable_ps_mode=y
  '';

  systemd.services.bluetooth.restartTriggers = [
    config.environment.etc."bluetooth/input.conf".source
  ];

  # Enable QMK udev rules for keyboard firmware flashing (DFU/STM32/RP2040/bootloaders).
  hardware.keyboard.qmk.enable = lib.mkDefault true;

  services.udev.extraRules = ''
    # Prevent Realtek 0bda:4852 Bluetooth controller USB autosuspend
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="4852", ATTR{power/control}="on", ATTR{power/autosuspend_delay_ms}="-1"
    # Prevent USB selective suspend on all USB HID interfaces (keyboards/mice/2.4GHz dongles)
    # to avoid dropped key-up packets / stuck key-repeat spam.
    ACTION=="add|change|bind", SUBSYSTEM=="usb", ATTR{bInterfaceClass}=="03", TEST=="../power/control", ATTR{../power/control}="on", ATTR{../power/autosuspend_delay_ms}="-1"
    # Keep xHCI USB host controllers out of PCI runtime suspend to avoid D3
    # wake/reset faults on attached Bluetooth and USB HID devices.
    ACTION=="add|change|bind", SUBSYSTEM=="pci", DRIVER=="xhci_hcd", ATTR{power/control}="on"
  '';

  # Install uaccess rule at priority 70 (strictly before 73-seat-late.rules, which
  # applies the active-seat ACL; services.udev.extraRules lands in 99-local.rules too late).
  services.udev.packages = lib.mkAfter [
    (pkgs.writeTextDir "etc/udev/rules.d/70-womier-via.rules" ''
      # Grant active-seat desktop user WebHID (/dev/hidraw*) access via systemd-logind uaccess
      # for VIA configurator (https://usevia.app/) on Womier / RDMCTMZT keyboards (VID 36b0).
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="36b0", MODE="0600", TAG+="uaccess"
    '')
  ];

  system.activationScripts.disableRealtekBtAutosuspend = {
    deps = [];
    text = ''
      for dev in /sys/bus/usb/devices/*; do
        [ -f "$dev/idVendor" ] && [ -f "$dev/idProduct" ] || continue
        vendor=$(cat "$dev/idVendor" 2>/dev/null || true)
        product=$(cat "$dev/idProduct" 2>/dev/null || true)
        if [ "$vendor" = "0bda" ] && [ "$product" = "4852" ]; then
          if [ -w "$dev/power/control" ]; then
            echo on > "$dev/power/control" 2>/dev/null || true
          fi
          if [ -w "$dev/power/autosuspend_delay_ms" ]; then
            echo -1 > "$dev/power/autosuspend_delay_ms" 2>/dev/null || true
          fi
        fi
      done
      # Apply USB HID autosuspend disable to already-attached HID devices
      for iface in /sys/bus/usb/devices/*:*; do
        [ -f "$iface/bInterfaceClass" ] || continue
        cls=$(cat "$iface/bInterfaceClass" 2>/dev/null || true)
        if [ "$cls" = "03" ]; then
          real_iface=$(readlink -f "$iface" 2>/dev/null || true)
          [ -n "$real_iface" ] || continue
          parent=$(dirname "$real_iface")
          [ -w "$parent/power/control" ] && echo on > "$parent/power/control" 2>/dev/null || true
          [ -w "$parent/power/autosuspend_delay_ms" ] && echo -1 > "$parent/power/autosuspend_delay_ms" 2>/dev/null || true
        fi
      done
      # Keep active xHCI PCI host controllers awake
      for hc in /sys/bus/pci/drivers/xhci_hcd/0000:*; do
        [ -w "$hc/power/control" ] && echo on > "$hc/power/control" 2>/dev/null || true
      done
    '';
  };
}
