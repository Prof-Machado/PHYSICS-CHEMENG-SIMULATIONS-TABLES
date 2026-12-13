$dir = $PSScriptRoot
$py = 'C:\Users\ProfM\AppData\Local\Python\bin\python.exe'
$inv = [Globalization.CultureInfo]::InvariantCulture
function Format-Num($v, $f) { ([double]$v).ToString($f, $inv) }
$frames = Join-Path $dir 'quadros'
New-Item -ItemType Directory -Force $frames | Out-Null
$last = 126
$temps = 330, 345, 360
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
  $ws.Name = 'Reactor'
  $wb.Names.Add('pre', '=Reactor!$B$2') | Out-Null
  $wb.Names.Add('Ea', '=Reactor!$B$3') | Out-Null
  $wb.Names.Add('Rg', '=Reactor!$B$4') | Out-Null
  $params = @(@('Parameter', ''), @('A (1/min)', 1e10), @('Ea (J/mol)', 75000), @('R (J/mol K)', 8.314), @('t plot', 60), @('t table', 30))
  for ($r = 0; $r -lt $params.Count; $r++) {
    $ws.Cells.Item($r + 1, 1).Value2 = $params[$r][0]
    if ($r -gt 0) { $ws.Cells.Item($r + 1, 2).Value2 = [double]$params[$r][1] } else { $ws.Cells.Item(1, 2).Value2 = 'Value' }
  }
  $labels = 'T (K)', 'k (1/min)', 'X(t table)', 't90 (min)', 't (min)'
  for ($r = 0; $r -lt 5; $r++) { $ws.Cells.Item($r + 1, 3).Value2 = $labels[$r] }
  for ($c = 0; $c -lt 3; $c++) { $ws.Cells.Item(1, $c + 4).Value2 = [double]$temps[$c] }
  $ws.Range('D2:F2').Formula = '=pre*EXP(-Ea/(Rg*D1))'
  $ws.Range('D3:F3').Formula = '=1-EXP(-D2*$B$6)'
  $ws.Range('D4:F4').Formula = '=LN(10)/D2'
  $ws.Range('D5:F5').Formula = '=D1&" K"'
  $ws.Range('C6').Value2 = 0.0
  $ws.Range("C7:C$last").Formula = '=C6+0.5'
  $ws.Range("D6:F$last").Formula = '=1-EXP(-D$2*$C6)'
  $ws.Range("G6:I$last").Formula = '=IF($C6<=$B$5,D6,NA())'
  $ws.Range('G5:I5').Formula = '=D5&" plot"'
  $ws.Range('A1:I1').Font.Bold = $true
  $ws.Range('C1:C5').Font.Bold = $true
  $ws.Range('D2:F2').NumberFormat = '0.0000'
  $ws.Range('D3:F3').NumberFormat = '0.000'
  $ws.Range('D4:F4').NumberFormat = '0.0'
  $ws.Range("D6:F$last").NumberFormat = '0.000'
  $co = $ws.ChartObjects().Add(500, 10, 450, 337.5)
  $ch = $co.Chart
  $ch.ChartType = 75
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $colors = 0xC2660A, 0x2D7FE8, 0x2828C8
  for ($c = 0; $c -lt 3; $c++) {
    $col = [char](71 + $c)
    $s = $ch.SeriesCollection().NewSeries()
    $s.Name = "$($temps[$c]) K"
    $s.XValues = $ws.Range("C6:C$last")
    $s.Values = $ws.Range("$($col)6:$($col)$last")
    $s.Format.Line.ForeColor.RGB = $colors[$c]
    $s.Format.Line.Weight = 3
  }
  $ch.Axes(1).MinimumScale = 0
  $ch.Axes(1).MaximumScale = 60
  $ch.Axes(1).MajorUnit = 10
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
  $ch.Axes(2).AxisTitle.Text = 'Conversion X'
  $ch.HasTitle = $true
  $ch.ChartTitle.Font.Size = 15
  $ch.HasLegend = $true
  $ch.Legend.Position = -4107
  $ch.Legend.Font.Size = 13
  $n = 40
  for ($i = 0; $i -lt $n; $i++) {
    $ws.Range('B5').Value2 = [double](1.5 * ($i + 1))
    $xl.Calculate()
    $ch.ChartTitle.Text = 'First-order batch reactor, t = ' + (Format-Num $ws.Range('B5').Value2 '0.0') + ' min'
    $ch.Export((Join-Path $frames ('f_{0:000}.png' -f $i))) | Out-Null
  }
  $rows = foreach ($r in 1..12) { (1..6 | ForEach-Object { [string]$ws.Cells.Item($r, $_).Formula }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  $csv = @('T (K),k (1/min),X (30 min),t90 (min)') + (0..2 | ForEach-Object {
    $col = [char](68 + $_)
    "$($temps[$_]),$(Format-Num $ws.Range("$($col)2").Value2 '0.0000'),$(Format-Num $ws.Range("$($col)3").Value2 '0.000'),$(Format-Num $ws.Range("$($col)4").Value2 '0.0')"
  })
  [IO.File]::WriteAllLines((Join-Path $dir 'tabela.csv'), $csv, (New-Object Text.UTF8Encoding $false))
  $csv
  'X at t=10 (row 26): ' + $ws.Range('C26').Value2 + ' ' + $ws.Range('D26').Value2 + ' ' + $ws.Range('E26').Value2 + ' ' + $ws.Range('F26').Value2
  $tmp = Join-Path $env:TEMP 'batch_reactor.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'batch_reactor.xlsx') -Force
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
& $py ../_ferramentas/render_table.py tabela.csv tabela.png 'First-order batch reactor, Ea = 75 kJ/mol'
& $py ../_ferramentas/render_sheet.py formulas.tsv codigo.png
Remove-Item -Recurse -Force quadros
Pop-Location
