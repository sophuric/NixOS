{
  util,
  lib,
  config,
  ...
}:
{
  programs.nixvim.keymaps =
    let
      nixvim = config.lib.nixvim;
      all = [
        ""
        "t"
        "l"
      ];
      inherit (lib) isString isAttrs;
      inherit (nixvim) mkRaw;
      isRaw = x: x ? __raw;
      func = x: mkRaw "(function() ${x} end)";
      lspBuf = x: func "vim.lsp.buf.${x}()";
    in
    lib.mapAttrsToList
      (
        name: value:
        util.mergeLast [
          {
            key = name;
            options = {
              noremap = true;
              silent = true;
            };
          }
          (if isString value || isRaw value then { action = value; } else value)
        ]
      )
      {
        "<MiddleMouse>" = {
          action = "";
          mode = all;
        };
        "<2-MiddleMouse>" = {
          action = "";
          mode = all;
        };
        "<3-MiddleMouse>" = {
          action = "";
          mode = all;
        };
        "<4-MiddleMouse>" = {
          action = "";
          mode = all;
        };
        "<C-Q>" = "<cmd>bd<CR>";
        "<C-S-Q>" = "<cmd>bd<CR>";
        "<C-T>" = "<cmd>enew<CR>";
        "<C-S-T>" = "<cmd>enew<CR>";
        "<C-`>" = "<cmd>BufferLineCycleNext<CR>";
        "<C-Tab>" = "<cmd>BufferLineCycleNext<CR>";
        "<C-Right>" = "<cmd>BufferLineCycleNext<CR>";
        "<C-S-Right>" = "<cmd>BufferLineCycleNext<CR>";
        "<C-S-`>" = "<cmd>BufferLineCyclePrev<CR>";
        "<C-S-Tab>" = "<cmd>BufferLineCyclePrev<CR>";
        "<C-Left>" = "<cmd>BufferLineCyclePrev<CR>";
        "<C-S-Left>" = "<cmd>BufferLineCyclePrev<CR>";
        "<C-/>" = {
          action = "<cmd>let @/ = \"\"<CR>";
          options.desc = "Clear search query";
        };
        "<C-S-/>" = {
          action = "/\\<\\><Left><Left>";
          options.desc = "Search word";
          options.silent = false;
        };
        "<C-Up>" = {
          action = "g<Up>";
          options.desc = "Go up visual line";
        };
        "<C-Down>" = {
          action = "g<Down>";
          options.desc = "Go down visual line";
        };
        "<C-Backspace>" = {
          action = "db";
          options.desc = "Backspace word";
        };
        "<C-Delete>" = {
          action = "dw";
          options.desc = "Delete word";
        };

        "gra" = lspBuf "code_action";
        "<A-Enter>" = lspBuf "code_action";
        "gz" = lspBuf "code_action";

        "grx" = func "vim.lsp.codelens.runs()";

        "gO" = lspBuf "document_symbol";

        "gd" = lspBuf "definition";
        "gD" = lspBuf "references";
        "gt" = lspBuf "type_definition";
        "gi" = lspBuf "implementation";

        "gq" = lspBuf "format";
        "<C-k><C-d>" = lspBuf "format";

        "grn" = lspBuf "rename";
        "<C-k><C-r>" = lspBuf "rename";

        K = lspBuf "hover";

        # TOOD: Tree view ^O
      };
}
