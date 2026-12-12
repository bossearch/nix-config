{mylib, ...}: {
  imports = [
    (mylib.at "options/home-manager")
  ];

  homes = {
    nerdfont = "CommitMono";
    cursor = "macOS";
    icon = "Papirus-Dark";
    qtstyle = "breeze";
    terminal = "alacritty";
    neovim = "lua";
    monitor = [
      {
        name = "Virtual-1";
        width = 1920;
        height = 1080;
        refreshRate = 60;
        modeline = null;
        primary = true;
        vrr = false;
      }
    ];

    browser = {
      chromium = {
        enable = true;
      };
      firefox = {
        enable = true;
        verticaltab = {
          enable = false;
          position = "left";
        };
      };
    };
    game = {
      lsfg = false;
      lutris = false;
      minecraft = false;
      playstation = false;
      retroarch = false;
    };
    ai = {
      opencode = true;
      ollama = false;
    };
    copas = false;
    feh = false;
    gimp = false;
    gowall = false;
    kdeconnect = false;
    kdenlive = false;
    libreoffice = false;
    mako = true;
    mpv = false;
    nautilus = false;
    neomutt = false;
    newsboat = false;
    nyaa = false;
    obs = false;
    spicetify = false;
    vaults = false;
    vesktop = false;
    waybar = true;
    zathura = false;
  };

  # Do not change these future me !
  home.stateVersion = "24.11";
}
