{
  description = "Development environment for the Pi extension workspace";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: import nixpkgs { inherit system; };
    in
    {
      packages = forAllSystems (system: { inherit (pkgsFor system) herdr-core; });

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
            name = "pi-extensions-dev";

            EDITOR = "vi";
            VISUAL = "vi";

            # Boxed's noninteractive Bash hook replaces PATH, hiding the flake's
            # tools from nested `bun run` scripts. Leave other Bash hooks alone.
            shellHook = ''
              if [ "''${BASH_ENV:-}" = /tmp/boxed-bash-env ]; then
                unset BASH_ENV
              fi
            '';

            # Bun manages dependencies/scripts; Pi and build/test tools use Node 26.
            packages = with pkgs; [
              nodejs_26
              bun
              process-compose
              herdr-core
              git
              (neovim.override {
                viAlias = true;
              })
              bashInteractive
              ripgrep
              fd
            ];
          };
        }
      );

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);
    };
}
