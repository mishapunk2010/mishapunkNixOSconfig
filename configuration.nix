# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, lib, ... }:

{
    imports =
        [ # Include the results of the hardware scan.
            ./hardware-configuration.nix
            inputs.silentSDDM.nixosModules.default
            inputs.ilya-fedin.nixosModules.qt6ct
        ];

    # Bootloader (systemd-boot)
    boot.loader = {
        systemd-boot = {
            enable = true;
            configurationLimit = 10;
        };
        efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot";
        };
    };

    # GRUB
    #boot.loader.grub = {
    #    enable = true;
    #    device = "nodev";
    #    efiSupport = true;
    #    useOSProber = true;
    #};

    # logo in boot
    boot.initrd.kernelModules = [ "amdgpu" ];
    boot.initrd.systemd.contents."/etc/nixos-logo.txt".source = ./nixos-logo.txt;
    boot.initrd.systemd.storePaths = [ "${pkgs.coreutils}/bin/cat" ];
    boot.initrd.systemd.services.boot-logo = {
        wantedBy = [ "initrd.target" ]; 
        before = [ "systemd-udevd.service" ];
        unitConfig.DefaultDependencies = false;
        serviceConfig = {
            Type = "oneshot";
            StandardOutput = "tty";
            TTYPath = "/dev/console";
            ExecStart = "${pkgs.coreutils}/bin/cat /etc/nixos-logo.txt";
        };
    };
    
    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    # networking
    networking = {
        useDHCP = false;
        #bridges.br0.interfaces = [ "eno1" ];
        #interfaces.br0.useDHCP = true;
        #interfaces.enp3s0.useDHCP = false;
        hostName = "nixos";
        firewall = {
            trustedInterfaces = [ "virbr0" ];
            allowedTCPPorts = [ 7777 ];
            allowedUDPPorts = [ 7777 ];
        };
    };
    networking.networkmanager.enable = true;
    # networking.networkmanager.unmanaged = [ "enp3s0" "br0" ];
    
    # security settings
    security.sudo.extraConfig = "Defaults pwfeedback";
    security.polkit.enable = true;
    systemd.user.services.polkit-kde-authentication-agent-1 = {
        description = "polkit-kde-authentication-agent-1";
        wantedBy = [ "graphical-session.target" ];
        wants = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        serviceConfig = {
            Type = "simple";
            ExecStart = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";
            Restart = "on-failure";
            RestartSec = 1;
            TimeoutStopSec = 10;
        };
    };
    # services.fprintd.enable = true;
    # security.pam.services.sudo.fprintAuth = true;
    # security.pam.services.login.fprintAuth = true;
    
    # ssh
    services.openssh = {
        enable = true;
        settings = {
            PermitRootLogin = "no";
            PasswordAuthentication = false;
        };
    };

    # tty settings
    console = {
        enable = true;
        packages = with pkgs; [ terminus_font ];
        font = "ter-v16n";
    };

    # ntfs filesystem support
    #environment.systemPackages = [ pkgs.ntfs3g ];
    boot.supportedFilesystems = [ "ntfs" ];

    # Set your time zone.
    time.timeZone = "Europe/Chisinau";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
    services.xserver.enable = true;

    # enable DM
    programs.silentSDDM = {
        enable = true;
        theme = "nord";
    };
    services.displayManager.sddm.settings.Theme.FacesDir = lib.mkForce "/etc/sddm-faces";
    environment.etc."sddm-faces/mishapunk.face.icon".source = ./avatars/mishapunk.jpg;
    
    # gvfs for mpt in filemanagers
    services.gvfs.enable = true;

    # niri - compositor
    programs.niri.enable = true;

    # dms-shell
    programs.dms-shell.enable = true;

    # noctalia
    #programs.noctalia.enable = true;

    # Xwayland for niri and kde
    programs.xwayland.enable = true;

    # kde
    # services.desktopManager.plasma6.enable = true;
    # services.displayManager.defaultSession = "plasma";

    # portals
    xdg.portal = {
        enable = true;
        extraPortals = with pkgs; [
            xdg-desktop-portal-gtk
            pkgs.xdg-desktop-portal-gnome
            kdePackages.xdg-desktop-portal-kde
        ];
        config = {
            common = {
                default = [ "gnome" ];
            };
        };
    };

    # battery stuff (ne ebu chto eto delaet)
    services.power-profiles-daemon.enable = true;
    services.upower.enable = true;

    # Configure keymap in X11
    services.xserver.xkb = {
        layout = "us,ru";
        options = "grp:win_space_toggle";
    };

    # Allow nix pancage manager to use proprietary software (dont work)
    # nixpkgs.config.allowUnfree = true;

    # Enable CUPS to print documents.
    services.printing.enable = true;

    # Enable sound with pipewire.
    security.rtkit.enable = true;
    services.pipewire = {
        enable = true;
        pulse.enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
    };

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users."mishapunk" = {
        isNormalUser = true;
        description = "mishapunk";
        extraGroups = [ "networkmanager" "uinput" "input" "wheel" "libvirtd" ];
        packages = with pkgs; [
            kdePackages.kate
            kdePackages.kalk
            #  thunderbird
        ];
    };
    hardware.uinput.enable = true;
    hardware.steam-hardware.enable = true;

    # zsh settings
    users.defaultUserShell = pkgs.zsh;
    programs.zsh = {
        enable = true;
        enableCompletion = true;
        autosuggestions.enable = true;
        syntaxHighlighting.enable = true;
        interactiveShellInit = ''
            bindkey -e
            setopt HIST_IGNORE_SPACE
            setopt SHARE_HISTORY
            setopt BASH_REMATCH
            setopt NO_BEEP
            setopt SH_WORD_SPLIT
            setopt INTERACTIVE_COMMENTS
            eval "$(${pkgs.starship}/bin/starship init zsh)"
            eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"
            source ${pkgs.fzf}/share/fzf/key-bindings.zsh
            source ${pkgs.fzf}/share/fzf/completion.zsh
        '';
    };

    # old configs garbage collector
    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
    };

    # swap
    swapDevices = [
        {
            device = "/dev/nvme0n1p5";
            priority = 1;
        }
    ];
    zramSwap = {
        enable = true; 
        memoryPercent = 50;
        priority = 100;
    };

    # bluetooth
    hardware.bluetooth.enable = true;
    # blueman
    # services.blueman.enable = true;

    # qt themes, cursos, etc
    qt = {
        enable = true;
        platformTheme = "qt5ct";
        # style = "breeze";
    };

    # electon/chromium apps support
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # cursor
    environment.sessionVariables = {
        XCURSOR_THEME = "Vanilla-DMZ";
        XCURSOR_SIZE = "15";
    };

    # firefox
    programs.firefox.enable = true;

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
        wget
        ayugram-desktop
        zed-editor
        vscode
        codeblocks
        git
        vlc
        fastfetch
        cmatrix
        cava
        peaclock
        lavat
        sl
        unar
        krita
        chromium
        discord
        gamescope
        qbittorrent
        python3
        gcc
        gdb
        gnumake
        clang-tools
        cmake
        nil
        nixd
        qemu
        OVMF
        ntfs3g
        man-pages
        man-pages-posix
        kdePackages.dolphin
        kdePackages.dolphin-plugins
        kdePackages.ark
        kdePackages.kate
        kdePackages.kalk
        kdePackages.okular
        kdePackages.qtmultimedia
        kdePackages.gwenview
        kdePackages.konsole
        kdePackages.kio-admin
        kdePackages.kio-extras
        kdePackages.kio-fuse
        kdePackages.breeze
        kdePackages.breeze-icons
        kdePackages.qtsvg
        kdePackages.kio-extras
        (writeShellScriptBin "fast-konsole" '' 
            if busctl --user list | grep -q "org.kde.kosnole"; then
                busctl --user call org.kde.konsole /kosnole/MainWindow_1 org.kde.KMainWindow activateAction s "new-window" >/dev/null
            else
                exec konsole
            fi
        '') 
        libsForQt5.qtmultimedia
        adwaita-icon-theme
        dconf
        playerctl
        xwayland-satellite
        fuzzel
        swaybg
        mako
        tmux
        htop
        vanilla-dmz
        papirus-icon-theme
        adwaita-icon-theme
        pavucontrol
        brightnessctl
        wlogout
        waypaper
        libreoffice-qt
        hunspell
        hunspellDicts.en_US
        hunspellDicts.ru_RU
        protontricks
        starship
        fzf
        zoxide
    ];
    services.udev.packages = [ pkgs.libmtp ];
    programs.nix-ld.enable = true; # its important for vscode bins can run (like cpptools/codelldb)
    # virtual machine
    virtualisation.libvirtd.enable = true;
    programs.virt-manager.enable = true;

    # flakes enable 
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    
    # Fontconfig
    fonts.fontconfig = {
        enable = true;
        defaultFonts = {
            monospace = [ "JetBrainsMono Nerd Font" ];
        };
    };

    # dconf
    programs.dconf.enable = true;
    programs.dconf.profiles.user.databases = [
        {
            settings = {
                "org/gnome/desktop/interface" = {
                    color-scheme = "prefer-dark";
                    gtk-theme = "Adwaita-dark";
                    icon-theme = "Adwaita";
                };
            };
        }
    ];

    # neovim
    programs.neovim = {
        enable = true;
        defaultEditor = true;

        configure = {
            packages.myPlugins = with pkgs.vimPlugins; {
                start = [
                    nvim-treesitter.withAllGrammars
                    nvim-lspconfig
                    nvim-cmp
                    cmp-nvim-lsp
                    telescope-nvim
                    nvim-autopairs
                ];
            };
            customRC = ''
                lua << EOF
                vim.opt.number = true
                vim.opt.relativenumber = true
                vim.opt.tabstop = 4
                vim.opt.shiftwidth = 4
                vim.opt.expandtab = true
                vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
                vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
                vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
                vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
                vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })

                local capabilities = require('cmp_nvim_lsp').default_capabilities()

                vim.lsp.config('clangd', {
                  capabilities = capabilities
                })

                vim.lsp.enable({ 'clangd' })
                
                require('nvim-autopairs').setup({})
                local cmp = require('cmp')
                cmp.setup({
                  mapping = cmp.mapping.preset.insert({
                    ['<C-Space>'] = cmp.mapping.complete(),
                    ['<CR>'] = cmp.mapping.confirm({ select = true }),
                  }),
                  sources = cmp.config.sources({
                    { name = 'nvim_lsp' },
                  })
                })
                local cmp_autopairs = require('nvim-autopairs.completion.cmp')
                cmp.event:on('config_done', cmp_autopairs.on_confirm_done())
                EOF
            '';
        };
    };

    # fonts
    fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        font-awesome
        noto-fonts
        noto-fonts-color-emoji
    ];

    # Documentation
    documentation = {
        enable = true;
        man.enable = true;
        dev.enable = true;
    };

    # Flatpak
    services.flatpak.enable = true;

    # 32 bit opengl/vulcan
    hardware.graphics = {
        enable = true;
        enable32Bit = true; # very needy for steam
    };

    # Graphical tablets support
    hardware.opentabletdriver.enable = true;

    # steam
    programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
    };
    # proton-ge
    programs.steam.extraCompatPackages = with pkgs; [ proton-ge-bin ];

    # obs
    programs.obs-studio = {
        enable = true;
        # plugins
        plugins = with pkgs.obs-studio-plugins; [
            wlrobs
            obs-backgroundremoval
            obs-pipewire-audio-capture
            obs-vaapi
        ];
    };
    # Enable Docker (rootless)
    virtualisation.docker = {
        enable = true;
        rootless = {
            enable = true;
            setSocketVariable = true;
        };
    };
    system.stateVersion = "27.05"; # Did you read the comment?
}

