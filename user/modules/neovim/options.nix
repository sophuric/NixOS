{
  programs.nixvim.opts = {
    number = true;
    relativenumber = true;
    autoindent = true;
    expandtab = false;
    shiftwidth = 4;
    smartindent = true;
    tabstop = 4;
    softtabstop = 4;

    termguicolors = true;

    wildmenu = true;

    mouse = "a";

    foldenable = true;
    foldlevelstart = 5;
  };
  programs.nixvim.clipboard.register = "unnamedplus";
}
