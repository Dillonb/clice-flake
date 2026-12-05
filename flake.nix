{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      targets = {
        x86_64-linux = [
          "x86_64-unknown-linux-gnu"
          "sha256-ndGBqsnIHK52slXpU9ohyeYD/FtAZEfrJsler2ftlpo="
        ];
        aarch64-linux = [
          "aarch64-unknown-linux-gnu"
          "sha256-t+ts5lr7nNxSKdrfGxpWFIXc2ykqBtaIV81gl3FvCLo="
        ];
        aarch64-darwin = [
          "aarch64-apple-darwin"
          "sha256-lBrNbsTHRkRKVABkUiCc0O+Y9aNO7lCJUgAWxApB+Cw="
        ];
      };
    in
    {
      packages = builtins.mapAttrs (
        system: target:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          version = "1.0.0";
        in
        rec {
          default = clice;
          clice = pkgs.stdenvNoCC.mkDerivation {
            pname = "clice";
            inherit version;
            src = pkgs.fetchurl {
              url = "https://github.com/clice-io/clice/releases/download/v${version}/clice-${version}.${builtins.elemAt target 0}.tar.gz";
              hash = builtins.elemAt target 1;
            };
            nativeBuildInputs = pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.autoPatchelfHook;
            installPhase = ''
              mkdir -p $out
              cp -r bin lib $out/
            '';
            meta.mainProgram = "clice";
          };
        }
      ) targets;
    };
}
