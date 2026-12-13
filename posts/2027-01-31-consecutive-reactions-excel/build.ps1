$dir = $PSScriptRoot
$py = 'C:\Users\ProfM\AppData\Local\Python\bin\python.exe'
$inv = [Globalization.CultureInfo]::InvariantCulture
function Format-Num($v, $f) { ([double]$v).ToString($f, $inv) }
$frames = Join-Path $dir 'quadros'
New-Item -ItemType Directory -Force $frames | Out-Null
$last = 1002
$xl = New-Object -ComObject Excel.Application
$xl.Visible = $false
$xl.DisplayAlerts = $false
$oldSys = $xl.UseSystemSeparators
$oldDec = $xl.DecimalSeparator
$oldTho = $xl.ThousandsSeparator
try {
  $xl.DecimalSeparator = '.'
  $xl.ThousandsSeparator = ','
  $xl.UseSystemSeparators = $false
  $wb = $xl.Workbooks.Add()
  $ws = $wb.Worksheets.Item(1)
  $ws.Name = 'Reactions'
  $wb.Names.Add('kA', '=Reactions!$B$3') | Out-Null
  $wb.Names.Add('kB', '=Reactions!$B$4') | Out-Null
  $wb.Names.Add('h', '=Reactions!$B$5') | Out-Null
  $params = @(
    @('Parameter', 'Value'),
    @('CA0 (mol/L)', 1),
    @('kA (1/min)', 0.5),
    @('kB (1/min)', 0.2),
    @('h (min)', 0.02),
    @('t plot (min)', 20),
    @('CB max Euler', '=MAX(E:E)'),
    @('tmax Euler', '=INDEX(C:C,MATCH(B7,E:E,0))'),
    @('CB max exact', '=B2*(kA/kB)^(kB/(kB-kA))'),
    @('tmax exact', '=LN(kB/kA)/(kB-kA)'),
    @('Sum at 20 min', "=SUM(D$($last):F$($last))")
  )
  for ($r = 0; $r -lt $params.Count; $r++) {
    $ws.Cells.Item($r + 1, 1).Value2 = $params[$r][0]
    $v = $params[$r][1]
    if ($v -is [string]) { $ws.Cells.Item($r + 1, 2).Formula = $v } else { $ws.Cells.Item($r + 1, 2).Value2 = [double]$v }
  }
  $head = 't (min)', 'CA (mol/L)', 'CB (mol/L)', 'CC (mol/L)'
  for ($c = 0; $c -lt 4; $c++) { $ws.Cells.Item(1, $c + 3).Value2 = $head[$c] }
  $ws.Range('C2').Value2 = 0.0
  $ws.Range('D2').Formula = '=B2'
  $ws.Range('E2').Value2 = 0.0
  $ws.Range('F2').Value2 = 0.0
  $ws.Range("C3:C$last").Formula = '=C2+h'
  $ws.Range("D3:D$last").Formula = '=D2-kA*D2*h'
  $ws.Range("E3:E$last").Formula = '=E2+(kA*D2-kB*E2)*h'
  $ws.Range("F3:F$last").Formula = '=F2+kB*E2*h'
  $ws.Range("G2:I$last").Formula = '=IF($C2<=$B$6,D2,NA())'
  $ws.Range('G1').Value2 = 'A plot'
  $ws.Range('H1').Value2 = 'B plot'
  $ws.Range('I1').Value2 = 'C plot'
  $ws.Range('A1:I1').Font.Bold = $true
  $ws.Range("C2:C$last").NumberFormat = '0.00'
  $ws.Range("D2:F$last").NumberFormat = '0.0000'
  $ws.Range('B7:B11').NumberFormat = '0.0000'
  $co = $ws.ChartObjects().Add(500, 10, 450, 337.5)
  $ch = $co.Chart
  $ch.ChartType = 75
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $spec = @(@('A', 'G', 0xC2660A), @('B (intermediate)', 'H', 0x2D7FE8), @('C', 'I', 0x3C9A2E))
  foreach ($sp in $spec) {
    $s = $ch.SeriesCollection().NewSeries()
    $s.Name = $sp[0]
    $s.XValues = $ws.Range("C2:C$last")
    $s.Values = $ws.Range("$($sp[1])2:$($sp[1])$last")
    $s.Format.Line.ForeColor.RGB = $sp[2]
    $s.Format.Line.Weight = 3
  }
  $ch.Axes(1).MinimumScale = 0
  $ch.Axes(1).MaximumScale = 20
  $ch.Axes(1).MajorUnit = 5
  $ch.Axes(1).TickLabels.NumberFormat = '0'
  $ch.Axes(2).MinimumScale = 0
  $ch.Axes(2).MaximumScale = 1
  $ch.Axes(2).MajorUnit = 0.2
  $ch.Axes(2).TickLabels.NumberFormat = '0.0'
  foreach ($a in 1, 2) {
    $ch.Axes($a).HasTitle = $true
    $ch.Axes($a).AxisTitle.Font.Size = 14
    $ch.Axes($a).TickLabels.Font.Size = 13
  }
  $ch.Axes(1).AxisTitle.Text = 'Time (min)'
  $ch.Axes(2).AxisTitle.Text = 'Concentration (mol/L)'
  $ch.HasTitle = $true
  $ch.ChartTitle.Font.Size = 15
  $ch.HasLegend = $true
  $ch.Legend.Position = -4107
  $ch.Legend.Font.Size = 13
  $arrow = [char]0x2192
  $n = 40
  for ($i = 0; $i -lt $n; $i++) {
    $ws.Range('B6').Value2 = [double](0.5 * ($i + 1))
    $xl.Calculate()
    $t = $ws.Range('B6').Value2
    $ch.ChartTitle.Text = "A $arrow B $arrow C, t = " + (Format-Num $t '0.0') + ' min'
    $ch.Export((Join-Path $frames ('f_{0:000}.png' -f $i))) | Out-Null
  }
  $ws.Range('B6').Value2 = 20
  $xl.Calculate()
  $rows = foreach ($r in 1..12) { (1..6 | ForEach-Object { [string]$ws.Cells.Item($r, $_).Formula }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  $g = { param($a) Format-Num $ws.Range($a).Value2 '0.0000' }
  $csv = @(
    'Quantity,Euler,Exact,Difference',
    "t max (min),$(& $g 'B8'),$(& $g 'B10'),$(Format-Num ($ws.Range('B8').Value2 - $ws.Range('B10').Value2) '0.0000')",
    "CB max (M),$(& $g 'B7'),$(& $g 'B9'),$(Format-Num ($ws.Range('B7').Value2 - $ws.Range('B9').Value2) '0.0000')",
    "A+B+C (M),$(& $g 'B11'),$(& $g 'B2'),$(Format-Num ($ws.Range('B11').Value2 - $ws.Range('B2').Value2) '0.0000')"
  )
  [IO.File]::WriteAllLines((Join-Path $dir 'tabela.csv'), $csv, (New-Object Text.UTF8Encoding $false))
  $csv
  'CA,CB,CC at t=5: ' + $ws.Range('D252').Value2 + ', ' + $ws.Range('E252').Value2 + ', ' + $ws.Range('F252').Value2 + ' (t=' + $ws.Range('C252').Value2 + ')'
  $tmp = Join-Path $env:TEMP 'consecutive_reactions.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'consecutive_reactions.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  "restored sys=" + $xl.UseSystemSeparators + " (original " + $oldSys + ")"
  $xl.Quit()
  $s = $ch = $co = $ws = $wb = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
  $xl = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
Push-Location $dir
& $py ../_ferramentas/frames_to_gif.py quadros animacao.gif 100
& $py ../_ferramentas/render_table.py tabela.csv tabela.png 'Consecutive reactions A → B → C: Euler vs exact'
& $py ../_ferramentas/render_sheet.py formulas.tsv codigo.png
Remove-Item -Recurse -Force quadros
Pop-Location
