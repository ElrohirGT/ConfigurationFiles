{
  config,
  lib,
  ...
}: let
  secrets = "${config.home.homeDirectory}/secrets";
in {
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
    hostIP4Address = "losg";
    hostUid = 1000;
    storageBaseDir = "${config.home.homeDirectory}/stacks";
    externalStorageBaseDir = "/mnt/media";
    # mediaStorageBaseDir = "/mnt/media";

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

      homepage = {
        enable = true;
        containers = {
          homepage = {
            extraEnv = {
              HOMEPAGE_ALLOWED_HOSTS = lib.mkForce "losg";
            };
            port = lib.mkForce "80:3000";
          };
        };
      };

      immich = {
        enable = true;
        # oidc = {
        #   enable = true;
        #   clientSecretFile = config.sops.secrets."immich/authelia_client_secret".path;
        #   clientSecretHash = "$pbkdf2-sha512$310000$CmFYHZTQ0aMd9P/RaFJjrw$7Mht0oY97PDzdLP6GbEKB1dZ1ZQeL66TjrfhjyV0sWOtGKDxkyTcUFfIEh/bzPKM2Bs4.BCmZZWkYiKZ2E0T5Q";
        # };
        # db.passwordFile = config.sops.secrets."immich/db_password".path;
        db.passwordFile = "${secrets}/immich_db_password";
        containers = {
          immich.alloy.enable = true;
          immich-machine-learning.alloy.enable = true;
          immich-db.alloy.enable = true;
        };
      };

      monitoring = {
        enable = true;
        grafana.settings = {
          server.http_port = 3030; # Currently 3000 is for homepage!
        };
        containers.grafana.port = lib.mkForce 3030;
      };

      streaming = {
        enable = true; # Jellyfin, Sonarr, Radarr, Bazarr, qBittorrent, Prowlarr
        cleanarr.enable = true;
        # maintainerr.enable = true;
        # seerr.enable = true; # optional, for media requests
      };

      qbittorrent = {
        gluetun = {
          enable = false;
          # vpnProvider = "mullvad"; # change to your provider
          # wireguardPrivateKeyFile = "${secrets}/wireguard_private_key";
          # wireguardAddressesFile = "${secrets}/wireguard_addresses"; # if your provider needs it
        };

        containers = {
          qbittorrent = {
            environment.WEBUI_PORT = lib.mkForce 8081;
            port = lib.mkForce "8081:8081";
            # ports = lib.mkForce []; # it shares Gluetun's network, so publish there
          };
          # also stops publishing Gluetun's HTTP proxy (8888) to your LAN
          # gluetun.ports = lib.mkForce ["8081:8081"];
        };
      };

      omnitools = {
        enable = true;
        containers = {
          omnitools = {
            alloy.enable = true;
            port = lib.mkForce "3000:80";
          };
        };
      };

      tandoor = {
        enable = true;

        secretKeyFile = "${secrets}/tandoor_secret";
        db.passwordFile = "${secrets}/tandoor_db_password";

        containers = {
          tandoor = {
            alloy.enable = true;
            port = lib.mkForce "3300:80"; # replaces the `ports` line
            extraEnv = {
              ALLOWED_HOSTS = lib.mkForce "losg"; # hostname only, no port
              # https://docs.tandoor.dev/system/configuration/#default-permissions
              SOCIAL_DEFAULT_ACCESS = 1;
              SOCIAL_DEFAULT_GROUP = "user";
            };
          };
        };
      };

      outline = {
        enable = true;

        secretKeyFile = "${secrets}/outline_secret";
        utilsSecretFile = "${secrets}/outline_utils_secret";
        db.passwordFile = "${secrets}/outline_db_password";
        extraEnv.FORCE_HTTPS = "false"; # you're serving plain HTTP
        # extraEnv = {
        #   SMTP_HOST = "smtp.gmail.com";
        #   SMTP_PORT = 465;
        #   SMTP_SECURE = true;
        #   SMTP_USERNAME = "losgalanesdonis@gmail.com";
        #   SMTP_PASSWORD.fromFile = "${secrets}/outline_gmail_password";
        #   SMTP_FROM_EMAIL = "Outline <losgalanesdonis@gmail.com>";
        # };
        containers = {
          outline = {
            alloy.enable = true;
            port = lib.mkForce "3200:3000";
          };
        };
      };

      excalidash = {
        enable = true;
        jwtSecretFile = "${secrets}/excalidash_jwt";
        csrfSecretFile = "${secrets}/excalidash_csrf";
        extraEnv.AUTH_MODE = "local";
        containers = {
          excalidash.alloy.enable = true;
          excalidash-backend.alloy.enable = true;
        };
      };

      adventurelog = {
        enable = true;
        secretKeyFile = "${secrets}/adventurelog_secret_key";
        db.passwordFile = "${secrets}/adventurelog_db_password";
        # adminProvisioning.enable = false;
        adminProvisioning = {
          username = "losg";
          email = "losgalanesdonis@gmail.com";
          passwordFile = "${secrets}/adventurelog_admin_password";
        };
        # oidc = {
        #   registerClient = true;
        #   clientSecretHash = "$pbkdf2-sha512$...";
        # };
        containers = {
          adventurelog-backend = {
            alloy.enable = true;
            port = lib.mkForce "8100:80";
            ports = lib.mkForce ["0.0.0.0:8100:80"];
            extraEnv = {
              GOOGLE_MAPS_API_KEY.fromFile = "${secrets}/adventurelog_googlemaps_key";
            };
            environment = {
              FRONTEND_URL = lib.mkForce "http://losg:3100";
              PUBLIC_URL = lib.mkForce "http://losg:8100";
              CSRF_TRUSTED_ORIGINS = lib.mkForce "http://losg:3100,http://losg:8100,http://losg:2283";
            };
          };
          adventurelog-db.alloy.enable = true;
          adventurelog-web = {
            alloy.enable = true;
            port = lib.mkForce "3100:3000";
            ports = lib.mkForce ["0.0.0.0:3100:3000"];
            environment = {
              ORIGIN = lib.mkForce "http://losg:3100";
            };
          };
        };
      };
    };
  };
}
