catenary[span_, length_] := Module[{u, a},
  u = s /. FindRoot[Sinh[s]/s == length/span, {s, 1}];
  a = span/(2 u);
  Function[x, a (Cosh[x/a] - Cosh[u])]]

parabola[span_, sag_] := Function[x, sag ((2 x/span)^2 - 1)]

arcLength[f_, span_] := NIntegrate[Sqrt[1 + f'[x]^2], {x, -span/2, span/2}]

compare[length_] := Module[{c = catenary[2, length], p},
  p = parabola[2, -c[0]];
  ToString[NumberForm[#, {5, 3}]] & /@ {length, -c[0], arcLength[p, 2],
    100 Max[Abs[c[#] - p[#]] & /@ Range[-1, 1, 0.01]]}]

table = compare /@ {2.1, 2.5, 3., 3.5, 4.};
Export["tabela.csv", Prepend[table,
  {"Chain (m)", "Sag (m)", "Parab. (m)", "Gap (cm)"}]];

frame[length_] := With[{c = catenary[2, length]},
  Plot[{c[x], parabola[2, -c[0]][x]}, {x, -1, 1},
   PlotRange -> {{-1.1, 1.1}, {-1.7, 0.15}}, AspectRatio -> Automatic,
   PlotStyle -> {{Thick, RGBColor[0.04, 0.4, 0.76]}, {Thick, Dashed, Orange}},
   PlotLegends -> Placed[{"Catenary", "Parabola, same sag"}, Below],
   Epilog -> {PointSize[0.025], Point[{{-1, 0}, {1, 0}}]},
   Axes -> False, Frame -> True, FrameLabel -> {"x (m)", "y (m)"},
   PlotLabel -> Row[{"Span 2 m, chain length ", NumberForm[length, {3, 2}], " m"}],
   BaseStyle -> {FontSize -> 14}, ImageSize -> 560]]

lengths = Range[2.05, 4, 0.065];
frames = Rasterize[frame[#], ImageResolution -> 72] & /@
  Join[lengths, Reverse[lengths[[2 ;; -2]]]];
Export["animacao.gif", frames, "AnimationRepetitions" -> Infinity,
  "DisplayDurations" -> 0.1];
