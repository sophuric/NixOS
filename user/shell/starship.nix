{ lib, util, ... }:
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
        style = style: text: "[${flatten text}](${style})";
        style' =
          fg: bg:
          let
            opt = str: format: if isNull str || lib.stringLength str == 0 then "" else format;
          in
          style "${opt fg "fg:${fg}"} ${opt bg "bg:${bg}"}";
        styleBoth = color: style' color color;
        defaultArrowDivider = 1;
        arrowDividerNoSpace =
          index: leftColor: rightColor:
          let
            divider = lib.elemAt [
              "#"
              "-"
              "#"
              "-"
            ] index;
            flip = lib.substring 0 1 divider == "#";
          in
          style' (if flip then leftColor else rightColor) (if flip then rightColor else leftColor) (
            lib.substring 1 (-1) divider
          );
        arrowDivider =
          index: leftColor: rightColor:
          styleBoth leftColor " " + arrowDividerNoSpace index leftColor rightColor + styleBoth rightColor " ";
        arrowDividerNoSpaceDouble =
          index: leftColor: middleColor: rightColor:
          arrowDividerNoSpace index leftColor middleColor + arrowDividerNoSpace index middleColor rightColor;
        arrowDividerDouble =
          index: leftColor: middleColor: rightColor:
          styleBoth leftColor " "
          + arrowDividerNoSpaceDouble index leftColor middleColor rightColor
          + styleBoth rightColor " ";
        bubble' =
          dividerIndex: texts:
          style' (lib.head texts).color null ""
          + styleBoth (lib.head texts).color " "
          + lib.concatStrings (
            util.mapIndices (
              index: value:
              # divider with the previous style
              (lib.optionalString (index > 0) (
                arrowDivider dividerIndex (lib.elemAt texts (index - 1)).color value.color
              ))
              + style' "base" value.color value.text
            ) texts
          )
          + styleBoth (lib.last texts).color " "
          + style' (lib.last texts).color null "";
        ct = color: text: {
          inherit color;
          inherit text;
        };
        bubble = bubble' defaultArrowDivider;
        bubble1 = color: text: bubble' util.unreachable [ (ct color text) ];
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
          (style "text" "  ")
        ];
        continuation_prompt = style "bright-black" "  ";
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
            pipestatus_separator = arrowDividerDouble defaultArrowDivider "red" "text" "red";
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
