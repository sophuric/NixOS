{ config, util, ... }: {
  home.shellAliases = {
    "nixos-update" = "sudo nixos-rebuild switch --flake ~/.nixos";
    cd = "z";
    exa = "eza";
    ls = "eza";
    lr = "eza --sort modified";
    tree = "ls --tree";
    less = "less --RAW-CONTROL-CHARS --quit-on-intr";
    pager = util.terminalPager { file = ""; };
    grep = "grep --color=auto";
    fgrep = "fgrep --color=auto";
    egrep = "egrep --color=auto";
    diff = "diff --color=auto";
    cp = "cp -i --one-file-system";
    rm = "rm -i --one-file-system";
    mv = "mv -i";
    sudo = "sudo ";
    gdiff = "git diff";
    glog = "git log";
    gadd = "git add";
    ginfo = "git info";
    grm = "git rm --cached";
    gstatus = "git status";
    commit = "git commit";
    push = "git push";
    pull = "git pull";
    clone = "git clone";
    ca = "git commit";
    rsy = "rsync --one-file-system --xattrs --acls --archive --hard-links --atimes --times --numeric-ids --info=progress2"; # preserves literally everything about files
    tarall = "tar --one-file-system --xattrs --acls --numeric-owner --preserve-permissions --xattrs-include='*' --atime-preserve";
    clip = "wl-copy";
    copy = "wl-copy";
    paste = "wl-paste";
    mpvlive = "mpv --profile=low-latency --cache=no --untimed";
    mpva = "mpv --no-video";
    cat = "bat";
    n = "nix-shell -p";
  };
}
