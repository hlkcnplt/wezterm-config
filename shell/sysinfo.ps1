# Writes "cpu% ram% unix-time" to a small file every 2 s for the status bar (utils/sysinfo.lua).
# Stops by itself when the WezTerm process that started it is gone.
param([int]$ParentId, [string]$Out)

Add-Type -AssemblyName Microsoft.VisualBasic
$info = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
try {
   # same number as Task Manager
   $cpu = New-Object Diagnostics.PerformanceCounter 'Processor Information', '% Processor Utility', '_Total'
   [void]$cpu.NextValue()
} catch {
   $cpu = New-Object Diagnostics.PerformanceCounter 'Processor', '% Processor Time', '_Total'
   [void]$cpu.NextValue()
}

while ($true) {
   Start-Sleep -Seconds 2
   if (-not (Get-Process -Id $ParentId -ErrorAction SilentlyContinue)) { break }
   $c = [Math]::Round([Math]::Min(100, $cpu.NextValue()))
   $r = [Math]::Round(100 * (1 - $info.AvailablePhysicalMemory / $info.TotalPhysicalMemory))
   # the bar may be reading the file right now: skip this round, the next one will do
   try { [IO.File]::WriteAllText($Out, "$c $r $([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())") } catch {}
}
Remove-Item $Out -ErrorAction SilentlyContinue