{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.editor = false; # no root shell by editing the boot entry
  boot.loader.efi.canTouchEfiVariables = true;
  boot.tmp.cleanOnBoot = true;

  # System
  networking.hostName = "hacklab";
  time.timeZone = "Europe/Vilnius";
  i18n.defaultLocale = "en_US.UTF-8";
  nixpkgs.config.allowUnfree = true;
  hardware.enableRedistributableFirmware = true;
  services.fwupd.enable = true;

  # Desktop: Cinnamon with its default apps, theme and settings
  services.xserver.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # User (no docker or libvirtd group: both are equal to passwordless root)
  users.users.dincertekin = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "wireshark" ];
  };

  # --- Hardening ---

  security.sudo.execWheelOnly = true;
  security.apparmor.enable = true;
  security.protectKernelImage = true; # also disables hibernation
  nix.settings.allowed-users = [ "@wheel" ];

  boot.kernelParams = [
    "slab_nomerge"
    "init_on_alloc=1"
    "page_alloc.shuffle=1"
    "randomize_kstack_offset=on"
    "vsyscall=none"
  ];

  # Rarely used network protocols with a history of kernel bugs
  boot.blacklistedKernelModules = [ "dccp" "sctp" "rds" "tipc" ];

  boot.kernel.sysctl = {
    # Kernel
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    "kernel.unprivileged_bpf_disabled" = 1;
    "net.core.bpf_jit_harden" = 2;
    "kernel.yama.ptrace_scope" = 1; # gdb can debug what it starts, attaching needs sudo

    # Files
    "fs.protected_fifos" = 2;
    "fs.protected_regular" = 2;
    "fs.suid_dumpable" = 0;

    # Network
    "net.ipv4.tcp_syncookies" = 1;
    "net.ipv4.tcp_rfc1337" = 1;
    "net.ipv4.conf.all.accept_redirects" = 0;
    "net.ipv4.conf.default.accept_redirects" = 0;
    "net.ipv4.conf.all.secure_redirects" = 0;
    "net.ipv4.conf.default.secure_redirects" = 0;
    "net.ipv4.conf.all.send_redirects" = 0;
    "net.ipv4.conf.default.send_redirects" = 0;
    "net.ipv4.conf.all.accept_source_route" = 0;
    "net.ipv6.conf.all.accept_redirects" = 0;
    "net.ipv6.conf.default.accept_redirects" = 0;
    "net.ipv6.conf.all.accept_source_route" = 0;
  };

  # Everything inbound is blocked. To catch reverse shells from a lab VPN,
  # open the port on that interface only:
  # networking.firewall.interfaces.tun0.allowedTCPPorts = [ 4444 ];
  networking.firewall.enable = true;

  # --- Privacy ---

  networking.networkmanager = {
    enable = true;
    plugins = [ pkgs.networkmanager-openvpn ];
    wifi.macAddress = "stable-ssid"; # a different MAC for each network
    ethernet.macAddress = "stable";
    connectionConfig = {
      # Must be 0: NetworkManager silently ignores "false" here
      "ipv4.dhcp-send-hostname" = 0;
      "ipv6.dhcp-send-hostname" = 0;
      "ipv6.ip6-privacy" = 2;
    };
  };

  # Encrypted DNS through Quad9, never falling back to plain text.
  # If a Wi-Fi login page does not open, set DNSOverTLS to "opportunistic".
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [ "9.9.9.9#dns.quad9.net" "149.112.112.112#dns.quad9.net" ];
      FallbackDNS = [ "9.9.9.9#dns.quad9.net" "149.112.112.112#dns.quad9.net" ];
      Domains = [ "~." ];
      DNSOverTLS = "true";
      LLMNR = "false";
      MulticastDNS = "false";
    };
  };

  environment.etc."brave/policies/managed/privacy.json".text = builtins.toJSON {
    BraveP3AEnabled = false;
    BraveStatsPingEnabled = false;
    BraveWebDiscoveryEnabled = false;
    MetricsReportingEnabled = false;
    BraveRewardsDisabled = true;
    BraveWalletDisabled = true;
    BraveVPNDisabled = true;
    BraveNewsDisabled = true;
    BraveTalkDisabled = true;
    BraveAIChatEnabled = false;
  };

  # --- Programs ---

  # Lets /etc/hosts be edited for lab machines; a rebuild resets it
  environment.etc.hosts.mode = "0644";

  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  programs.nix-ld.enable = true; # run downloaded binaries
  programs.direnv.enable = true;

  environment.systemPackages = with pkgs; [
    # Daily
    brave
    tor-browser
    zed-editor
    keepassxc
    vlc
    spotify
    qbittorrent
    obs-studio

    # Command line
    git
    gh
    lazygit
    neovim
    tmux
    curl
    wget
    zip
    unzip
    file
    ripgrep
    fd
    fzf
    jq
    bat
    eza
    btop

    # Languages
    gcc
    gnumake
    cmake
    (python3.withPackages (ps: with ps; [ requests pwntools ]))
    nodejs
    go
    rustup
    docker-compose

    # Network
    nmap
    masscan
    rustscan
    tcpdump
    netcat-openbsd
    socat
    bettercap
    responder
    proxychains-ng
    openvpn
    wireguard-tools

    # Wireless
    aircrack-ng
    hcxtools
    hcxdumptool

    # Recon
    amass
    subfinder
    httpx
    theharvester
    whatweb

    # Web
    burpsuite
    zap
    sqlmap
    ffuf
    gobuster
    feroxbuster
    nikto
    nuclei
    wpscan

    # Passwords
    john
    hashcat
    thc-hydra
    wordlists # rockyou, SecLists and more, run `wordlists` to find them

    # Windows and Active Directory
    netexec
    python3Packages.impacket
    evil-winrm
    enum4linux-ng
    samba
    bloodhound-py

    # Exploitation
    metasploit
    exploitdb

    # Reversing
    ghidra
    radare2
    gdb
    gef
    strace
    ltrace

    # Forensics
    binwalk
    exiftool
    volatility3
    sleuthkit
    foremost
    steghide
  ];

  # --- Updates ---

  system.autoUpgrade = {
    enable = true;
    dates = "weekly";
    allowReboot = false;
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # The NixOS release this machine was first installed with.
  # Keep it as is when upgrading: it does not control the system version.
  system.stateVersion = "26.11";
}
