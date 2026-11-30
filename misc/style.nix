{ lib, util, ... }:
let
  inherit (lib)
    concatLists
    zipAttrsWith
    isAttrs
    isList
    isFunction
    isString
    isBool
    length
    stringLength
    seq
    trace
    replaceStrings
    elemAt
    genList
    filter
    ;
  inherit (util) repeatSpaces;
in
rec {
  # https://github.com/catppuccin/nix/blob/06f0ea19/modules/home-manager/fzf.nix#L8
  getPalette =
    config:
    let
      colors = (
        (lib.importJSON "${config.catppuccin.sources.palette}/palette.json")
        .${config.catppuccin.flavor}.colors
      );
    in
    colors // { accent = colors.${config.catppuccin.accent}; };

  getTerminalColor = null;

  paddedText = text: paddingLeft: paddingRight: {
    inherit text;
    inherit paddingLeft;
    inherit paddingRight;
  };

  getTextStyling =
    settings@{
      applyColor ? getTerminalColor, # function to apply
      left ? paddedText "" 0 1,
      leftColor ? null, # color on the left side
      leftFlipColor ? false, # true if foreground colour on the left side
      right ? paddedText "" 1 0,
      rightColor ? null, # color on the right side
      rightFlipColor ? false, # true if foreground colour on the right side
      divider ? paddedText "" 1 1, # string to use as the divider
      dividerFlipColor ? false, # true if the divider has foreground color on the left side
    }:
    # ""
    # ""
    # ""
    # ""
    let
      applyColorFlip =
        flip: fg: bg:
        applyColor (if flip then bg else fg) (if flip then fg else bg);
      applyColorBoth = c: applyColor c c;
      padText =
        leftColor: rightColor: paddingLeft: paddingRight: text:
        applyColorBoth leftColor (repeatSpaces paddingLeft)
        + text
        + applyColorBoth rightColor (repeatSpaces paddingRight);
    in
    rec {
      inherit settings;

      getDividerNoPadding =
        leftColor: rightColor: applyColorFlip dividerFlipColor rightColor leftColor divider.text;
      getDivider =
        leftColor: rightColor:
        padText leftColor rightColor divider.paddingLeft divider.paddingRight (
          getDividerNoPadding leftColor rightColor
        );

      getLeftNoPadding = rightColor: applyColorFlip leftFlipColor rightColor leftColor left.text;
      getLeft =
        rightColor:
        padText leftColor rightColor left.paddingLeft left.paddingRight (getLeftNoPadding rightColor);

      getRightNoPadding = leftColor: applyColorFlip rightFlipColor leftColor rightColor right.text;
      getRight =
        leftColor:
        padText leftColor rightColor right.paddingLeft right.paddingRight (getRightNoPadding leftColor);

      bubble =
        texts:
        getLeft (lib.head texts).color
        + lib.concatStrings (
          util.mapIndices (
            index: value:
            # divider with the previous color
            (lib.optionalString (index > 0) (getDivider (lib.elemAt texts (index - 1)).color value.color))
            + applyColor "base" value.color value.text
          ) texts
        )
        + getRight (lib.last texts).color;

      bubble1 = color: text: bubble [ (ct color text) ];
      ct = color: text: {
        inherit color;
        inherit text;
      };
    };
}
