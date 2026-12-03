{ lib, ... }:
let
  inherit (lib)
    concatLists
    zipAttrsWith
    isAttrs
    isList
    isInt
    isString
    length
    stringLength
    seq
    trace
    replaceStrings
    elemAt
    genList
    filter
    concatStrings
    ;
  traceAll = builtins.foldl' (_: x: builtins.trace x null) null;
  mergeCustom =
    selfMergeFunc: other: x:
    if length x == 1 then
      lib.head x
    else if length x > 1 && lib.all isAttrs x then
      zipAttrsWith (name: selfMergeFunc) x
    else if length x > 1 && lib.all isList x then
      concatLists x
    else
      other x (
        # Doesn't match other conditions, fail
        if length x == 0 then
          throw "Cannot merge no items"
        else
          trace "Trying to merge" seq (traceAll x) throw "Don't know how to merge this"
      );
in
rec {
  # Recursively merge attrset or list
  # This is because {a.b=2;}//{a.c=3;} will produce {a={c=3;};} because // doesn't recursively merge an attrset
  merge = mergeCustom merge (x: fail: fail);
  mergeFirst = mergeCustom mergeFirst (x: fail: if length x > 0 then lib.head x else fail);
  mergeLast = mergeCustom mergeLast (x: fail: if length x > 0 then lib.last x else fail);

  allSystems = lib.systems.flakeExposed;

  ensureList = x: if isList x then x else [ x ];

  trimNewlines = x: (replaceStrings [ "\n" "\r" ] [ "" "" ] x);

  startsWith = string: substring: ((lib.substring 0 (stringLength substring) string) == substring);
  endsWith =
    string: substring:
    (
      if stringLength string >= stringLength substring then
        (
          (lib.substring ((stringLength string) - (stringLength substring)) (stringLength substring) string)
          == substring
        )
      else
        false
    );

  replacePrefix =
    string: substring: newSubstring:
    (
      if startsWith string substring then
        newSubstring + (lib.substring (stringLength substring) (stringLength string) string)
      else
        string
    );
  replaceSuffix =
    string: substring: newSubstring:
    (
      if endsWith string substring then
        (lib.substring 0 ((stringLength string) - stringLength substring) string) + newSubstring
      else
        string
    );

  indexesOf =
    string: substring:
    (map (x: substring == lib.substring x (stringLength substring) string) (
      lib.lists.range 0 (stringLength string - stringLength substring)
    ));
  firstIndexOf =
    string: substring: (lib.lists.findFirstIndex (x: x) null (indexesOf string substring));

  sortedListEquals = list1: list2: (lib.sort lib.lessThan list1) == (lib.sort lib.lessThan list2);

  escapeCss = x: ''"${lib.strings.escape [ ''"'' "\n" ] x}"'';

  listIndices =
    list:
    genList (index: {
      inherit index;
      value = elemAt list index;
    }) (length list);
  filterIndices = predicate: list: filter (x: predicate x.index x.value) (listIndices list);
  mapIndices = mapFunc: list: map (x: mapFunc x.index x.value) (listIndices list);

  groupEvery =
    n: list:
    if n <= 0 then
      throw "in groupEvery, n (${toString n}) must be greater than 0"
    else if lib.mod (length list) n != 0 then
      throw "in groupEvery, the list length (${toString (length list)}) is not divisible by n (${toString n})"
    else
      (genList (majorIndex: lib.sublist (majorIndex * n) n list) (length list / n));
  mapEvery =
    mapFunc: n: list:
    map mapFunc (groupEvery n list);

  # recursively apply mapFunc
  recursiveApply =
    applyFunc: list: map (x: if isList x then applyFunc (recursiveApply applyFunc x) else x) list;
  recursiveApplyRoot = applyFunc: list: applyFunc (recursiveApply applyFunc list);

  recursiveMap = mapFunc: list: recursiveApply (map mapFunc) list;
  recursiveMapRoot = mapFunc: list: map mapFunc (recursiveMap mapFunc list);

  repeatString = times: string: concatStrings (genList (x: string) times);
  repeatSpaces = times: repeatString times " ";

  terminalPager =
    {
      scrollToBottom ? false,
      file ? null,
    }:
    # https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.scrollback_pager
    "nvim --cmd 'set eventignore=FileType' -S ${lib.escapeShellArg ./terminal_pager.lua}${lib.optionalString scrollToBottom " +'$'"} ${
      if isNull file then "-" else "-- " + file
    }";

  isInt0Greater = x: isInt x && x >= 0;
  isInt1Greater = x: isInt x && x >= 1;
  isByte = x: isInt x && x >= 0 && x <= 255;
  isChar = x: isString x && stringLength x == 1;

  padCharacters =
    char: number: str:
    assert isChar char;
    repeatString (lib.max 0 (number - stringLength str)) char;
  padStart =
    char: number: str:
    padCharacters char number str + str;
  padEnd =
    char: number: str:
    str + padCharacters char number str;

  unreachable = throw "unreachable";
}
