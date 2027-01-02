{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.branding;
  cliPython = pkgs.python3.withPackages (import ../../lib/cli-python-packages.nix);
  attentionDir = "${config.mySystem.mcpServers.repoPath}/.agents/attention";
  ourosCliPkg = pkgs.stdenvNoCC.mkDerivation {
    pname = "ouros-cli-suite";
    version = "1.0.0";
    nativeBuildInputs = [pkgs.makeWrapper];
    dontUnpack = true;
    installPhase = ''
      mkdir -p "$out/bin" "$out/share/ouros"
      cat > "$out/bin/ouros-merge-train" <<EOF
      #! ${pkgs.runtimeShell}
      export PATH="${lib.makeBinPath [pkgs.gh pkgs.git]}:\$PATH"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/governance/ouros-merge-train} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-merge-train"
      cat > "$out/bin/ouros-preflight" <<EOF
      #!${pkgs.bash}/bin/bash
      export PATH="${lib.makeBinPath [pkgs.python3 pkgs.git pkgs.bash]}:\$PATH"
      exec python3 ${../../../scripts/governance/ouros-preflight} "\$@"
      EOF
      chmod +x "$out/bin/ouros-preflight"
      makeWrapper ${pkgs.python3}/bin/python3 "$out/bin/ouros-vault-offload" \
        --add-flags "${../../../scripts/ai/ouros-vault-offload}" \
        --prefix PATH : ${lib.makeBinPath [pkgs.git pkgs.zstd pkgs.python3]}
      install -m 0755 ${../../../scripts/system/ouros-acquire} "$out/bin/ouros-acquire"
      install -m 0755 ${../../../scripts/governance/ouros-authority-prove} "$out/bin/ouros-authority-prove"
      install -Dm644 ${../../../formal/ouros-authority/Authority.lean} "$out/share/ouros/Authority.lean"
      patchShebangs "$out/bin/ouros-authority-prove"
      patchShebangs "$out/bin/ouros-acquire"
      cat > "$out/bin/ouros-conformal-gate" <<EOF
      #!${pkgs.bash}/bin/bash
      export PATH="$out/bin:${lib.makeBinPath [pkgs.python3 pkgs.bash pkgs.git pkgs.coreutils pkgs.ripgrep pkgs.gnugrep pkgs.gnused pkgs.findutils pkgs.jq]}:\$PATH"
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/ai/ouros-conformal-gate} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-conformal-gate"
      cat > "$out/bin/ouros-grade" <<EOF
      #!${pkgs.bash}/bin/bash
      export PATH="$out/bin:${lib.makeBinPath [pkgs.python3 pkgs.bash pkgs.git pkgs.coreutils pkgs.ripgrep pkgs.gnugrep pkgs.gnused pkgs.findutils pkgs.jq]}:\$PATH"
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/system/ouros-grade} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-grade"
      install -m 0755 ${../../../scripts/ai/ouros-workspace-dispatch} "$out/bin/ouros-workspace-dispatch"
      patchShebangs "$out/bin/ouros-workspace-dispatch"
      install -m 0755 ${../../../scripts/security/ouros-cbom-audit} "$out/bin/ouros-cbom-audit"
      patchShebangs "$out/bin/ouros-cbom-audit"
      install -Dm644 ${../../../config/acquire-catalog.json} "$out/share/ouros/acquire-catalog.json"
      install -m 0755 ${../../../scripts/system/ouros} "$out/bin/ouros"
      cat > "$out/bin/ouros-closure-scan" <<EOF
      #!${pkgs.bash}/bin/bash
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/security/ouros-closure-scan} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-closure-scan"
      ln -sf ouros-closure-scan "$out/bin/aq-closure-scan"
      install -m 0755 ${../../../scripts/system/ouros-review-escape} "$out/bin/ouros-review-escape"
      install -m 0755 ${../../../scripts/system/ouros-live-flush} "$out/bin/ouros-live-flush"
      install -m 0755 ${../../../scripts/system/ouros-proto-sync} "$out/bin/ouros-proto-sync"
      install -m 0755 ${../../../scripts/system/ouros-welcome} "$out/bin/ouros-welcome"
      install -m 0755 ${../../../scripts/system/ouros-starter} "$out/bin/ouros-starter"
      install -m 0755 ${../../../scripts/security/ouros-sanitize} "$out/bin/ouros-sanitize"
      install -m 0755 ${../../../scripts/security/ouros-exploit-closure-rehearsal} "$out/bin/ouros-exploit-closure-rehearsal"
      install -m 0755 ${../../../scripts/security/ouros-privacy-optout} "$out/bin/ouros-privacy-optout"
      install -m 0755 ${../../../scripts/security/ouros-confinement-profile-check} "$out/bin/ouros-confinement-profile-check"
      install -Dm644 ${../../../dashboard/backend/api/routes/utcp.py} "$out/dashboard/backend/api/routes/utcp.py"
      install -Dm755 ${../../../scripts/system/ouros-utcp-export} "$out/libexec/ouros-utcp-export"
      cat > "$out/bin/ouros-utcp-export" <<EOF
      #!${pkgs.bash}/bin/bash
      export PATH="$out/bin:${lib.makeBinPath [pkgs.python3 pkgs.bash pkgs.git pkgs.coreutils pkgs.ripgrep pkgs.gnugrep pkgs.gnused pkgs.findutils pkgs.jq]}:\$PATH"
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-$out}"
      exec ${pkgs.python3}/bin/python3 "$out/libexec/ouros-utcp-export" "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-utcp-export"
      cat > "$out/bin/ouros-release-attest" <<EOF
      #!${pkgs.bash}/bin/bash
      export PATH="$out/bin:${lib.makeBinPath [pkgs.python3 pkgs.bash pkgs.git pkgs.coreutils pkgs.ripgrep pkgs.gnugrep pkgs.gnused pkgs.findutils pkgs.jq]}:\$PATH"
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/system/ouros-release-attest} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-release-attest"
      cat > "$out/bin/ouros-frontier-triage" <<EOF
      #!${pkgs.bash}/bin/bash
      export PATH="$out/bin:${lib.makeBinPath [pkgs.python3 pkgs.bash pkgs.git pkgs.coreutils pkgs.ripgrep pkgs.gnugrep pkgs.gnused pkgs.findutils pkgs.jq]}:\$PATH"
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/ai/ouros-frontier-triage} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-frontier-triage"
      install -m 0755 ${../../../scripts/governance/ouros-upgrade-diff-check} "$out/bin/ouros-upgrade-diff-check"
      install -m 0755 ${../../../scripts/security/ouros-web-api-hardening-check} "$out/bin/ouros-web-api-hardening-check"
      install -m 0755 ${../../../scripts/security/ouros-arena-isolation-check} "$out/bin/ouros-arena-isolation-check"
      install -m 0755 ${../../../scripts/security/ouros-defensive-commons-export} "$out/bin/ouros-defensive-commons-export"
      install -m 0755 ${../../../scripts/ai/ouros-checkpoint} "$out/bin/ouros-checkpoint"
      install -m 0755 ${../../../scripts/ai/ouros-recovery-owner} "$out/bin/ouros-recovery-owner"
      patchShebangs "$out/bin/ouros-recovery-owner" "$out/bin/ouros-checkpoint" "$out/bin/ouros-review-escape" "$out/bin/ouros-live-flush" \
        "$out/bin/ouros-welcome" "$out/bin/ouros-starter" \
        "$out/bin/ouros-exploit-closure-rehearsal" "$out/bin/ouros-confinement-profile-check" "$out/bin/ouros-privacy-optout" \
        "$out/bin/ouros-upgrade-diff-check" "$out/bin/ouros-web-api-hardening-check" \
        "$out/bin/ouros-arena-isolation-check" "$out/bin/ouros-defensive-commons-export"
      install -m 0755 ${../../../scripts/system/ouros-update} "$out/bin/ouros-update"
      install -m 0755 ${../../../scripts/system/ouros-boot-verify} "$out/bin/ouros-boot-verify"
      install -m 0755 ${../../../scripts/governance/ouros-state-verify} "$out/bin/ouros-state-verify"
      install -m 0755 ${../../../scripts/system/ouros-update-available} "$out/bin/ouros-update-available"
      install -m 0755 ${../../../scripts/system/ouros-menu} "$out/bin/ouros-menu"
      install -m 0755 ${../../../scripts/system/ouros-credits} "$out/bin/ouros-credits"
      mkdir -p "$out/share/ouros/credits"
      cp ${../../../flake.lock} "$out/share/ouros/credits/flake.lock"
      cp ${../../../nix/pins/nvfetcher.toml} "$out/share/ouros/credits/nvfetcher.toml"
      install -m 0755 ${../../../scripts/system/ouros-keybindings} "$out/bin/ouros-keybindings"
      install -m 0755 ${../../../scripts/system/ouros-screensaver} "$out/bin/ouros-screensaver"
      install -m 0755 ${../../../scripts/system/ouros-spinner} "$out/bin/ouros-spinner"
      install -m 0755 ${../../../scripts/system/ouros-dns} "$out/bin/ouros-dns"
      install -m 0755 ${../../../scripts/system/ouros-power} "$out/bin/ouros-power"
      install -m 0755 ${../../../scripts/system/aq-battery-mode} "$out/bin/aq-battery-mode"
      install -m 0755 ${../../../scripts/system/ouros-battery-mode} "$out/bin/ouros-battery-mode"
      install -m 0755 ${../../../scripts/system/ouros-init} "$out/bin/ouros-init"
      install -m 0755 ${../../../scripts/deploy/ouros-host-init} "$out/bin/ouros-host-init"
      mkdir -p "$out/share/ouros/host-init/_example"
      install -m 0755 ${../../../scripts/deploy/ouros-hw-profile} "$out/share/ouros/host-init/ouros-hw-profile"
      ln -sf ouros-hw-profile "$out/share/ouros/host-init/aq-hw-profile"
      cp ${../../../nix/hosts/_example/default.nix.sample} "$out/share/ouros/host-init/_example/default.nix.sample"
      cp ${../../../nix/hosts/_example/facts.nix.sample} "$out/share/ouros/host-init/_example/facts.nix.sample"
      cp ${../../../nix/hosts/_example/home.nix.sample} "$out/share/ouros/host-init/_example/home.nix.sample"
      install -m 0755 ${../../../scripts/system/ouros-doctor} "$out/bin/ouros-doctor"
      install -m 0755 ${../../../scripts/system/ouros-setup} "$out/bin/ouros-setup"
      install -m 0755 ${../../../scripts/system/ouros-waybar-weather} "$out/bin/ouros-waybar-weather"
      install -m 0755 ${../../../scripts/system/ouros-quickshell-telemetry} "$out/bin/ouros-quickshell-telemetry"
      install -m 0755 ${../../../scripts/system/ouros-notification-tap} "$out/bin/ouros-notification-tap"
      install -m 0755 ${../../../scripts/system/ouros-hud-switch} "$out/bin/ouros-hud-switch"
      ln -sf ouros-guard-fast "$out/bin/ouros-guard"
      ln -sf ouros-bwrap-sandbox "$out/bin/ouros-sandbox"
      ln -sf ouros-live-oracle "$out/bin/ouros-oracle"
      ln -sf ouros-owner-brief "$out/bin/ouros-brief"
      ln -sf ouros-model-bench "$out/bin/ouros-bench"

      scripts="$out/share/ouros/scripts/ai"
      mkdir -p "$scripts"
      cp -R ${../../../scripts/ai/lib} "$scripts/lib"
      install -m 0755 ${../../../scripts/ai/_aq-qa-bash} "$scripts/_aq-qa-bash"
      for cmd in workspace land alerts health-spider approve review reject defer rsi qa report hints resume session-start tracker; do
        command="aq-$cmd"
        if [ "$cmd" = tracker ]; then
          command=aq-pm-tracker
        fi
        case "$cmd" in
          alerts|rsi|health-spider)
            install -m 0755 "${../../../scripts/ai}/ouros-$cmd" "$scripts/ouros-$cmd"
            ;;
        esac
        source="${../../../scripts/ai}/$command"
        if [ -f "$source" ]; then
          install -m 0755 "$source" "$scripts/$command"
        fi
        cat > "$out/bin/ouros-$cmd" <<EOF
      #!/usr/bin/env bash
      repo="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      if [[ -z \''${ATTENTION_QUEUE_DIR:-} ]]; then
        export ATTENTION_QUEUE_DIR="\$repo/.agents/attention"
      fi
      export PYTHONPATH="$scripts/lib\''${PYTHONPATH:+:\$PYTHONPATH}"
      if [[ \$(id -u) -ne 0 && -x "\$repo/scripts/ai/$command" ]]; then
        exec "\$repo/scripts/ai/$command" "\$@"
      fi
      case "$cmd" in
        alerts|rsi|health-spider|reject|defer)
          exec "$scripts/$command" "\$@"
          ;;
      esac
      echo "ouros-$cmd: Ouros checkout not found at \$repo (set OUROS_REPO_ROOT or run as non-root user)" >&2
      exit 2
      EOF
        chmod 0755 "$out/bin/ouros-$cmd"
      done

      install -m 0755 ${../../../scripts/ai/ouros-research} "$out/bin/ouros-research"
      ln -sf ouros-research "$out/bin/aq-research"
      install -m 0755 ${../../../scripts/ai/ouros-skill-audit} "$out/bin/ouros-skill-audit"
      ln -sf ouros-skill-audit "$out/bin/aq-skill-audit"
      install -m 0755 ${../../../scripts/security/ouros-bwrap-sandbox} "$out/bin/ouros-bwrap-sandbox"
      ln -sf ouros-bwrap-sandbox "$out/bin/aq-bwrap-sandbox"
      install -m 0755 ${../../../scripts/governance/ouros-guard-fast} "$out/bin/ouros-guard-fast"
      ln -sf ouros-guard-fast "$out/bin/aq-guard-fast"
      install -m 0755 ${../../../scripts/testing/ouros-vet} "$out/bin/ouros-vet"
      install -m 0755 ${../../../scripts/testing/ouros-live-oracle} "$out/bin/ouros-live-oracle"
      ln -sf ouros-live-oracle "$out/bin/aq-live-oracle"
      install -m 0755 ${../../../scripts/testing/ouros-dr-drill} "$out/bin/ouros-dr-drill"
      ln -sf ouros-dr-drill "$out/bin/aq-dr-drill"
      install -m 0755 ${../../../scripts/ai/ouros-alert-to-drop} "$out/bin/ouros-alert-to-drop"
      ln -sf ouros-alert-to-drop "$out/bin/aq-alert-to-drop"
      install -m 0755 ${../../../scripts/ai/ouros-notify-rsi-watch} "$out/bin/ouros-notify-rsi-watch"
      ln -sf ouros-notify-rsi-watch "$out/bin/aq-notify-rsi-watch"
      install -m 0755 ${../../../scripts/ai/ouros-boot-reconcile} "$out/bin/ouros-boot-reconcile"
      ln -s ouros-boot-reconcile "$out/bin/aq-boot-reconcile"
      install -m 0755 ${../../../scripts/ai/ouros-worktree-gc} "$out/bin/ouros-worktree-gc"
      ln -sf ouros-worktree-gc "$out/bin/aq-worktree-gc"
      install -m 0755 ${../../../scripts/ai/ouros-pkg-upgrade} "$out/bin/ouros-pkg-upgrade"
      ln -sf ouros-pkg-upgrade "$out/bin/aq-pkg-upgrade"
      cat > "$out/bin/ouros-llama-warm" <<'EOF'
      #!${pkgs.bash}/bin/bash
      export PYTHONPATH="${../../../ai-stack/mcp-servers}''${PYTHONPATH:+:$PYTHONPATH}"
      export HARNESS_GROUNDING_FILE="''${HARNESS_GROUNDING_FILE:-${../../../config/local-agent-grounding-micro.md}}"
      exec ${pkgs.python3}/bin/python3 ${../../../scripts/ai/ouros-llama-warm} "$@"
      EOF
      chmod 0755 "$out/bin/ouros-llama-warm"
      ln -sf ouros-llama-warm "$out/bin/aq-llama-warm"
      cat > "$out/bin/ouros-advisory-sync" <<EOF
      #!${pkgs.bash}/bin/bash
      export OUROS_REPO_ROOT="\''${OUROS_REPO_ROOT:-${config.mySystem.mcpServers.repoPath}}"
      export PYTHONPATH="$out/bin"
      exec ${cliPython}/bin/python3 ${../../../scripts/security/ouros-advisory-sync} "\$@"
      EOF
      chmod 0755 "$out/bin/ouros-advisory-sync"
      install -m 0644 ${../../../scripts/ai/lib/advisory_records.py} "$out/bin/advisory_records.py"
      install -m 0644 ${../../../scripts/ai/lib/advisory_origins.py} "$out/bin/advisory_origins.py"
      ln -sf ouros-advisory-sync "$out/bin/aq-advisory-sync"
      install -Dm 0644 ${../../../config/advisory-origins.json} "$out/share/ouros/config/advisory-origins.json"
      install -m 0755 ${../../../scripts/security/ouros-cred-radar} "$out/bin/ouros-cred-radar"
      install -m 0755 ${../../../scripts/security/aq-cred-radar} "$out/bin/aq-cred-radar"
      install -m 0755 ${../../../scripts/security/ouros-foundation-c-audit} "$out/bin/ouros-foundation-c-audit"
      ln -sf ouros-foundation-c-audit "$out/bin/aq-foundation-c-audit"
      install -m 0755 ${../../../scripts/security/ouros-owner-sign} "$out/bin/ouros-owner-sign"
      install -m 0755 ${../../../scripts/security/aq-owner-sign} "$out/bin/aq-owner-sign"
      install -m 0755 ${../../../scripts/deploy/ouros-backup-verify} "$out/bin/ouros-backup-verify"
      ln -sf ouros-backup-verify "$out/bin/aq-backup-verify"
      mkdir -p "$out/bin/lib" "$out/bin/lib/telemetry"
      install -m 0755 ${../../../scripts/ai/ouros-dev-tracker} "$out/bin/ouros-dev-tracker"
      ln -sf ouros-dev-tracker "$out/bin/aq-dev-tracker"
      install -m 0644 ${../../../scripts/ai/lib/dev_tracker.py} "$out/bin/lib/dev_tracker.py"
      install -m 0755 ${../../../scripts/ai/ouros-owner-brief} "$out/bin/ouros-owner-brief"
      ln -sf ouros-owner-brief "$out/bin/aq-owner-brief"
      install -m 0644 ${../../../scripts/ai/lib/owner_brief.py} "$out/bin/lib/owner_brief.py"
      install -m 0755 ${../../../scripts/ai/ouros-model-bench} "$out/bin/ouros-model-bench"
      ln -sf ouros-model-bench "$out/bin/aq-model-bench"
      install -m 0755 ${../../../scripts/ai/ouros-model-adopt} "$out/bin/ouros-model-adopt"
      ln -sf ouros-model-adopt "$out/bin/aq-model-adopt"
      install -m 0644 ${../../../scripts/ai/lib/model_registry.py} "$out/bin/lib/model_registry.py"
      mkdir -p "$out/share/ouros"
      install -m 0644 ${../../../config/model-registry.json} "$out/share/ouros/model-registry.json"
      install -m 0644 ${../../../scripts/ai/lib/attention_queue.py} "$out/bin/lib/attention_queue.py"
      install -m 0644 ${../../../scripts/ai/lib/nats_events.py} "$out/bin/lib/nats_events.py"
      install -m 0755 ${../../../scripts/ai/ouros-context-packet} "$out/bin/ouros-context-packet"
      ln -s ouros-context-packet "$out/bin/aq-context-packet"
      install -m 0644 ${../../../scripts/ai/lib/causal_context.py} "$out/bin/lib/causal_context.py"
      install -m 0755 ${../../../scripts/ai/ouros-temporal-run} "$out/bin/ouros-temporal-run"
      ln -s ouros-temporal-run "$out/bin/aq-temporal-run"
      install -m 0644 ${../../../scripts/ai/lib/temporal_runner.py} "$out/bin/lib/temporal_runner.py"
      install -m 0644 ${../../../scripts/ai/lib/durable_step_journal.py} "$out/bin/lib/durable_step_journal.py"
      install -m 0755 ${../../../scripts/ai/ouros-trajectory-collect} "$out/bin/ouros-trajectory-collect"
      ln -s ouros-trajectory-collect "$out/bin/aq-trajectory-collect"
      install -m 0644 ${../../../scripts/ai/lib/trajectory_collector.py} "$out/bin/lib/trajectory_collector.py"
      install -m 0755 ${../../../scripts/ai/ouros-replay-run} "$out/bin/ouros-replay-run"
      ln -s ouros-replay-run "$out/bin/aq-replay-run"
      install -m 0644 ${../../../scripts/ai/lib/tape_recorder.py} "$out/bin/lib/tape_recorder.py"
      install -m 0644 ${../../../ai-stack/mcp-servers/hybrid-coordinator/telemetry/otel_genai.py} "$out/bin/lib/telemetry/otel_genai.py"
      install -m 0755 ${../../../scripts/data/ouros-qdrant-optimize} "$out/bin/ouros-qdrant-optimize"
      ln -sf ouros-qdrant-optimize "$out/bin/aq-qdrant-optimize"
      install -m 0755 ${../../../scripts/deploy/ouros-hw-profile} "$out/bin/ouros-hw-profile"
      ln -sf ouros-hw-profile "$out/bin/aq-hw-profile"
      install -m 0755 ${../../../scripts/deploy/ouros-install-remote} "$out/bin/ouros-install-remote"
      ln -sf ouros-install-remote "$out/bin/aq-install-remote"
      mkdir -p "$out/share/ouros/opa"
      install -m 0755 ${../../../scripts/ai/ouros-autonomy} "$out/bin/ouros-autonomy"
      ln -s ouros-autonomy "$out/bin/aq-autonomy"
      install -m 0755 ${../../../scripts/ai/ouros-flywheels} "$out/bin/ouros-flywheels"
      ln -s ouros-flywheels "$out/bin/aq-flywheels"
      install -m 0644 ${../../../config/opa/autonomy-tiers.rego} "$out/share/ouros/opa/autonomy-tiers.rego"
      install -m 0755 ${../../../scripts/ai/ouros-race} "$out/bin/ouros-race"
      ln -s ouros-race "$out/bin/aq-race"
      install -m 0644 ${../../../scripts/ai/lib/speculative_race.py} "$out/bin/lib/speculative_race.py"
      install -m 0755 ${../../../scripts/system/aq-firmware} "$out/bin/aq-firmware"
      install -m 0755 ${../../../scripts/system/ouros-firmware} "$out/bin/ouros-firmware"
      install -m 0755 ${../../../scripts/ai/aq-voice} "$out/bin/aq-voice"
      install -m 0755 ${../../../scripts/security/ouros-redteam-drill} "$out/bin/ouros-redteam-drill"
      install -m 0755 ${../../../scripts/security/ouros-pi-redteam} "$out/bin/ouros-pi-redteam"
      ln -sf ouros-redteam-drill "$out/bin/aq-redteam-drill"
      install -m 0755 ${../../../scripts/ai/aq-mtp-autotune} "$out/bin/aq-mtp-autotune"
      install -m 0755 ${../../../scripts/ai/aq-win-harvest} "$out/bin/aq-win-harvest"
      install -m 0755 ${../../../scripts/ai/aq-scaffold} "$out/bin/aq-scaffold"
      install -m 0755 ${../../../scripts/ai/aq-lora-manager} "$out/bin/aq-lora-manager"
      install -m 0755 ${../../../scripts/ai/aq-inference-sweep} "$out/bin/aq-inference-sweep"
      install -m 0755 ${../../../scripts/security/ouros-landlock-probe} "$out/bin/ouros-landlock-probe"
      ln -sf ouros-landlock-probe "$out/bin/aq-landlock-probe"
      install -m 0755 ${../../../scripts/testing/aq-mutate-gate} "$out/bin/aq-mutate-gate"

      for bin in "$out"/bin/aq-*; do
        base=''${bin##*/}
        alias="$out/bin/ouros-''${base#aq-}"
        if [ ! -e "$alias" ] && [ ! -L "$alias" ]; then
          ln -s "$(basename "$bin")" "$alias"
        fi
      done
      patchShebangs "$out/bin" "$out/share/ouros/scripts"
    '';
  };
  ourosParityAliases = pkgs.runCommand "ouros-cli-parity-aliases" {} ''
    mkdir -p "$out/bin"
    for name in \
      activation-sign agent-send autonomous-improve autoresearch \
      cache-prewarm cache-warm capability-catalog-append capability-gap \
      capability-patch-apply capability-patch-prep capability-plan capability-promote \
      capability-remediate capability-stub chat collaborate \
      commit-agent commit-facts container-run context-bootstrap \
      context-card context-manage crowdsec-decision-delete federated-learning \
      feedback-loop gap-auto-remediate gap-import gaps \
      git-status-agent index insights integrity-scan \
      introspection-validate llama-debug llama-set-active-model llm-monitor \
      local-surface-scan memory meta-optimize \
      mine network-policy nft-dashboard operational-perspective \
      optimizer patterns prime prompt-eval \
      prsi-review rag-prewarm rate report-agent \
      runtime runtime-act runtime-diagnose runtime-plan \
      runtime-remediate session-zero skill-suggest slice-helper \
      system-act system-state tempest throttler \
      top tui-dashboard workflow \
    ; do
      wrapper="$out/bin/ouros-$name"
      printf '#!/bin/sh\nexec /run/current-system/sw/bin/aq-%s "$@"\n' "$name" > "$wrapper"
      chmod 0755 "$wrapper"
    done
  '';
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      ourosCliPkg
      ourosParityAliases
      pkgs.brightnessctl
      pkgs.nvd
      pkgs.nix-output-monitor
      pkgs.vhs
      pkgs.grim
    ];

    systemd.tmpfiles.rules = [
      "d /var/lib/ai-stack/flush 0750 ${config.mySystem.primaryUser} root -"
      "z /var/lib/ai-stack/flush/latest.json 0644 ${config.mySystem.primaryUser} root -"
      "d /var/lib/ouros-boot-verify 0750 ${config.mySystem.primaryUser} root -"
      "d /var/lib/ai-stack/autonomy 0755 root root -"
      "d /var/lib/ai-stack/races 0755 root root -"
    ];

    systemd.services.ouros-boot-verify = {
      description = "Ouros Atomic A/B Post-Boot Health Verification";
      after = [
        "multi-user.target"
        "command-center-dashboard-api.service"
        "ai-hybrid-coordinator.service"
        "llama-cpp.service"
      ];
      wantedBy = ["multi-user.target"];
      path = [pkgs.python3 ourosCliPkg];
      environment = {
        ATTENTION_QUEUE_DIR = attentionDir;
      };
      serviceConfig = {
        Type = "oneshot";
        Restart = "no";
        User = config.mySystem.primaryUser;
        StateDirectory = "ouros-boot-verify";
        ExecStart = "${ourosCliPkg}/bin/ouros-boot-verify --state-dir /var/lib/ouros-boot-verify";
        ExecStartPost = "-${pkgs.coreutils}/bin/timeout --kill-after=2s 120s ${ourosCliPkg}/bin/ouros-live-flush --json --write-receipt /var/lib/ai-stack/flush/latest.json";
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        LockPersonality = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        ReadWritePaths = [
          "-/var/lib/ouros"
          "/var/lib/ai-stack/flush"
          "/var/lib/ouros-boot-verify"
          "-${attentionDir}"
        ];
      };
    };
  };
}
