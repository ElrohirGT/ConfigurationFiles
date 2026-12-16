# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  pkgs,
  lib,
  inputs,
  pkgs_unstable,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  # Boot loader
  boot.loader = {
    grub = {
      enable = true;
      device = "nodev"; # "nodev" is used for UEFI
      efiSupport = true;
      configurationLimit = 3;
      useOSProber = true;
      # theme = ./grubThemes/xenia;
      # splashImage = ./grubThemes/xenia/xenia_draft.png;
    };
    efi.canTouchEfiVariables = true;
  };
  # Use the systemd-boot EFI boot loader.
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "losg"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Guatemala";

  # Automatic turn off/on
  systemd.services.scheduled-poweroff = {
    description = "Set RTC wake alarm and power off";
    serviceConfig.Type = "oneshot";
    script = ''
      # Next occurrence of 07:00
      wake=$(date -d "07:00" +%s)
      if [ "$wake" -le "$(date +%s)" ]; then
        wake=$(date -d "tomorrow 07:00" +%s)
      fi

      ${pkgs.util-linux}/bin/rtcwake -m no -t "$wake"
      systemctl poweroff
    '';
  };

  services.displayManager.autoLogin = {
    enable = true;
    user = "losg";
  };

  systemd.timers.scheduled-poweroff = {
    wantedBy = ["timers.target"];
    timerConfig.OnCalendar = "*-*-* 22:00:00";
  };

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_GT.UTF-8";
    LC_IDENTIFICATION = "es_GT.UTF-8";
    LC_MEASUREMENT = "es_GT.UTF-8";
    LC_MONETARY = "es_GT.UTF-8";
    LC_NAME = "es_GT.UTF-8";
    LC_NUMERIC = "es_GT.UTF-8";
    LC_PAPER = "es_GT.UTF-8";
    LC_TELEPHONE = "es_GT.UTF-8";
    LC_TIME = "es_GT.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "latam";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "la-latin1";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Internal VPN
  # 1. Enable the service and the firewall
  services.tailscale.enable = true;
  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    # Always allow traffic from your Tailscale network
    trustedInterfaces = [config.services.tailscale.interfaceName];
    # Allow the Tailscale UDP port through the firewall
    allowedUDPPorts = [config.services.tailscale.port];
  };

  # 2. Force tailscaled to use nftables (Critical for clean nftables-only systems)
  # This avoids the "iptables-compat" translation layer issues.
  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  # 3. Optimization: Prevent systemd from waiting for network online
  # (Optional but recommended for faster boot with VPNs)
  systemd.network.wait-online.enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;

  # Image viewing
  # services.immich = {
  #   enable = true;
  #   port = 2283;
  #   host = "0.0.0.0";
  #   openFirewall = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."losg" = {
    isNormalUser = true;
    description = "Los Galanes";
    extraGroups = ["networkmanager" "wheel"];
    packages = with pkgs; [
      kdePackages.kate
      vim
      zed-editor
      nil
      #  thunderbird
    ];
    linger = true;
    autoSubUidGidRange = true;
  };

  # Importing home configuration for user losg
  home-manager = {
    extraSpecialArgs = {
      inherit inputs;
    };
    # useGlobalPkgs = true;
    # useUserPackages = true;
    users."losg" = {
      imports = [
        inputs.nix-podman-stacks.homeModules.nps
        ./home.nix
        ./stacks.nix
      ];
    };
    backupFileExtension = "backup";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable Nix Flakes
  nix.settings.experimental-features = ["nix-command" "flakes" "pipe-operators"];

  # Installing Nix Podman Stacks
  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 0;

  # Enable KDE Partition Manager
  programs.partition-manager.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = [
    pkgs.mergerfs # For merging 2+ disks into one.
  ];

  systemd.tmpfiles.rules = [
    "d /srv/pool 0755 losg users -" # branch on the root disk
    "d /data/pool 0755 losg users -" # branch on the /data disk
    "d /mnt/media 0755 losg users -" # mount point for the merged view
  ];
  fileSystems."/mnt/media" = {
    device = "/srv/pool:/data/pool";
    fsType = "fuse.mergerfs";
    options = [
      "allow_other" # so your rootless podman user can read it
      "use_ino"
      "cache.files=off"
      "dropcacheonclose=true"
      "category.create=mfs" # new files go to the disk with the most free space
      "moveonenospc=true" # if a disk fills up mid-write, retry on another
    ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
