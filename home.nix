{ config, pkgs, ... }:

{
    home.username = "mishapunk";
    home.homeDirectory = "/home/mishapunk";
    home.stateVersion = "27.05";
    
    programs.home-manager.enable = true;

    home.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        XCURSOR_THEME = "Vanilla-DMZ";
        XCURSOR_SIZE = "12";
        EDITOR = "nvim";
    };

    dconf.settings = {
        "org/gnome/desktop/interface" = {
            color-scheme = "prefer-dark";
            gtk-theme = "Adwaita-dark";
            icon-theme = "Adwaita";
        };
    };

    programs.starship.enable = true;
    programs.zoxide.enable = true;
   
    nixpkgs.config.allowUnfree = true;
    home.packages = with pkgs; [
        zed-editor
        vscode
        codeblocks
        ayugram-desktop
        discord
        qbittorrent
        firefox
        chromium
        krita
        vlc
        fastfetch
        brightnessctl
        playerctl
        pavucontrol
        protontricks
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
    ];
}
