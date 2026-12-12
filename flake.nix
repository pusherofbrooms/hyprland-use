{
  description = "User-session CLI tools for Hyprland computer use";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      forLinux = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      manifest = builtins.fromJSON (builtins.readFile ./package.json);
      toolkit = pkgs: pkgs.buildEnv {
        name = "hyprland-use-${manifest.version}";
        pathsToLink = [ "/bin" ];
        # Keep hyprctl matched to the user's running compositor.
        paths = with pkgs; [
          jq wayland-utils
          grim slurp imagemagick
          wlrctl wtype xdotool wl-clipboard
        ];
      };
    in {
      packages = forLinux (system: {
        default = toolkit nixpkgs.legacyPackages.${system};
      });

      devShells = forLinux (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShellNoCC { packages = [ (toolkit pkgs) ]; };
        });

      checks = forLinux (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          smoke = pkgs.runCommand "hyprland-use-smoke" {
            nativeBuildInputs = [ (toolkit pkgs) ];
          } ''
            bash ${./tests/smoke.sh} ${./.}
            touch "$out"
          '';
        });
    };
}
