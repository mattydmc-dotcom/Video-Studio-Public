$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class CaptureNative {
 [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left,Top,Right,Bottom; }
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
'@
[CaptureNative]::SetProcessDPIAware() | Out-Null
$p = Get-Process | Where-Object { $_.MainWindowTitle -like 'Video Studio*prototipo*' } | Select-Object -First 1
if (!$p) { throw 'Prototype window not found' }
[CaptureNative]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
Start-Sleep -Seconds 2
$r = New-Object CaptureNative+RECT
if (![CaptureNative]::GetWindowRect($p.MainWindowHandle,[ref]$r)) { throw 'Window bounds unavailable' }
$b = New-Object System.Drawing.Bitmap(($r.Right-$r.Left),($r.Bottom-$r.Top))
$g = [System.Drawing.Graphics]::FromImage($b)
try {
 $g.CopyFromScreen($r.Left,$r.Top,0,0,$b.Size)
 $b.Save((Join-Path (Get-Location) 'visual/player.png'),[System.Drawing.Imaging.ImageFormat]::Png)
} finally { $g.Dispose(); $b.Dispose() }
