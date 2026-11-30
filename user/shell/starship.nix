{
  lib,
  style,
  util,
  ...
}:
{
  catppuccin.starship.enable = true;
  # Credit to https://github.com/CallMeEchoCodes/NixOS/blob/98e05f4d4ec0573308a9605f7ff9f3ab264eea0f/home/echo/shell.nix#L85-L124
  programs.starship = {
    enable = true;
    presets = [
      "nerd-font-symbols"
    ];
    settings =
      let
        color =
          fg: bg: text:
          let
            opt = str: format: if isNull str || lib.stringLength str == 0 then "" else format;
          in
          "[${flatten text}](${opt fg "fg:${fg}"} ${opt bg "bg:${bg}"})";

        inherit (style.getTextStyling { applyColor = color; })
          ct
          bubble
          bubble1
          getDividerNoPadding
          ;

        conditional = x: [
          "("
          x
          ")"
        ];
        variable = x: conditional "\$${x}";
        module = x: conditional "\$${x} ";
        flatten = x: if lib.isList x then util.flatMapRoot lib.concatStrings x else x;
      in
      {
        format = flatten [
          "\n"
          (conditional [
            # Show info about the previously ran command
            " "
            (module "cmd_duration")
            (module "status")
            "\n\n"
          ])
          " "
          (module "username")
          (module "directory")
          (module "sudo")
          (module "git_branch")
          (module "git_state")
          (module "nix_shell")
          (module "jobs")
          "\n"
          (color "text" null "  ")
        ];
        continuation_prompt = color "bright-black" null "  ";
        add_newline = false;
      }
      // lib.mapAttrs (_: x: { disabled = false; } // x) {
        status =
          let
            status_format = flatten [
              (variable "status")
              (conditional [
                " SIG"
                (variable "signal_name")
                "?"
              ])
            ];
          in
          rec {
            recognize_signal_code = true;
            map_symbol = true;
            pipestatus = true;
            pipestatus_format = bubble [
              (ct "text" "exit")
              (ct "red" "$pipestatus")
            ];
            format = lib.replaceStrings [ "$pipestatus" ] [ status_format ] pipestatus_format;
            pipestatus_segment_format = status_format;
            pipestatus_separator =
              " " + getDividerNoPadding "red" "text" + getDividerNoPadding "text" "red" + " ";
          };
        cmd_duration = {
          min_time = 2000;
          format = bubble [
            (ct "text" "took")
            (ct "teal" "$duration")
          ];
        };
        username = {
          format = bubble1 "pink" "$user";
          show_always = true;
        };
        directory = {
          truncation_length = 6;
          truncate_to_repo = true;
          format = bubble1 "mauve" "$path";
          truncation_symbol = "…/";
        };
        git_branch = {
          format = bubble [
            (ct "text" "branch")
            (ct "blue" "$branch")
          ];
          ignore_branches = [
            "master"
            "main"
            "HEAD"
          ];
        };
        git_state = {
          format = bubble [
            (ct "text" "git")
            (ct "peach" [
              "$state"
              (conditional " $progress_current/$progress_total")
            ])
          ];
          rebase = "rebasing";
          merge = "merging";
          revert = "reverting";
          cherry_pick = "cherry picking";
          bisect = "bisecting";
          am = "AM";
          am_or_rebase = "AM/rebasing";
        };
        nix_shell = {
          format = bubble1 "teal" "nix";
        };
        jobs = {
          symbol_threshold = 1;
          number_threshold = 1;
          format = bubble [
            (ct "text" "jobs")
            (ct "yellow" "$number")
          ];
        };
        sudo = {
          format = bubble1 "red" "sudo";
        };
      };
  };
}
