{ lib, util, ... }:
let
  inherit (lib)
    isList
    concatStringsSep
    flatten
    ;
  inherit (util) repeatSpaces isByte padStart;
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

  toRGB =
    {
      r,
      g,
      b,
    }:
    "rgb(${toString r}, ${toString g}, ${toString b})";
  toHSL =
    {
      h,
      s,
      l,
    }:
    "hsl(${toString h}deg, ${toString (s * 100)}%, ${toString (l * 100)}%)";
  toHexNoHash =
    {
      r,
      g,
      b,
    }:
    let
      byte =
        x:
        assert isByte x;
        padStart "0" 2 (lib.toHexString x);
    in
    byte r + byte g + byte b;
  toHex = color: "#${toHexNoHash color}";

  getColorRGB = config: color: (getPalette config).${color}.rgb;
  getColorHex = config: color: toHex (getColorRGB config color); # if we want to change getColorRGB

  terminalColors =
    let
      uniqueEndColor = {
        # unique value so we can nest applyTerminalColor expressions
        _end_color = "<END_COLOR>";
      };
    in
    rec {
      escapeCode = numbers: "[${concatStringsSep ";" (map toString numbers)}m";

      applyColor =
        config: fg: bg: text:
        let
          c =
            color: number:
            if isNull color then
              [ ]
            else
              let
                rgb = (getColorRGB config color);
              in
              [
                number
                2
                rgb.r
                rgb.g
                rgb.b
              ];
          colorText = escapeCode (flatten [
            0
            (c fg 38)
            (c bg 48)
          ]);
        in
        [
          colorText
          (flattenStringsWith (x: if x == uniqueEndColor then colorText else x) text)
          uniqueEndColor
        ];

      flattenStrings = flattenStringsWith (x: if x == uniqueEndColor then escapeCode [ 0 ] else x);
    };

  flattenStrings = x: if isList x then util.recursiveApplyRoot lib.concatStrings x else x;

  flattenStringsWith =
    mapFunc: x:
    if isList x then util.recursiveApplyRoot (x: lib.concatStrings (map mapFunc x)) x else mapFunc x;

  paddedText = text: paddingLeft: paddingRight: {
    inherit text;
    inherit paddingLeft;
    inherit paddingRight;
  };

  getTextStyling =
    settings@{
      applyColor, # function to apply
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
      applyColor' =
        fg: bg: text:
        if isNull text then [ ] else applyColor fg bg text;
      applyColorFlip =
        flip: fg: bg:
        applyColor' (if flip then bg else fg) (if flip then fg else bg);
      applyColorBoth = c: applyColor' c c;
      padText = leftColor: rightColor: paddingLeft: paddingRight: text: [
        (applyColorBoth leftColor (repeatSpaces paddingLeft))
        text
        (applyColorBoth rightColor (repeatSpaces paddingRight))
      ];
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

      bubble = texts: [
        (getLeft (lib.head texts).color)
        (util.mapIndices (
          index: value:
          # divider with the previous color
          [
            (lib.optionalString (index > 0) (getDivider (lib.elemAt texts (index - 1)).color value.color))
            (applyColor' "base" value.color value.text)
          ]) texts)
        (getRight (lib.last texts).color)
      ];

      bubble1 = color: text: bubble [ (ct color text) ];
      ct = color: text: {
        inherit color;
        inherit text;
      };
    };
}
