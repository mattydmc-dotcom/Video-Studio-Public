param([switch]$Remove,[switch]$NoSettings)
$ErrorActionPreference = 'Stop'
$exe = Join-Path $PSScriptRoot 'VideoStudio.exe'
$base = 'HKCU:\Software\VideoStudio'
$classes = 'HKCU:\Software\Classes'
$prog = 'VideoStudio.Video'
$registered = 'HKCU:\Software\RegisteredApplications'
$extensions = @('.mp4','.mkv','.avi','.mov','.wmv','.webm','.m4v','.mpg','.mpeg','.ts','.m2ts','.flv','.3gp')
function Set-DefaultValue($path,$value) {
  New-Item -Path $path -Force | Out-Null
  Set-Item -Path $path -Value $value
}
if ($Remove) {
  foreach ($ext in $extensions) {
    $key = "$classes\$ext\OpenWithProgids"
    if (Test-Path $key) { Remove-ItemProperty -Path $key -Name $prog -ErrorAction SilentlyContinue }
  }
  if (Test-Path $registered) { Remove-ItemProperty -Path $registered -Name 'Video Studio' -ErrorAction SilentlyContinue }
  foreach ($key in @("$base\Capabilities","$classes\$prog","$classes\Applications\VideoStudio.exe")) {
    if (Test-Path $key) { Remove-Item $key -Recurse -Force }
  }
} else {
  if (-not (Test-Path $exe -PathType Leaf)) { throw 'VideoStudio.exe non trovato.' }
  $command = '"' + $exe + '" "%1"'
  Set-DefaultValue "$classes\$prog" 'Video Studio - Video'
  Set-DefaultValue "$classes\$prog\DefaultIcon" ('"' + $exe + '",0')
  Set-DefaultValue "$classes\$prog\shell\open\command" $command
  Set-DefaultValue "$classes\Applications\VideoStudio.exe\shell\open\command" $command
  New-Item "$base\Capabilities\FileAssociations" -Force | Out-Null
  New-ItemProperty "$base\Capabilities" -Name ApplicationName -Value 'Video Studio' -PropertyType String -Force | Out-Null
  New-ItemProperty "$base\Capabilities" -Name ApplicationDescription -Value 'Lettore video portable' -PropertyType String -Force | Out-Null
  New-ItemProperty "$base\Capabilities" -Name ApplicationIcon -Value ('"' + $exe + '",0') -PropertyType String -Force | Out-Null
  foreach ($ext in $extensions) {
    New-ItemProperty "$base\Capabilities\FileAssociations" -Name $ext -Value $prog -PropertyType String -Force | Out-Null
    New-Item "$classes\$ext\OpenWithProgids" -Force | Out-Null
    New-ItemProperty "$classes\$ext\OpenWithProgids" -Name $prog -PropertyType None -Value ([byte[]]@()) -Force | Out-Null
  }
  New-Item $registered -Force | Out-Null
  New-ItemProperty $registered -Name 'Video Studio' -Value 'Software\VideoStudio\Capabilities' -PropertyType String -Force | Out-Null
}
if (-not $NoSettings) { Start-Process 'ms-settings:defaultapps' }
