lissajous[a_, b_, delta_] := {Sin[a t + delta], Sin[b t]}

lobes[a_, b_] := Module[{ts = Range[0.01, 2 Pi/GCD[a, b] + 0.01, 0.001]},
  Count[Differences@Sign@Differences[#], -2] & /@ (lissajous[a, b, 1] /. t -> ts)]

ratios = {{1, 2}, {2, 3}, {3, 4}, {3, 5}, {4, 5}, {2, 4}};

table = {StringRiffle[#, ":"], Round[N[2 Pi/GCD @@ #], 0.001],
    Sequence @@ lobes @@ #} & /@ ratios;
Export["tabela.csv",
  Prepend[table, {"a:b", "Period (s)", "Side lobes", "Top lobes"}]];

panel[{a_, b_}, delta_] := ParametricPlot[Evaluate[lissajous[a, b, delta]],
  {t, 0, 2 Pi}, PlotRange -> 1.1, Axes -> False, Frame -> True,
  FrameTicks -> None, PlotStyle -> Thick, PlotLabel -> Row[{a, ":", b}],
  BaseStyle -> {FontSize -> 14}, ImageSize -> 180]

frames = Table[Rasterize[Labeled[
    Grid[Partition[panel[#, delta] & /@ ratios, 3]],
    Row[{"x = sin(a t + δ),  y = sin(b t),  δ = ",
      NumberForm[N[delta/Pi], {3, 2}], " π"}], Top,
    LabelStyle -> {FontSize -> 15, FontFamily -> "Arial"}],
    ImageResolution -> 72, Background -> White],
  {delta, 0, 2 Pi - Pi/20, Pi/20}];
Export["animacao.gif", frames, "AnimationRepetitions" -> Infinity,
  "DisplayDurations" -> 0.12];
