{
  config,
  pkgs,
  inputs,
  lib,
  hyprlandEnabled,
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
  lib.mkMerge [
    {
      nixpkgs = {
        config = {
          allowUnfree = true;
        };
      };

      # Home Manager needs a bit of information about you and the
      # paths it should manage.
      home.username = "elrohirgt";
      home.homeDirectory = "/home/elrohirgt";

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

      home.packages = let
        guiApps = [
          pkgs.qdirstat # See disk usage
          pkgs.dbeaver-bin # Access databases like postgresql and mysql
          # pkgs.sonic-pi # Do live music with programming! Broken :""""v !!!!!
          # pkgs.jetbrains.mps # Build domain specific languages with jetbrains
          # pkgs.rstudio
          pkgs.vscode-fhs
          pkgs.qbittorrent
          pkgs.kiwix # Download wikipedia or other wikies and read it offline.
          pkgs.postman
          # pkgs.mongodb-compass # Broken
          # pkgs.cherry-studio # LLM client with MCP support
          pkgs.usbview # USB viewer for Linux
          pkgs.keet # P2P Chat app
          # pkgs.libresprite # Pixel art app
          pkgs.krita # Art App
          pkgs.aseprite # Pixel art app
          pkgs.tiled # Pixel art map
          pkgs.pixieditor # Editor for 2D needs

          # Reference management
          pkgs.zotero

          # Art
          pkgs.kdePackages.kdenlive
          pkgs.obs-studio
          pkgs.pinta
          pkgs.gimp
          pkgs.blender
          # Broken for 24.11!
          # pkgs.cura
          # pkgs.freecad

          # General
          # pkgs.karere # Shitty whatsapp client
          pkgs.discord
          pkgs.zoom-us
          pkgs.obsidian
          pkgs.vlc
          pkgs.geeqie # For duplicate images detection
          pkgs.imv # For image viewing
          pkgs.mpv # For video viewing
          pkgs.onlyoffice-desktopeditors # For local word and other office docs
          pkgs.wireshark # For analyzing network protocols
          pkgs.parsec-bin # Remote desktop control
          # pkgs.anytype # OSS Notion
          # pkgs.ladybird # THE BASED BROWSER (Currently has a security vulnerability)
          pkgs.pavucontrol # Sound mixer
        ];

        terminalUtilities = [
          # Installing the vim package from outputs
          vimRice
          pkgs.alejandra # nix formatter
          pkgs.nixfmt # nix formatter
          pkgs.btop # Fancy process monitor
          pkgs.gh # Github from the command line

          pkgs.manix # Nix documentation searcher
          pkgs.nix-index-unwrapped
          pkgs.inxi # Get information about the system
          pkgs.litecli # SQLite client in the terminal
          pkgs.cloc # Program that counts lines of code

          pkgs.writedisk # Utility for creating bootable usb's

          pkgs.usbutils # lsusb and others

          # Kubernetes
          pkgs.kubectl
          pkgs.kind
          pkgs.kubernetes-helm

          # Compression utilities
          pkgs.zip
          pkgs.unzip
          pkgs.rar
          pkgs.p7zip

          # VM utilities
          pkgs.qemu
          pkgs.virt-v2v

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
          pkgs.scrcpy # Mirror android screen on desktop
          pkgs.poppler-utils # For pdf utilities (EG: pdftoppm)
          pkgs.ffmpeg # Video suite CLI utilities
          pkgs.moreutils # Collection of the unix tools that nobody thought to write long ago when unix was young.
          # pkgs.renameutils
          pkgs.lighttpd # For git instaweb

          # Nix LSP
          pkgs.nixd
          pkgs.nix-output-monitor # Prettify the nix output!
        ];

        bullshitApps = [
          pkgs.cmatrix
          pkgs.hollywood
          pkgs.genact
          pkgs.cool-retro-term
          pkgs.freenet
        ];

        programming = [
          # Python
          (pkgs.python3.withPackages my-python-packages)

          # Latex
          pkgs.texlive.combined.scheme-full
          pkgs.texlab

          # C#
          pkgs.unityhub
          pkgs.omnisharp-roslyn

          # Godot
          pkgs.godotPackages_4_6.godot

          # General
          pkgs.gdb
          pkgs.heaptrack
          pkgs.nix-prefetch-git
          pkgs.pkg-config
        ];
      in
        guiApps ++ programming ++ bullshitApps ++ terminalUtilities;

      # Let Home Manager install and manage itself.
      programs.home-manager.enable = true;

      programs.bat.enable = true;
      programs.pandoc.enable = true; # For converting between markup files (EG: md -> pdf)
      programs.fzf.enable = true;

      programs.wezterm = {
        enable = true;
        extraConfig = ''
          return {
          	color_scheme = 'Helios (base16)',
          	hide_tab_bar_if_only_one_tab = true,
          	window_padding = {
          		left = 0,
          		right = 0,
          		top = 0,
          		bottom = 0,
          	},
          }
        '';
      };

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
          universidad = {
            id = 1;
            name = "Universidad";
          };
          explorax = {
            id = 2;
            name = "ExploraX";
          };
        };
      };

      programs.superfile = {
        enable = true;
        hotkeys = {
          ##############################################
          #                                            #
          #         Superfile vim-like Hotkeys         #
          #                                            #
          ##############################################

          #-- Maintainer: nonepork <https://github.com/nonepork>

          # This contains a hotkey config file for superfile, that"s themed around vim
          # controls! More details can be found at
          # https://superfile.dev/configure/custom-hotkeys/.

          ###############################################################################
          #                                Global hotkeys                               #
          ###############################################################################

          # Note: These hotkeys should be unique.

          #-- Basic Actions
          confirm = ["enter" ""];
          quit = ["ctrl+c" ""]; # a.k.a. "theprimeagen troller"
          cd_quit = ["Q" ""];

          #-- Navigation
          list_up = ["k" ""];
          list_down = ["j" ""];
          page_up = ["pgup" ""];
          page_down = ["pgdown" ""];

          #-- File Panel Controls
          create_new_file_panel = ["n" ""];
          close_file_panel = ["q" ""];
          next_file_panel = ["tab" ""];
          previous_file_panel = ["shift+tab" ""];
          split_file_panel = ["N" ""];
          toggle_file_preview_panel = ["f" ""];
          open_sort_options_menu = ["o" ""];
          toggle_reverse_sort = ["R" ""];

          #-- Focus Manipulation
          focus_on_process_bar = ["ctrl+p" ""];
          focus_on_sidebar = ["ctrl+s" ""];
          focus_on_metadata = ["ctrl+d" ""];

          #-- File/Dir Creation/Renaming
          file_panel_item_create = ["a" ""];
          file_panel_item_rename = ["r" ""];

          #-- Main File Operations
          copy_items = ["y" ""];
          cut_items = ["x" ""];
          paste_items = ["p" ""];
          delete_items = ["d" ""];
          permanently_delete_items = ["D" ""];

          #-- Archive Manipulation
          extract_file = ["ctrl+e" ""];
          compress_file = ["ctrl+a" ""];

          #-- Editor Actions
          open_file_with_editor = ["e" ""];
          open_current_directory_with_editor = ["E" ""];

          #-- Other Actions
          pinned_directory = ["P" ""];
          toggle_dot_file = ["." ""];
          change_panel_mode = ["m" ""];
          open_help_menu = ["?" ""];
          open_spf_prompt = [">" ""];
          open_command_line = [":" ""];
          open_zoxide = ["z" ""];
          copy_path = ["Y" ""];
          copy_present_working_directory = ["c" ""];
          toggle_footer = ["ctrl+f" ""];

          ###############################################################################
          #                                Typing hotkeys                               #
          ###############################################################################

          # Note: These hotkeys can override all hotkeys.

          confirm_typing = ["enter" ""];
          cancel_typing = ["esc" ""];

          ###############################################################################
          #                            Mode-Specific Hotkeys                            #
          ###############################################################################

          # Note: These hotkeys can conflict with other modes, but not with global
          # hotkeys.

          #-- Normal Mode Actions
          parent_directory = ["-" ""];
          search_bar = ["/" ""];

          #-- Selection Mode Actions
          file_panel_select_mode_items_select_down = ["J" ""];
          file_panel_select_mode_items_select_up = ["K" ""];
          file_panel_select_all_items = ["A" ""];
        };
      };

      # Tmux config
      programs.tmux = {
        enable = true;
        extraConfig = ''
           # https://old.reddit.com/r/tmux/comments/mesrci/tmux_2_doesnt_seem_to_use_256_colors/
           set -g default-terminal "xterm-256color"
           set -ga terminal-overrides ",*256col*:Tc"
           set -ga terminal-overrides '*:Ss=\E[%p1%d q:Se=\E[ q'
           set-environment -g COLORTERM "truecolor"

           # easy-to-remember split pane commands
          bind | split-window -h -c "#{pane_current_path}"
          bind - split-window -v -c "#{pane_current_path}"

          # Vim-like movement between panes
          bind -r k select-pane -U
          bind -r j select-pane -D
          bind -r h select-pane -L
          bind -r l select-pane -R
        '';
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

      programs.i3status-rust = {
        enable = true;
        bars = {
          default = {
            blocks = [
              {
                block = "disk_space";
                path = "/";
                info_type = "available";
                alert_unit = "GB";
                interval = 20;
                alert = 10.0;
                warning = 20.0;
                format = " $icon root: $available.eng(w:2) ";
              }
              {
                block = "memory";
                format = " $icon $mem_total_used_percents.eng(w:2) ";
                format_alt = " $icon_swap $swap_used_percents.eng(w:2) ";
              }
              {
                block = "cpu";
                interval = 1;
              }
              {
                block = "load";
                format = " $icon $1m ";
                interval = 1;
              }
              {
                block = "sound";
              }
              {
                block = "backlight";
              }
              {
                block = "time";
                format = " $timestamp.datetime(f:'%a %d/%m %R') ";
                interval = 60;
              }
              {
                block = "temperature";
                format = " $icon $average avg ";
                format_alt = " $icon $min min, $max max, $average avg ";
                interval = 10;
              }
              {
                block = "battery";
              }
            ];
            settings = {
              theme = {
                theme = "solarized-dark";
                overrides = {
                  idle_bg = "#710193";
                  idle_fg = "#abcdef";
                };
              };
              icons = {
                icons = "awesome4";
              };
            };
          };
        };
      };

      # Enable wallpaper software
      # services.random-background = {
      #   enable = true;
      #   imageDirectory = "%h/ConfigurationFiles/hosts/default/wallpapers";
      #   interval = "30m";
      # };

      home.file.".config/flameshot/flameshot.ini" = {
        enable = true;
        source = ../../flameshot/flameshot.ini;
      };
    }

    (
      if hyprlandEnabled
      then {
        # programs.ashell.enable = true;
        programs.hyprlock.enable = true;
        programs.hyprshot.enable = true;
        # programs.hypridle.enable = true;

        home.packages = [
          pkgs.hyprlauncher
          pkgs.hyprpaper
          pkgs.hyprpanel
          pkgs.hyprcursor
          pkgs.hyprpicker
          pkgs.rose-pine-hyprcursor
          pkgs.pulseaudio
        ];

        programs.hyprpanel = {
          enable = true;
          settings = {
            bar.launcher.autoDetectIcon = true;
            bar.workspaces.show_icons = false;
            bar.workspaces.showWsIcons = true;
            bar.workspaces.showApplicationIcons = true;
            bar.clock.format = "%a %b %d  %H:%M";
            theme.bar.buttons.media.enableBorder = false;
            bar.notifications.show_total = false;
            bar.notifications.hideCountWhenZero = false;
          };
        };
        # Hyprpanel profile picture
        home.file.".face.icon".source = ../../Profile.jpg;

        services.hyprpaper = {
          enable = true;
          settings = {
            ipc = "on";
            splash = false;
          };
        };

        wayland.windowManager.hyprland = {
          enable = true;
          # Eventually migrate to lua!
          # configType = "lua";
          configType = "hyprlang";
          settings = {
            "$mod" = "SUPER&SHIFT";

            env = "HYPRCURSOR_THEME,rose-pine-hyprcursor";

            input = {
              kb_layout = "latam";
              kb_variant = "";
              kb_options = "grp:alt_shift_toggle";
            };

            monitor = [
              "DP-1, 1920x1080@60, 0x0, 1"
              ", preferred, auto, 1"
            ];

            bind = let
              wlr-which-key = pkgs.callPackage ./modules/wlr-which-key.nix {
                yamlConfig = {
                  # Theming
                  font = "JetBrainsMono Nerd Font 12";
                  background = "#282828d0";
                  color = "#fbf1c7";
                  border = "#8ec07c";
                  separator = " ➜ ";
                  border_width = 2;
                  corner_r = 10;
                  padding = 15; # Defaults to corner_r
                  rows_per_column = 5; # No limit by default
                  column_padding = 25; # Defaults to padding

                  # Anchor and margin
                  anchor = "center"; # One of center, left, right, top, bottom, bottom-left, top-left, etc.
                  # Only relevant when anchor is not center
                  margin_right = 0;
                  margin_bottom = 0;
                  margin_left = 0;
                  margin_top = 0;

                  # namespace to use for the layer shell surface
                  # namespace = "wlr_which_key";

                  # Permits key bindings that conflict with compositor key bindings.
                  # Default is `false`.
                  inhibit_compositor_keyboard_shortcuts = true;

                  # Try to guess the correct keyboard layout to use. Default is `false`.
                  auto_kbd_layout = true;

                  menu = [
                    {
                      key = "v";
                      desc = "Volume controls";
                      submenu = [
                        {
                          key = "+";
                          desc = "More volume";
                          cmd = "pactl set-sink-volume @DEFAULT_SINK@ +10%";
                        }
                        {
                          key = "-";
                          desc = "Less volume";
                          cmd = "pactl set-sink-volume @DEFAULT_SINK@ -10%";
                        }
                        {
                          key = "m";
                          desc = "Toggle mute volume";
                          cmd = "pactl set-sink-mute @DEFAULT_SINK@ toggle";
                        }
                        {
                          key = "i";
                          desc = "Toggle mute microphone";
                          cmd = "pactl set-source-mute @DEFAULT_SOURCE@ toggle";
                        }
                        {
                          key = "s";
                          desc = "Launch sound mixer";
                          cmd = "pavucontrol";
                        }
                      ];
                    }

                    {
                      key = "u";
                      desc = "Utilities";
                      submenu = [
                        {
                          key = "p";
                          desc = "Color Picker";
                          cmd = "${lib.getExe pkgs.hyprpicker}";
                        }
                      ];
                    }

                    {
                      key = "b";
                      desc = "Background";
                      submenu = let
                        wallpaperChangeScript = pkgs.callPackage ./wallpaperChange.nix {};
                      in [
                        {
                          key = "n";
                          desc = "Next random wallpaper";
                          cmd = "${lib.getExe wallpaperChangeScript}";
                        }
                      ];
                    }

                    {
                      key = "w";
                      desc = "Window";
                      submenu = let
                        gen = n: {
                          key = "${toString n}";
                          desc = "Move to workspace ${toString n}";
                          cmd = "hyprctl dispatch movetoworkspace ${toString n}";
                        };
                        recursive_gen = limit:
                          if limit <= 1
                          then [(gen 1)]
                          else [(gen limit)] ++ recursive_gen (limit - 1);
                      in
                        [
                          # Reorganize between the same workspace
                          {
                            key = "l";
                            desc = "Move right";
                            cmd = "hyprctl dispatch movewindow r";
                          }
                          {
                            key = "h";
                            desc = "Move left";
                            cmd = "hyprctl dispatch movewindow l";
                          }
                          {
                            key = "k";
                            desc = "Move Up";
                            cmd = "hyprctl dispatch movewindow u";
                          }
                          {
                            key = "j";
                            desc = "Move Down";
                            cmd = "hyprctl dispatch movewindow d";
                          }

                          {
                            key = "f";
                            desc = "Toggle Floating";
                            cmd = "hyprctl dispatch togglefloating";
                          }

                          # Reorganize between workspaces
                          {
                            key = "0";
                            desc = "Move to workspace 10";
                            cmd = "hyprctl dispatch movetoworkspace 10";
                          }
                        ]
                        ++ recursive_gen 9;
                    }

                    {
                      key = "f";
                      desc = "Move focus";
                      submenu = let
                        gen = n: {
                          key = "${toString n}";
                          desc = "Move to workspace ${toString n}";
                          cmd = "hyprctl dispatch workspace ${toString n}";
                        };
                        recursive_gen = limit:
                          if limit <= 1
                          then [(gen 1)]
                          else [(gen limit)] ++ recursive_gen (limit - 1);
                      in
                        [
                          # Move focus
                          {
                            key = "l";
                            desc = "Move right";
                            cmd = "hyprctl dispatch movefocus r";
                          }
                          {
                            key = "h";
                            desc = "Move left";
                            cmd = "hyprctl dispatch movefocus l";
                          }
                          {
                            key = "k";
                            desc = "Move Up";
                            cmd = "hyprctl dispatch movefocus u";
                          }
                          {
                            key = "j";
                            desc = "Move Down";
                            cmd = "hyprctl dispatch movefocus d";
                          }

                          # Move focus between workspaces
                          {
                            key = "0";
                            desc = "Move to workspace 10";
                            cmd = "hyprctl dispatch workspace 10";
                          }
                        ]
                        ++ recursive_gen 9;
                    }

                    # FIXME: Fix this controls
                    # {
                    #   key = "XF86AudioRasieVolume";
                    #   desc = "More volume";
                    #   cmd = "pactl set-sink-volume @DEFAULT_SINK@ +10%";
                    # }
                    # {
                    #   key = "XF86AudioLowerVolume";
                    #   desc = "Less volume";
                    #   cmd = "pactl set-sink-volume @DEFAULT_SINK@ -10%";
                    # }
                    # {
                    #   key = "XF86AudioMute";
                    #   desc = "Toggle mute volume";
                    #   cmd = "pactl set-sink-mute @DEFAULT_SINK@ toggle";
                    # }
                    # {
                    #   key = "XF86AudioMicMute";
                    #   desc = "Toggle mute microphone";
                    #   cmd = "pactl set-source-mute @DEFAULT_SOURCE@ toggle";
                    # }
                    {
                      key = "p";
                      desc = "Power";
                      submenu = [
                        {
                          key = "s";
                          desc = "Sleep";
                          cmd = "systemctl suspend";
                        }
                        {
                          key = "r";
                          desc = "Reboot";
                          cmd = "reboot";
                        }
                        {
                          key = "o";
                          desc = "Off";
                          cmd = "poweroff";
                        }
                        {
                          key = "l";
                          desc = "Logout";
                          cmd = "hyprctl dispatch exit";
                        }
                      ];
                    }
                    {
                      key = "c";
                      desc = "Modify configuration";
                      cmd = "wezterm -e bash -c 'cd ~/ConfigurationFiles && nvim .'";
                    }
                    {
                      key = "s";
                      desc = "Screenshot";
                      submenu = let
                        addPrefix = str: "sleep 0.5s && " + str;
                      in [
                        {
                          key = "r";
                          desc = "Region";
                          cmd = addPrefix "hyprshot -z -m region --clipboard-only";
                        }
                        {
                          key = "w";
                          desc = "Window";
                          cmd = addPrefix "hyprshot -z -m window --clipboard-only";
                        }
                        {
                          key = "a";
                          desc = "Active";
                          cmd = addPrefix "hyprshot -z -m active --clipboard-only";
                        }
                        {
                          key = "o";
                          desc = "Output";
                          cmd = addPrefix "hyprshot -z -m output --clipboard-only";
                        }
                      ];
                    }
                    {
                      key = "m";
                      desc = "Menu";
                      submenu = [
                        {
                          key = "f";
                          desc = "Firefox";
                          cmd = "firefox";
                        }
                        {
                          key = "d";
                          desc = "Discord";
                          cmd = "discord";
                        }
                        {
                          key = "w";
                          desc = "Wezterm";
                          cmd = "wezterm";
                        }
                        {
                          key = "u";
                          desc = "Unity";
                          cmd = "unityhub";
                        }
                        {
                          key = "l";
                          desc = "App Launcher";
                          cmd = "hyprlauncher";
                        }
                      ];
                    }
                    {
                      key = "q";
                      desc = "Close current";
                      cmd = "hyprctl dispatch killactive";
                    }
                  ];
                };
              };
            in [
              ", SUPER_L, exec, ${lib.getExe wlr-which-key}"
              "$mod, g, exec, wezterm"
            ];

            exec-once = let
              wallpaperChangeScript = pkgs.callPackage ./wallpaperChange.nix {};
            in [
              # "hyprpaper"
              "hyprpanel"
              "hyprlauncher -d"
              "[workspace 1 silent] firefox --profile ${config.xdg.configHome}/mozilla/firefox/default"
              "[workspace 2 silent] firefox --profile ${config.xdg.configHome}/mozilla/firefox/universidad"
              "[workspace 3 silent] wezterm"
              "${lib.getExe wallpaperChangeScript}"
            ];
          };
        };
      }
      else {}
    )
  ]
