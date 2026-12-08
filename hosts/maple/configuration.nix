{
  config,
  lib,
  pkgs,
  inputs,
  userSettings,
  ...
}: {
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/hardware/bluetooth.nix
    ../../modules/system/hardware/graphics.nix
    ../../modules/system/hardware/nvidia.nix
    ../../modules/system/hardware/power.nix
    ../../modules/system/hardware/ssd.nix
    ../../modules/system/hardware/time.nix
    ../../modules/system/hardware/virtualization.nix
    ../../modules/system/hardware/asus.nix

    ../../modules/system/hardware/razer.nix

    ../../modules/system/wm/plasma.nix
    # ../../modules/system/wm/gnome.nix

    (import ../../modules/system/app/docker.nix {
      storageDriver = null;
      inherit pkgs lib config userSettings;
    })
    # ../../modules/system/app/flatpak.nix
    ../../modules/system/app/gaming.nix
    ../../modules/system/app/mullvad.nix
    ../../modules/system/app/virtualization.nix
    ../../modules/system/app/android.nix

    ../../modules/system/security/firewall.nix
    ../../modules/system/security/gpg.nix
  ];

  nix = let
    flakes = inputs |> lib.filterAttrs (_: input: input |> lib.isType "flake");
  in {
    channel.enable = false;

    registry = flakes |> lib.mapAttrs (_: flake: {inherit flake;});

    settings = {
      experimental-features = ["nix-command" "flakes" "pipe-operators"];
      flake-registry = "";
      nix-path = flakes |> lib.mapAttrsToList (n: _: "${n}=flake:${n}");
      extra-substituters = [
        "https://cache.nixos-cuda.org"
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      trusted-users = [userSettings.username];
    };
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];

  # Bootloader
  boot = {
    loader = {
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
      limine = {
        enable = true;
        maxGenerations = 16;
      };
    };
    # kernelPackages = pkgs.linuxPackages_xanmod;
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-x86_64-v4;
    zfs.package = config.boot.kernelPackages.zfs_cachyos;
  };

  networking = {
    hostName = "maple";
    hostId = "007f0200";
    networkmanager.enable = true;
  };

  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
    LC_CTYPE = "en_US.UTF-8";
  };

  users.users.${userSettings.username} = {
    isNormalUser = true;
    description = userSettings.name;
    extraGroups = ["wheel" "networkmanager"];
    packages = [];
    uid = 1000;
    shell = pkgs.zsh;
  };

  environment.systemPackages = with pkgs;
    [
      _7zz-rar
      age
      alejandra
      cage
      # cryptsetup
      curl
      dnsutils
      ffmpeg-full
      file
      ghostty
      git
      kitty
      mpv
      nixd
      pciutils
      pv
      rar
      rsync
      unar
      unzip
      usbutils
      wget
      xz
    ]
    ++ [inputs.helium.packages.x86_64-linux.default];

  environment.shells = with pkgs; [bash zsh];
  system = {
    userActivationScripts.zshrc = "touch .zshrc"; # disables the zsh initial "popup"
    systemBuilderCommands = "ln -s ${inputs.self.sourceInfo.outPath} $out/src";
  };

  programs = {
    zsh.enable = true;
    fish.enable = true;
    neovim = {
      enable = true;
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.nixCats;
      defaultEditor = true;
    };
    nh = {
      enable = true;
      flake = "/etc/nixos";
    };
    firefox.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    localsend = {
      enable = true;
      openFirewall = true;
    };

    nix-index-database.comma.enable = true;
  };

  services.gvfs.enable = true;
  # services.printing.enable = true;
  # services.printing.drivers = with pkgs; [hplipWithPlugin];
  systemd.services."NetworkManager-wait-online".enable = false;

  xdg.portal = {
    enable = true;
  };

  custom.hardware.nvidia.enablePrime = true;
  custom.waydroid = false;

  specialisation = {
    on-the-go.configuration = {
      system.nixos.tags = ["on-the-go"];

      custom = {
        hardware.nvidia = {
          enable = false;
          disableNvidia = true;
        };
        docker.powerSave = true;
        qemu = false;
        virt-manager = false;
        waydroid = false;
      };

      # boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
      services = {
        printing.enable = lib.mkForce false;
        openssh.enable = lib.mkForce false;
      };
      hardware.openrazer.enable = lib.mkForce false;
      virtualisation.libvirtd.enable = lib.mkForce false;
      programs.gnupg.agent.enable = lib.mkForce false;

      # suspend to RAM (s3 / deep)
      boot.kernelParams = ["mem_sleep_default=deep"];
    };
    # vfio.configuration = {
    #   system.nixos.tags = ["with-vfio"];
    #
    #   custom.hardware.nvidia.enable = false;
    #   custom.hardware.nvidia.pci_passthrough = true;
    #   custom.docker.powerSave = true;
    #
    #   systemd.tmpfiles.rules = ["f /dev/shm/looking-glass 0660 ${userSettings.username} qemu-libvirtd -"];
    #   environment.systemPackages = [pkgs.looking-glass-client];
    # };
  };

  system.stateVersion = "24.05";
}
