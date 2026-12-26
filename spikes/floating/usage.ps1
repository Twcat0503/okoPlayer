param([int]$Rounds = 3, [double]$Seconds = 3)
$here = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) '..\..\target\spike-floating' | Resolve-Path; Set-Location $here
$cases = [ordered]@{ 'nothing' = '--mode none'; 'one' = '--mode one'; 'two' = '--mode two'; 'one, 30/s' = '--mode one --pace 33'; 'one, 60/s' = '--mode one --pace 16' }
$rows = @()
foreach ($round in 1..$Rounds) { foreach ($name in $cases.Keys) {
  $p = Start-Process "$here\spike.exe" -ArgumentList ($cases[$name] + " --out usage --hold $([int]($Seconds + 1))") -PassThru -WindowStyle Hidden -WorkingDirectory $here
  Start-Sleep -Milliseconds 1700
  $p.Refresh(); $a = $p.TotalProcessorTime.TotalMilliseconds; $w = [Diagnostics.Stopwatch]::StartNew()
  $d = (Get-Counter -Counter '\Process(dwm*)\% Processor Time' -SampleInterval ([int]$Seconds) -MaxSamples 1 -ErrorAction SilentlyContinue).CounterSamples | Measure-Object CookedValue -Sum
  $p.Refresh(); $app = ($p.TotalProcessorTime.TotalMilliseconds - $a) / $w.ElapsedMilliseconds * 100
  [void]$p.WaitForExit(6000)
  $ticks = (Select-String -Path usage.txt -Pattern 'ticks').Line
  $rows += [pscustomobject]@{ Case = $name; Dwm = [double]$d.Sum; App = $app; Ticks = $ticks }
} }
foreach ($name in $cases.Keys) { $r = $rows | Where-Object Case -eq $name; $d = @($r.Dwm | Sort-Object); $a = @($r.App | Sort-Object); $m = [math]::Floor(($d.Count - 1) / 2)
  '{0,-10} dwm {1,5:N1} ({2:N1}-{3:N1})   app {4,5:N1} ({5:N1}-{6:N1})   {7}' -f $name, $d[$m], $d[0], $d[-1], $a[$m], $a[0], $a[-1], $r[-1].Ticks }
