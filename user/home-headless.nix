{
  inputs,
  osConfig,
  ...
}:
{
  imports = [
    inputs.nur.modules.homeManager.default
    inputs.catppuccin.homeModules.catppuccin
    ./modules/neovim/neovim.nix
    ./modules/shell/shell.nix
  ];

  config = {
    catppuccin = {
      accent = osConfig.catppuccin.accent;
      flavor = osConfig.catppuccin.flavor;
      kvantum = {
        apply = true;
        enable = true;
      };
    };

    manual.html.enable = true;
    manual.json.enable = true;
    manual.manpages.enable = true;
    home.preferXdgDirectories = true;

    programs.kitty.enable = true; # for terminfo

    home.stateVersion = "25.05"; # Do not change
  };
}
