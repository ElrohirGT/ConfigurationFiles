{config, ...}: {
  # imports = [
  #   ({lib, ...}: {
  #     options.services.podman.containers = lib.mkOption {
  #       type = lib.types.attrsOf (
  #         lib.types.submodule ({...}: {
  #           extraConfig.Unit = {
  #             Wants = ["sops-nix.service"];
  #             After = ["sops-nix.service"];
  #           };
  #         })
  #       );
  #     };
  #   })
  # ];

  config.nps = {
    hostIP4Address = "0.0.0.0";
    hostUid = 1000;
    storageBaseDir = "${config.home.homeDirectory}/stacks";
    externalStorageBaseDir = "${config.home.homeDirectory}/external";

    stacks = {
      # blocky = {
      #   enable = true;
      #   enableGrafanaDashboard = true;
      #   enablePrometheusExport = true;
      # };

      # crowdsec = {
      #   enable = true;
      # };

      socket-proxy.enable = true;

      homepage.enable = true;

      immich = {
        enable = true;
        # oidc = {
        #   enable = true;
        #   clientSecretFile = config.sops.secrets."immich/authelia_client_secret".path;
        #   clientSecretHash = "$pbkdf2-sha512$310000$CmFYHZTQ0aMd9P/RaFJjrw$7Mht0oY97PDzdLP6GbEKB1dZ1ZQeL66TjrfhjyV0sWOtGKDxkyTcUFfIEh/bzPKM2Bs4.BCmZZWkYiKZ2E0T5Q";
        # };
        # db.passwordFile = config.sops.secrets."immich/db_password".path;
      };

      monitoring.enable = true;

      paperless = {
        enable = true;
        # adminProvisioning = {
        #   username = "admin";
        #   email = "admin@example.com";
        #   passwordFile = config.sops.secrets."paperless/admin_password".path;
        # };
        # oidc = {
        #   enable = true;
        #   clientSecretFile = config.sops.secrets."paperless/authelia_client_secret".path;
        #   clientSecretHash = "$pbkdf2-sha512$310000$wUGniL1V/2bHarMRgE4GQQ$NeJhO.8afkZ7aYJQ5l9f5FfDwFp8dE8PWevkUYdvxP69zieO1kdEIX4xe2UCQvLsAd7pWmwwQgyypbkXQya7FQ";
        # };
        # secretKeyFile = config.sops.secrets."paperless/secret_key".path;
        # db = {
        #   passwordFile = config.sops.secrets."paperless/db_password".path;
        # };
      };
    };
  };
}
