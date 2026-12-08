{ config, lib, pkgs, ... }:

let
  forge = config.services.forgejo;
  runner = config.services.forgejo-runner;
  runnerToken = "/etc/forgejo-runner/token";
  runnerUuid = "/etc/forgejo-runner/uuid";
in
{
  # Make the matching CLI available for local account administration.
  environment.systemPackages = [ forge.package ];

  services.forgejo = {
    enable = true;
    database.type = "sqlite3";
    lfs.enable = true;
    settings = {
      server = {
        DOMAIN = "127.0.0.1";
        HTTP_ADDR = "127.0.0.1";
        HTTP_PORT = 8929;
        DISABLE_SSH = true;
      };
      service = {
        DISABLE_REGISTRATION = true;
        REQUIRE_SIGNIN_VIEW = true;
      };
      repository.DEFAULT_PRIVATE = "private";
      actions.ENABLED = true;
    };
    dump = {
      enable = true;
      interval = "04:15";
      age = "7d";
    };
  };

  services.forgejo-runner.instances.forgejo = {
    enable = true;
    secrets.server.connections.default.token_url = runnerToken;
    settings = {
      server.connections.default = {
        url = forge.settings.server.ROOT_URL;
        uuid = "@RUNNER_UUID@";
        token = null;
      };
      runner.capacity = 1;
      runner.labels = [ "debian-bookworm:docker://docker.io/library/node:22-bookworm" ];
      container = {
        # Jobs need loopback access to the forge for checkout and artifacts.
        network = "host";
        docker_host = "-";
        privileged = false;
      };
    };
  };

  systemd.tmpfiles.rules = [ "d /etc/forgejo-runner 0700 root root -" ];
  systemd.services.forgejo-runner-forgejo = {
    after = [ "forgejo.service" ];
    unitConfig.ConditionFileNotEmpty = [ runnerUuid runnerToken ];
    environment.DOCKER_HOST = "unix:///run/podman/podman.sock";
    # Forgejo assigns the UUID after activation. Only the token has a file URL option.
    preStart = ''
      uuid=$(<"$CREDENTIALS_DIRECTORY/uuid")
      if ! [[ $uuid =~ ^[[:xdigit:]]{8}(-[[:xdigit:]]{4}){3}-[[:xdigit:]]{12}$ ]]; then
        echo "Invalid Forgejo runner UUID in ${runnerUuid}" >&2
        exit 1
      fi
      ${pkgs.gnused}/bin/sed "s/@RUNNER_UUID@/$uuid/g" ${runner.instances.forgejo.configFile} > "$RUNTIME_DIRECTORY/config.yaml"
    '';
    serviceConfig = {
      LoadCredential = [ "uuid:${runnerUuid}" ];
      RuntimeDirectory = "forgejo-runner-forgejo";
      ExecStart = lib.mkForce "${lib.getExe runner.package} daemon --config %t/forgejo-runner-forgejo/config.yaml";
    };
  };
}
