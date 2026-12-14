{ inputs, self, ... }:

{
  flake.nixosConfigurations.newhost =
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = with self.nixosModules; [
        newhost-hardware
        user-xam
        locale
        sudo
        tailscale
        nix-maintenance
        unfree
        ssh-authorized-keys

        ssh

        ({ pkgs, ... }: {
          networking.hostName = "newhost";
          system.stateVersion = "26.11";

          boot.loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
          };

          # The installer config networks via NetworkManager (no useDHCP in hardware file)
          networking.networkmanager.enable = true;

          environment.systemPackages = with pkgs; [
            git
          ];

          networking.firewall = {
            enable = true;
            allowPing = true;
            # 22 is opened by services.openssh
            allowedTCPPorts = [ ];
          };
        })
      ];
    };
}
