{ pkgs, inputs, ... }: {
  home.packages = [
    inputs.fluxer.packages.${pkgs.stdenv.hostPlatform.system}.fluxer
  ];
}
