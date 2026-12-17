{
  pkgs,
  inputs,
  ...
}:
{
  programs.nixvim = {
    extraPackages =
      with inputs.nixvim.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}; [
        nixfmt
        shfmt
        stylua
        rustc
        cargo
        clippy
        rustfmt
        scalafmt
      ];
    plugins.lspconfig.enable = true;
    lsp = {
      servers = {
        bashls.enable = true;
        clangd.enable = true;
        lua_ls.enable = true;
        nixd.enable = true;
        ts_ls.enable = true;
        rust_analyzer = {
          enable = true;
          config.settings.rust-analyzer = {
            check = {
              command = "clippy";
            };
          };
        };
        metals = {
          enable = true;
          config = {
            init_options = {
              statusBarProvider = "off";
            };
          };
        };
        wgsl_analyzer.enable = true;
        taplo.enable = true;
      };
    };
  };
}
