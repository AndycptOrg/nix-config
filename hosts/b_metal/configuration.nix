# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  host = "10.23.2.25";
in {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ../../common.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader = {
    grub = {
      enable = true;
      device = "/dev/sda";
      efiSupport = false;
      useOSProber = true;

      extraEntries = ''
        menuentry "Windows Boot Manager" {
          insmod part_msdos
          insmod ntfs
          insmod chain
          set root=(hd0,msdos2)
          chainloader +1
        }
      '';
    };
    systemd-boot.enable = false;
    efi.canTouchEfiVariables = false;
  };

  boot.kernelParams = [
    "consoleblank=300"
    # set audit to run earlier in boot
    "audit=1"
  ];

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
  };

  # systemd.targets = {
  #   sleep.enable = false;
  #   suspend.enable = false;
  #   hibernate.enable = false;
  #   hybrid-sleep.enable = false;
  # };

  networking.hostName = "TrueNixos"; # Define your hostname.

  environment.sessionVariables = {
    NIX_CONFIG_DIR = "$HOME/.dotfiles/work"; # Or override per host if needed
  };

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  # time.timeZone = "Europe/Amsterdam";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  services.desktopManager.plasma6.enable = true;

  services.displayManager.plasma-login-manager.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;
  services.xserver.libinput.enable = true;

  # programs.firefox.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    #   wget
    git
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  myModules.openssh.enable = true;

  myModules.ollama = {
    enable = true;
    package = pkgs.ollama-cpu;
  };

  nixpkgs.config.allowUnfree = true;
  networking.firewall.allowedTCPPorts = [
    # open-webui
    8080
    # immich
    2283
  ];
  myModules.open-webui = {
    enable = true;
    host = host;
  };

  myModules.immich = {
    enable = true;
    host = host;
  };

  # kernel hardening (https://www.reddit.com/r/NixOS/comments/1upz374/nixos_kernel_hardening_auditd_setup_where_root/)
  # Further steps:
  # https://madaidans-insecurities.github.io/guides/linux-hardening.html
  # https://sidhion.com/blog/nixos_server_issues/

  # defined above
  # boot.kernelParams = ["audit=1"];
  boot.kernel.sysctl = {
    "kernel.kptr_restrict" = 1; # hide kernel pointers from exploits
    "kernel.yama.ptrace_scope" = 1; # restrict process tracing
    "kernel.unprivileged_bpf_disabled" = 1; # block unprivileged BPF
  };

  security.auditd = {
    enable = true;
    settings = {
      max_log_file = 32; # MiB
      num_logs = 8;
      max_log_file_action = "rotate";
      # Keep space_left higher than admin_space_left (enforced by module assertion)
      space_left = "10%";
      admin_space_left = "2%";
    };
  };

  security.audit = {
    enable = "lock"; # reboot (actual shutdown and startup) to change
    rules = [
      # only log access denied events from real users (uid >= 1000)
      "-a always,exit -F arch=b64 -S open,openat -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k access_denied"
      "-a always,exit -F arch=b64 -S open,openat -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k access_denied"
      # watch critical config files
      "-w /etc/sudoers -p wa -k sudoers_changes"
      "-w /etc/ssh/sshd_config -p wa -k sshd_config"
      "-w /etc/passwd -p wa -k identity"
      "-w /etc/shadow -p wa -k identity"
      # watch your nixos config (adjust path for your setup)
      "-w /home/nixos/.dotfiles/work/ -p wa -k nixos_config"
    ];
    backlogLimit = 8192; # prevent log drops under heavy syscall bursts
  };

  nix.settings.experimental-features = ["nix-command" "flakes"];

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
  system.stateVersion = "26.05"; # Did you read the comment?
}
