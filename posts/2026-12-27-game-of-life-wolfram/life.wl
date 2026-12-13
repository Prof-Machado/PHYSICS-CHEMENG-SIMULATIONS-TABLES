life[board_, n_] := CellularAutomaton[
  {224, {2, {{2, 2, 2}, {2, 1, 2}, {2, 2, 2}}}, {1, 1}}, board, n]

shape[b_] := With[{p = Position[b, 1]},
  With[{c = Min /@ Transpose[p]}, {c, (# - c) & /@ p}]]

period[p_] := Module[{g = shape /@ life[ArrayPad[p, 8], 8], k},
  k = SelectFirst[Range[8], g[[# + 1, 2]] == g[[1, 2]] &];
  {k, g[[k + 1, 1]] - g[[1, 1]]}]

patterns = <|"Block" -> {{1, 1}, {1, 1}}, "Blinker" -> {{1, 1, 1}},
  "Toad" -> {{0, 1, 1, 1}, {1, 1, 1, 0}},
  "Beacon" -> {{1, 1, 0, 0}, {1, 1, 0, 0}, {0, 0, 1, 1}, {0, 0, 1, 1}},
  "Glider" -> {{0, 1, 0}, {0, 0, 1}, {1, 1, 1}},
  "Spaceship" -> {{0, 1, 0, 0, 1}, {1, 0, 0, 0, 0},
    {1, 0, 0, 0, 1}, {1, 1, 1, 1, 0}}|>;

table = KeyValueMap[{#1, Total[#2, 2], Sequence @@ period[#2]} &, patterns];
Export["tabela.csv", Prepend[table, {"Pattern", "Cells", "Period", "Shift"}]];

t = ArrayPad[#, {{3, 7 - Length[#]}, {3, 7 - Length[First[#]]}}] & /@
  Values[patterns];
board = ArrayPad[ArrayFlatten[{{t[[1]], t[[2]], t[[3]], t[[4]]},
  {0, 0, 0, t[[6]]}, {t[[5]], 0, 0, 0}}], {{0, 10}, {0, 0}}];

frames = MapIndexed[Rasterize[ArrayPlot[#1,
    Mesh -> True, MeshStyle -> GrayLevel[0.9],
    ColorRules -> {1 -> RGBColor[0.04, 0.4, 0.76], 0 -> White},
    PlotLabel -> Row[{"Conway's Game of Life, generation ", First[#2] - 1}],
    BaseStyle -> {FontSize -> 14}, ImageSize -> 560], ImageResolution -> 72] &,
  life[board, 47]];
Export["animacao.gif", frames, "AnimationRepetitions" -> Infinity,
  "DisplayDurations" -> Append[ConstantArray[0.15, 47], 1.5]];
