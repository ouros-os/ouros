{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.mySystem;
  ports = cfg.ports;
  helpCenterPkg =
    pkgs.runCommand "ouros-help-center" {
      buildInputs = [pkgs.python3];
    } ''
      install -Dm755 ${../../../scripts/ai/aq-help-center} "$out/bin/aq-help-center"
      substituteInPlace "$out/bin/aq-help-center" \
        --replace-fail 'REPO_ROOT = HERE.parents[1]' 'REPO_ROOT = Path(os.environ["OUROS_REPO_ROOT"])'
      patchShebangs "$out/bin"
    '';
in {
  options.mySystem.services.helpCenter = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable the Ouros Help Center, user manual, and training service.";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 8890;
      description = "Port to serve Ouros Help Center.";
    };
  };

  config = lib.mkIf (cfg.services.helpCenter.enable) {
    systemd.services.aq-help-center = {
      description = "Ouros Interactive Help Center & Training Manual";
      wantedBy = ["multi-user.target"];
      after = ["network.target"];
      environment = {
        DASHBOARD_PORT = toString ports.commandCenterApi;
        LLAMA_PORT = toString ports.llamaCpp;
        OUROS_REPO_ROOT = cfg.mcpServers.repoPath;
        AQ_USAGE_LEDGER = "${cfg.mcpServers.repoPath}/.agents/telemetry/aq-usage.jsonl";
        PYTHONPATH = "${cfg.mcpServers.repoPath}/scripts/ai";
      };
      serviceConfig = {
        Type = "simple";
        User = cfg.primaryUser;
        WorkingDirectory = "${cfg.mcpServers.repoPath}";
        ExecStart = "${helpCenterPkg}/bin/aq-help-center --port ${toString cfg.services.helpCenter.port} --no-open";
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };
  };
}
