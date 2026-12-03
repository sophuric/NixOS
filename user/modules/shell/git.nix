{ ... }: {
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      commit.gpgSign = true;
      tag.gpgSign = true;
      alias = {
        sub = "submodule";
        subc = "submodule update --init --recursive";
        unstage = "restore --staged";
        r = "remote";
        rebase-preserve = ''-c rebase.instructionFormat='%s%nexec GIT_COMMITTER_DATE="%cD" GIT_COMMITTER_NAME="%cn" GIT_COMMITTER_EMAIL="%ce" git commit --amend --no-edit --reset-author --date="%cD"' rebase -i''; # preserve commit date/username
      };
      user = {
        email = "48314599+sophuric@users.noreply.github.com";
        name = "sophur";
      };
      init.defaultBranch = "main";
      color.ui = "auto";
      # see git-log(1) "PRETTY FORMATS" and git-config(1) "Values"
      color.decorate = {
        branch = "green";
        remoteBranch = "blue";
        tag = "yellow";
        stash = "magenta";
        HEAD = "red";
        grafted = "blue";
      };
      log.decorate = "short";
      log.date = "format-local:%Y-%m-%d %a %H:%M:%S";
      format.pretty = ''
        format:Commit %C(magenta)%H%C(blue)% D%C(default)

         %C(black)◖%C(magenta black)%s%C(black default)◗

        Commit: %cn %C(default dim)<%C(nodim default)%ce%C(default dim)> - %C(nodim)%cd%C(default)
        Author: %an %C(default dim)<%C(nodim default)%ae%C(default dim)> - %C(nodim)%ad%C(default)
        Signed: %C(green)%G?%C(yellow)% GT%C(default dim) -%C(nodim)% GS%C(default dim) -%C(nodim)% GK%C(default)
        %C(default)%+b%C(default)%C(black ul)%<|(-1)%C() %C(noul default)'';
      url = {
        "https://github.com/" = {
          insteadOf = [
            "gh:"
            "github:"
          ];
        };
      };
    };
    signing = {
      key = "EAB0A643ABD82124552040FE39F3751CDD35BB5F";
      signByDefault = true;
    };
  };
}
