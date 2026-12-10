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
        expert = pkgs.beam.packages.${erlangVersion}.expert;
      in {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            elixir
            erlang
            expert
            pkgs.nodejs
            pkgs.tailwindcss_4
            pkgs.watchman
            pkgs.tailwindcss-language-server
          ];
          ERL_AFLAGS = "-kernel shell_history enabled";
          TAILWIND_PATH = "${pkgs.lib.getExe pkgs.tailwindcss_4}";
        };
      }
    );
}
