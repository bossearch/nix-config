{
  config,
  hosts,
  lib,
  ...
}: let
  inherit (lib) mkOption types;
in {
  imports = [
    ./monitor.nix
    ./nerdfont.nix
  ];
  options.homes = mkOption {
    type = types.submodule {
      options = {
        cursor = mkOption {
          default = "macOS";
          type = types.enum [
            "macOS"
          ];
        };
        icon = mkOption {
          default = "Papirus-Dark";
          type = types.enum [
            "Papirus-Dark"
            "Papirus-Light"
          ];
        };
        qtstyle = mkOption {
          default = "breeze";
          type = types.enum [
            "breeze"
            "kvantum"
          ];
        };
        terminal = mkOption {
          type = types.enum [
            "alacritty"
            "kitty"
          ];
        };
        neovim = mkOption {
          type = types.enum [
            "nix"
            "lua"
          ];
        };
        # optional modules
        browser = mkOption {
          default = {};
          type = types.submodule {
            options = {
              chromium = mkOption {
                default = {};
                type = types.submodule {
                  options = {
                    enable = mkOption {
                      default = false;
                      type = types.bool;
                    };
                  };
                };
              };
              firefox = mkOption {
                default = {};
                type = types.submodule {
                  options = {
                    enable = mkOption {
                      default = false;
                      type = types.bool;
                    };
                    verticaltab = mkOption {
                      default = {};
                      type = types.submodule {
                        options = {
                          enable = mkOption {
                            default = false;
                            type = types.bool;
                          };
                          position = mkOption {
                            default = "left";
                            type = types.enum [
                              "left"
                              "right"
                            ];
                          };
                        };
                      };
                    };
                  };
                };
              };
            };
          };
        };
        game = mkOption {
          default = {};
          type = types.submodule {
            options = {
              lsfg = mkOption {
                default = false;
                type = types.bool;
              };
              lutris = mkOption {
                default = false;
                type = types.bool;
              };
              minecraft = mkOption {
                default = false;
                type = types.bool;
              };
              playstation = mkOption {
                default = false;
                type = types.bool;
              };
              retroarch = mkOption {
                default = false;
                type = types.bool;
              };
            };
          };
        };
        ai = mkOption {
          default = {};
          type = types.submodule {
            options = {
              opencode = mkOption {
                default = false;
                type = types.bool;
              };
              ollama = mkOption {
                default = false;
                type = types.bool;
              };
            };
          };
        };
        neomutt = mkOption {
          default = false;
          type = types.bool;
        };
        newsboat = mkOption {
          default = false;
          type = types.bool;
        };
        nyaa = mkOption {
          default = false;
          type = types.bool;
        };
        copas = mkOption {
          default = false;
          type = types.bool;
        };
        feh = mkOption {
          default = false;
          type = types.bool;
        };
        gimp = mkOption {
          default = false;
          type = types.bool;
        };
        gowall = mkOption {
          default = false;
          type = types.bool;
        };
        kdeconnect = mkOption {
          default = false;
          type = types.bool;
        };
        kdenlive = mkOption {
          default = false;
          type = types.bool;
        };
        libreoffice = mkOption {
          default = false;
          type = types.bool;
        };
        mako = mkOption {
          default = false;
          type = types.bool;
        };
        mpv = mkOption {
          default = false;
          type = types.bool;
        };
        nautilus = mkOption {
          default = false;
          type = types.bool;
        };
        obs = mkOption {
          default = false;
          type = types.bool;
        };
        spicetify = mkOption {
          default = false;
          type = types.bool;
        };
        vaults = mkOption {
          default = false;
          type = types.bool;
        };
        vesktop = mkOption {
          default = false;
          type = types.bool;
        };
        waybar = mkOption {
          default = false;
          type = types.bool;
        };
        zathura = mkOption {
          default = false;
          type = types.bool;
        };
      };
    };
  };
  config = {
    _module.args.homes = config.homes;
    homes = lib.mkIf (!hosts.gui.enable) {
      copas = lib.mkForce false;
      feh = lib.mkForce false;
      firefox.enable = lib.mkForce false; #*
      game = {
        lsfg = lib.mkForce false; #*
        lutris = lib.mkForce false; #*
        minecraft = lib.mkForce false;
        playstation = lib.mkForce false; #*
        retroarch = lib.mkForce false;
      };
      ai = {
        opencode = lib.mkForce false; #*
        ollama = lib.mkForce false; #*
      };
      gimp = lib.mkForce false; #*
      gowall = lib.mkForce false; #*
      kdeconnect = lib.mkForce false;
      kdenlive = lib.mkForce false;
      mako = lib.mkForce false;
      mpv = lib.mkForce false; #*
      nautilus = lib.mkForce false; #*
      nyaa = lib.mkForce false;
      obs = lib.mkForce false;
      spicetify = lib.mkForce false;
      terminal = lib.mkForce "none";
      vaults = lib.mkForce false;
      vesktop = lib.mkForce false; #*
      waybar = lib.mkForce false; #*
      zathura = lib.mkForce false;
    };
  };
}
