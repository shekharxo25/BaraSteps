<#
  Runs `swift test` for packages/bara_widget_core_swift on Windows.

    powershell -ExecutionPolicy Bypass -File tool/swift_test.ps1     # from the repo root

  Why the dance: SwiftPM fails on this repo's very long checkout path (and resolves subst
  drives back to it), and the Windows toolchain needs the MSVC/Windows SDK environment
  (otherwise "'stdlib.h' file not found"). So: mirror the package and test_vectors to a short
  folder, load vcvars64, and use the native build system. On macOS/Linux just run
  `swift test` in packages/bara_widget_core_swift.
#>
param(
  [string]$VcVars = 'C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat',
  [string]$Short = (Join-Path $env:TEMP 'bw')
)
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
robocopy (Join-Path $root 'packages\bara_widget_core_swift') (Join-Path $Short 'packages\bara_widget_core_swift') /MIR /XD .build /NFL /NDL /NJH /NJS | Out-Null
robocopy (Join-Path $root 'test_vectors') (Join-Path $Short 'test_vectors') /MIR /NFL /NDL /NJH /NJS | Out-Null
$pkg = Join-Path $Short 'packages\bara_widget_core_swift'
cmd /c "`"$VcVars`" >nul && cd /d `"$pkg`" && swift test --build-system native"
exit $LASTEXITCODE
