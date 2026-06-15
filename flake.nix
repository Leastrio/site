{
  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem
    (
      system: let
        pkgs = import nixpkgs {
          inherit system;
        };

        erlangVersion = "erlang_28";
        elixirVersion = "elixir_1_19";

        elixir = pkgs.beam.packages.${erlangVersion}.${elixirVersion};
        erlang = pkgs.beam.interpreters.${erlangVersion};
      in rec {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            elixir
            erlang
            pkgs.nodejs
            pkgs.tailwindcss_4
            pkgs.watchman
          ];
          ERL_AFLAGS = "-kernel shell_history enabled";
          TAILWIND_PATH = "${pkgs.lib.getExe pkgs.tailwindcss_4}";
        };
      }
    );
}
