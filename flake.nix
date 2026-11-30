{
  description = "system config";

  inputs = {
    nixpkgs-stable.url = "github:nixos/nixpkgs?ref=nixos-26.05";
    # nixpkgs-unstable.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions/fd5c5549692ff4d2dbee1ab7eea19adc2f97baeb";
      # inputs.nixpkgs.follows = "nixpkgs-stable"; # breaks things
    };

    secrets = {
      url = "git+ssh://forgejo@deemz.org/joeri/nixos-secrets";
    };
  };

  outputs = { self, nixpkgs-stable, nixos-hardware, secrets, nix-vscode-extensions }:
    let 
      system = "x86_64-linux";
    in {
      nixosConfigurations = {
        x230 = nixpkgs-stable.lib.nixosSystem {
          specialArgs = { inherit system; inherit nix-vscode-extensions; };
          modules = [
            ./machines/x230/configuration.nix
          ];
        };
        x13 = nixpkgs-stable.lib.nixosSystem {
          specialArgs = { inherit system; inherit nix-vscode-extensions; };
          modules = [
            nixos-hardware.nixosModules.lenovo-thinkpad-x13-amd
            ./machines/x13/configuration.nix
          ];
        };
        deemz = nixpkgs-stable.lib.nixosSystem {
          specialArgs = {
            inherit system;

            cloudflareToken = secrets.cloudflare_api_token;
            basicAuth = secrets.nginx_userlist;

            transmissionHost = "deemz.org";
            fileserverHost = "deemz.org";
            navidromeHost = "deemz.org";
            forgejoHost = "deemz.org";
            homepageHost = "joeri-exelmans.page";

            ipv4Addr = "192.168.1.60";
            ipv4Subnet = "192.168.1.0/24";
            ipv6Addr = "2a02:578:8591:1b00::ffff";
            ipv6Subnet = "2A02:578:8591:1B00::/64";
          };
          modules = [
            ./machines/deemz/configuration.nix
          ];
        };
        msdl = nixpkgs-stable.lib.nixosSystem {
          specialArgs = {
            inherit system; inherit nix-vscode-extensions; 
          };
          modules = [
            ./machines/msdl/configuration.nix
          ];
        };
      };
    };
}
