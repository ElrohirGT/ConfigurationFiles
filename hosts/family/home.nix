{
  config,
  pkgs,
  inputs,
  lib,
  ...
}: let
  my-python-packages = p:
    with p; [
      #       simpy
      #       autopep8
      #       numpy
      #       networkx
    ];
  vimRice = inputs.self.outputs.packages.${pkgs.system}.vim;
  vimRiceBin = "${inputs.self.outputs.packages.${pkgs.system}.vim}/bin/nvim";
in
  {
      nixpkgs = {
        config = {
          allowUnfree = true;
        };
      };

      # Home Manager needs a bit of information about you and the
      # paths it should manage.
      home.username = "losg";
      home.homeDirectory = "/home/losg";

      home.sessionVariables = {
        EDITOR = "${vimRiceBin}";
      };

      # This value determines the Home Manager release that your
      # configuration is compatible with. This helps avoid breakage
      # when a new Home Manager release introduces backwards
      # incompatible changes.
      #
      # You can update Home Manager without changing this value. See
      # the Home Manager release notes for a list of state version
      # changes in each release.
      home.stateVersion = "23.11";

      home.packages =
        [
          # Python
          (pkgs.python3.withPackages my-python-packages)

          # Installing the vim package from outputs
          vimRice
          pkgs.alejandra # nix formatter
          # pkgs.nixfmt # nix formatter
          pkgs.btop # Fancy process monitor
          # pkgs.gh # Github from the command line

          # pkgs.manix # Nix documentation searcher
          # pkgs.nix-index-unwrapped
          # pkgs.inxi # Get information about the system
          # pkgs.litecli # SQLite client in the terminal
          # pkgs.cloc # Program that counts lines of code

          pkgs.writedisk # Utility for creating bootable usb's

          pkgs.usbutils # lsusb and others

          # Kubernetes
          # pkgs.kubectl
          # pkgs.kind
          # pkgs.kubernetes-helm

          # Compression utilities
          pkgs.zip
          pkgs.unzip
          pkgs.rar
          pkgs.p7zip

          # VM utilities
          # pkgs.qemu
          # pkgs.virt-v2v

          pkgs.fd # find alternative
          pkgs.eza # ls alternative
          pkgs.zoxide # cd alternative
          pkgs.choose # select text between commands
          pkgs.rnr # Command line tool to batch rename files
          pkgs.gitui # Command line git client
          pkgs.rm-improved # rm command with trashbin
          pkgs.ripgrep # Search for a pattern recursively
          pkgs.cht-sh # CLI client for cht.sh, cheat sheets!
          # NOTE: Fails because of lsusb
          # pkgs.cope # Adds colors to terminal programs

          # Connect to android file system
          pkgs.go-mtpfs
          # pkgs.simple-mtpfs # Fast but also fails randomly and with no explanation
          # pkgs.jmtpfs # Slow garbage, fucking java

          pkgs.tldr # Summary of man pages
          # pkgs.scrcpy # Mirror android screen on desktop
          # pkgs.poppler-utils # For pdf utilities (EG: pdftoppm)
          # pkgs.ffmpeg # Video suite CLI utilities
          # pkgs.moreutils # Collection of the unix tools that nobody thought to write long ago when unix was young.
          # # pkgs.renameutils
          # pkgs.lighttpd # For git instaweb

          # Nix LSP
          pkgs.nixd
          pkgs.nix-output-monitor # Prettify the nix output!
        ];

      # Let Home Manager install and manage itself.
      programs.home-manager.enable = true;

      programs.bat.enable = true;
      # programs.pandoc.enable = true; # For converting between markup files (EG: md -> pdf)
      programs.fzf.enable = true;

      # Git config
      programs.git = {
        enable = true;
        settings = {
          user = {
            name = "ElrohirGT";
            email = "elrohirgt@gmail.com";
          };
          color = {
            ui = true;
            diff-highlight = {
              oldNormal = "red bold";
              oldHighlight = "red bold 52";
              newNormal = "green bold";
              newHighlight = "green bold 22";
            };
            diff = {
              meta = "11";
              frag = "magenta bold";
              func = "146 bold";
              commit = "yellow bold";
              old = "red bold";
              new = "green bold";
              whitespace = "red reverse";
            };
          };
        };
      };
      programs.git-cliff.enable = true;
      programs.diff-so-fancy.enable = true;

      # Firefox config
      programs.firefox = {
        enable = true;
        configPath = "${config.xdg.configHome}/mozilla/firefox";
        # package = null; # Firefox packages is installed through NixOS configuration.nix file
        profiles = {
          default = {
            name = "Personal";
            search = {
              force = true;
              default = "ddg";
              engines = {
                "Nix Packages" = {
                  urls = [
                    {
                      template = "https://search.nixos.org/packages";
                      params = [
                        {
                          name = "type";
                          value = "packages";
                        }
                        {
                          name = "query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];

                  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                  definedAliases = ["@np"];
                };

                "NixOS Wiki" = {
                  urls = [{template = "https://nixos.wiki/index.php?search={searchTerms}";}];
                  icon = "https://nixos.wiki/favicon.png";
                  updateInterval = 24 * 60 * 60 * 1000; # every day
                  definedAliases = ["@nw"];
                };

                "bing".metaData.hidden = true;
                "google".metaData.alias = "@g"; # builtin engines only support specifying one additional alias
              };
            };
          };
        };
      };

      # Bash Configuration
      programs.bash = {
        enable = true;
        bashrcExtra = ''
          # Changes the default node modules installation path
          export PATH=~/.npm-packages/bin:$PATH
          export NODE_PATH=~/.npm-packages/lib/node_modules
        '';
        initExtra = ''
          # Adds bindings to ctrl+f inside documents.
          bind '"\C-f":"D=$(fd -td -a \".*\" ~/Documents/ | fzf) && cd \"$D\" && tmux \C-M"'
          eval "$(zoxide init bash)"
        '';
        shellAliases = {
          e = "exit"; # Exit
          graph = "git log --oneline --graph"; # graph git log
          and = "android-studio > /dev/null 2>&1 &"; # Start android studio in background
          ls = "eza";
          cd = "z";
          rm = "rip";
          gup = "git commit -am 'feat: Update files' && git status";
          gs = "git status";
          gp = "git push";

          # Neovim aliases
          vi = "nix run github:ElrohirGT/ConfigurationFiles#vim";
          vim = "${vimRiceBin}";
          nvim = "${vimRiceBin}";
        };
      };
    }
