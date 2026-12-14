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
        inherit (style) flattenStrings;

        color =
          fg: bg: text:
          let
            opt = str: format: if isNull str || lib.stringLength str == 0 then "" else format;
          in
          "[${flattenStrings text}](${opt fg "fg:${fg}"} ${opt bg "bg:${bg}"})";

        inherit (style.getTextStyling { applyColor = color; })
          ct
          bubble
          bubble1
          getDividerNoPadding
          ;

        bubble' = texts: flattenStrings (bubble texts);
        bubble1' = color: text: flattenStrings (bubble1 color text);

        conditional = x: [
          "("
          x
          ")"
        ];
        variable = x: conditional "\$${x}";
        module = x: conditional "\$${x} ";
      in
      {
        format = flattenStrings [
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
            status_format = flattenStrings [
              (variable "status")
              (conditional [
                " SIG"
                (variable "signal_name")
                "?"
              ])
            ];
            genFormat =
              x:
              bubble' [
                (ct "text" "󱎘 ")
                (ct "red" x)
              ];
          in
          {
            recognize_signal_code = true;
            map_symbol = true;
            pipestatus = true;
            pipestatus_format = genFormat "$pipestatus";
            format = genFormat status_format;
            pipestatus_segment_format = status_format;
            pipestatus_separator =
              " " + getDividerNoPadding "red" "text" + getDividerNoPadding "text" "red" + " ";
          };
        cmd_duration = {
          min_time = 2000;
          format = bubble' [
            (ct "text" "󱎫 ")
            (ct "teal" "$duration")
          ];
        };
        username = {
          format = bubble1' "pink" "$user";
          show_always = true;
        };
        directory = {
          truncation_length = 6;
          truncate_to_repo = true;
          format = bubble1' "mauve" [
            "$path"
            (conditional " $read_only")
          ];
          truncation_symbol = "…/";
          read_only = "󰌾 ";
          repo_root_style = "foo";
          repo_root_format = bubble' [
            (ct "text" "󰊢 ")
            (ct "mauve" [
              "$repo_root"
              "$path"
              (conditional " $read_only")
            ])
          ];
        };
        git_branch = {
          format = bubble' [
            (ct "text" "󰘬 ")
            (ct "blue" "$branch")
          ];
          ignore_branches = [
            "master"
            "main"
            "HEAD"
          ];
        };
        git_state = {
          format = bubble' [
            (ct "text" "󰊢 ")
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
          format = bubble1' "teal" "󱄅 ";
        };
        jobs = {
          symbol_threshold = 1;
          number_threshold = 1;
          format = bubble' [
            (ct "text" "jobs")
            (ct "yellow" "$number")
          ];
        };
        sudo = {
          format = bubble1' "red" "sudo";
        };
      };
  };
}
