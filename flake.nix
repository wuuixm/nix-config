{
  description = "Gardenia NixOS configuration";

  nixConfig = {
    substituters = [
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
    ];

    trusted-substituters = [
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
    ];
  };

  inputs = {
    nixpkgs.url = "git+https://github.com/NixOS/nixpkgs.git?shallow=1&ref=nixos-26.05";

    nixpkgs-unstable.url = "git+https://github.com/NixOS/nixpkgs.git?shallow=1&ref=nixpkgs-unstable";

    home-manager = {
      url = "git+https://github.com/nix-community/home-manager.git?shallow=1&ref=release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "git+https://github.com/ryantm/agenix.git?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "git+https://github.com/schembriaiden/helium-browser-nix-flake.git?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "git+https://github.com/noctalia-dev/noctalia.git?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nyx = {
      url = "git+https://github.com/BX-Team/Nyx.git?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    res-moqi-rime = {
      url = "git+https://github.com/gaboolic/rime-shuangpin-fuzhuma.git?shallow=1";
      flake = false;
    };

    # rust-overlay = {
    #   url = "git+https://github.com/oxalica/rust-overlay?shallow=1";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, ... } @ inputs: {
    nixosConfigurations.Gardenia = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit inputs;
        pkgs-unstable = import nixpkgs-unstable {
          system = "x86_64-linux";
          config.allowUnfree = true;
          overlays = [
            (final: prev: {
              # nixpkgs 的 cargo setup hook 现在会导出 AWS_LC_SYS_USE_SYSTEM=1，
              # 要求 aws-lc-sys >= 0.42 链接系统 aws-lc；而 splayer-next 1.1.0
              # 的 buildInputs 里没有 aws-lc，导致构建直接失败
              # （上游 nixpkgs 在 splayer-next 1.2.0 中已修复）。
              # 这里改回用 crate 自带的 aws-lc 源码静态编译（旧版 nixpkgs 的行为）。
              splayer-next = prev.splayer-next.overrideAttrs (old: {
                env = (old.env or { }) // {
                  AWS_LC_SYS_USE_SYSTEM = "0";
                };
              });
            })
          ];
        };
      };

      modules = [
        ./os-modules

        home-manager.nixosModules.home-manager

        ({ config, inputs, pkgs-unstable, ... }: {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs pkgs-unstable; } // config._module.args;
            sharedModules = [ ];
            users.wuuixm.imports = [ ./hm-modules ];
          };
        })
      ];
    };
  };
}
