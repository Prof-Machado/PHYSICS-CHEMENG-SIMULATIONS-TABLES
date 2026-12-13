$dir = $PSScriptRoot
$py = 'C:\Users\ProfM\AppData\Local\Python\bin\python.exe'
$inv = [Globalization.CultureInfo]::InvariantCulture
function Format-Num($v, $f) { ([double]$v).ToString($f, $inv) }
$frames = Join-Path $dir 'quadros'
New-Item -ItemType Directory -Force $frames | Out-Null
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
  $ws.Name = 'Collision'
  $cells = @(
    @('Quantity', 'Cart 1', 'Cart 2', 'Unit'),
    @('Mass m', 2, 1, 'kg'),
    @('Velocity v', 1.5, -0.5, 'm/s'),
    @('Position x0', 0.5, 3.5, 'm'),
    @('Cart length L', 0.5, '', 'm'),
    @('Collision time', '=(C4-B4-B5)/(B3-C3)', '', 's'),
    @('Final velocity', '=((B2-C2)*B3+2*C2*C3)/(B2+C2)', '=((C2-B2)*C3+2*B2*B3)/(B2+C2)', 'm/s'),
    @('Momentum before', '=SUMPRODUCT(B2:C2,B3:C3)', '', 'kg m/s'),
    @('Momentum after', '=SUMPRODUCT(B2:C2,B7:C7)', '', 'kg m/s'),
    @('Energy before', '=SUMPRODUCT(B2:C2,B3:C3^2)/2', '', 'J'),
    @('Energy after', '=SUMPRODUCT(B2:C2,B7:C7^2)/2', '', 'J'),
    @('Time t', 0, '', 's'),
    @('Position x(t)', '=B4+B3*MIN(t_now,tc)+B7*MAX(t_now-tc,0)', '=C4+C3*MIN(t_now,tc)+C7*MAX(t_now-tc,0)', 'm'),
    @('Velocity v(t)', '=IF(t_now<tc,B3,B7)', '=IF(t_now<tc,C3,C7)', 'm/s'),
    @('Track height', 0, 0, '')
  )
  $wb.Names.Add('tc', '=Collision!$B$6') | Out-Null
  $wb.Names.Add('t_now', '=Collision!$B$12') | Out-Null
  for ($r = 0; $r -lt $cells.Count; $r++) {
    for ($c = 0; $c -lt 4; $c++) {
      $v = $cells[$r][$c]
      if ($v -is [string]) { if ($v -ne '') { $ws.Cells.Item($r + 1, $c + 1).Formula = $v } }
      else { $ws.Cells.Item($r + 1, $c + 1).Value2 = [double]$v }
    }
  }
  $ws.Range('A1:D1').Font.Bold = $true
  $ws.Range('B6:C14').NumberFormat = '0.000'
  $co = $ws.ChartObjects().Add(250, 10, 450, 337.5)
  $ch = $co.Chart
  $ch.ChartType = -4169
  while ($ch.SeriesCollection().Count -gt 0) { $ch.SeriesCollection(1).Delete() }
  $colors = @(0xC2660A, 0x2D7FE8)
  $series = foreach ($k in 0..1) {
    $col = [char](66 + $k)
    $s = $ch.SeriesCollection().NewSeries()
    $s.Name = "Cart $($k + 1) ($($cells[1][$k + 1]) kg)"
    $s.XValues = $ws.Range("$($col)13")
    $s.Values = $ws.Range("$($col)15")
    $s.MarkerStyle = 1
    $s.MarkerSize = 30
    $s.MarkerBackgroundColor = $colors[$k]
    $s.MarkerForegroundColor = $colors[$k]
    $s
  }
  $ch.Axes(1).MinimumScale = 0
  $ch.Axes(1).MaximumScale = 7
  $ch.Axes(1).MajorUnit = 1
  $ch.Axes(1).HasMajorGridlines = $true
  $ch.Axes(1).HasTitle = $true
  $ch.Axes(1).AxisTitle.Text = 'Position (m)'
  $ch.Axes(1).AxisTitle.Font.Size = 14
  $ch.Axes(1).TickLabels.Font.Size = 13
  $ch.Axes(1).TickLabels.NumberFormat = '0'
  $ch.Axes(2).MinimumScale = -0.12
  $ch.Axes(2).CrossesAt = -0.12
  $ch.Axes(2).MaximumScale = 0.6
  $ch.Axes(2).HasMajorGridlines = $false
  $ch.Axes(2).TickLabelPosition = -4142
  $ch.Axes(2).Format.Line.Visible = 0
  $ch.HasTitle = $true
  $ch.ChartTitle.Font.Size = 15
  $ch.HasLegend = $true
  $ch.Legend.Position = -4107
  $ch.Legend.Font.Size = 13
  $ch.PlotArea.InsideLeft = 15
  $ch.PlotArea.InsideWidth = 415
  $ch.PlotArea.InsideTop = 40
  $ch.PlotArea.InsideHeight = 215
  $n = 48
  for ($i = 0; $i -lt $n; $i++) {
    $ws.Range('B12').Value2 = $i * 0.0625
    $xl.Calculate()
    $ch.ChartTitle.Text = 'Elastic collision, t = ' + (Format-Num $ws.Range('B12').Value2 '0.00') + ' s'
    foreach ($k in 0..1) {
      $col = [char](66 + $k)
      $ch.SeriesCollection($k + 1).Name = "Cart $($k + 1), $($cells[1][$k + 1]) kg, v = " + (Format-Num $ws.Range("$($col)14").Value2 '0.00') + ' m/s'
    }
    $ch.Export((Join-Path $frames ('f_{0:000}.png' -f $i))) | Out-Null
  }
  $ws.Range('B12').Value2 = 0
  $xl.Calculate()
  $rows = foreach ($r in 1..15) { (1..4 | ForEach-Object { [string]$ws.Cells.Item($r, $_).Formula }) -join "`t" }
  [IO.File]::WriteAllLines((Join-Path $dir 'formulas.tsv'), $rows, (New-Object Text.UTF8Encoding $false))
  $g = { param($a) Format-Num $ws.Range($a).Value2 '0.000' }
  $csv = @(
    'Quantity,Before,After,Change',
    "v1 (m/s),$(& $g 'B3'),$(& $g 'B7'),",
    "v2 (m/s),$(& $g 'C3'),$(& $g 'C7'),",
    "p (kg m/s),$(& $g 'B8'),$(& $g 'B9'),$(Format-Num ($ws.Range('B9').Value2 - $ws.Range('B8').Value2) '0.000')",
    "KE (J),$(& $g 'B10'),$(& $g 'B11'),$(Format-Num ($ws.Range('B11').Value2 - $ws.Range('B10').Value2) '0.000')"
  )
  [IO.File]::WriteAllLines((Join-Path $dir 'tabela.csv'), $csv, (New-Object Text.UTF8Encoding $false))
  $csv
  'tc=' + $ws.Range('B6').Value2
  $tmp = Join-Path $env:TEMP 'elastic_collision.xlsx'
  $wb.SaveAs($tmp, 51)
  $wb.Close($false)
  Copy-Item $tmp (Join-Path $dir 'elastic_collision.xlsx') -Force
  Remove-Item $tmp
} finally {
  $xl.DecimalSeparator = $oldDec
  $xl.ThousandsSeparator = $oldTho
  $xl.UseSystemSeparators = $oldSys
  "restored sys=" + $xl.UseSystemSeparators + " (original " + $oldSys + ")"
  $xl.Quit()
  $s = $series = $ch = $co = $ws = $wb = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
  $xl = $null
  [GC]::Collect()
  [GC]::WaitForPendingFinalizers()
}
Push-Location $dir
& $py ../_ferramentas/frames_to_gif.py quadros animacao.gif 80
& $py ../_ferramentas/render_table.py tabela.csv tabela.png 'Elastic collision of a 2 kg and a 1 kg cart'
& $py ../_ferramentas/render_sheet.py formulas.tsv codigo.png
Remove-Item -Recurse -Force quadros
Pop-Location
