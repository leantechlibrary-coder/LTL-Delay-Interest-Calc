# PyInstaller で EXE（--onedir）を作り、できた EXE を --selftest で起動して確かめる。
# CI（ci.yml）と Build MSIX（build-msix.yml）の両方から呼ぶ。手元でも同じ手順で使えます:
#   pwsh msix\build_exe.ps1
param([string]$Name = "DelayInterestCalc")
$ErrorActionPreference = "Stop"

Remove-Item -Recurse -Force build, dist -ErrorAction SilentlyContinue

$pyiArgs = @("--noconfirm", "--clean", "--onedir", "--windowed", "--name", $Name)
if (Test-Path app_icon.ico) {
  $pyiArgs += "--icon=app_icon.ico"
} else {
  Write-Host "::warning::app_icon.ico が無いため、EXE は PyInstaller 既定のアイコンになります。Store に出す前にリポジトリへ追加してください。"
}
python -m PyInstaller @pyiArgs main.py
if ($LASTEXITCODE -ne 0) { throw "PyInstaller が失敗しました" }

$exe = "dist\$Name\$Name.exe"
if (-not (Test-Path $exe)) { throw "$exe がありません" }
if (-not (Test-Path "dist\$Name\_internal")) { throw "_internal フォルダがありません" }

# できた EXE を起動し、画面から代表例を1件計算させる（部品の入れ忘れはここで分かる）
$log = Join-Path $env:RUNNER_TEMP "selftest.log"
if (-not $env:RUNNER_TEMP) { $log = Join-Path ([IO.Path]::GetTempPath()) "selftest.log" }
Remove-Item $log -ErrorAction SilentlyContinue
$psi = New-Object Diagnostics.ProcessStartInfo
$psi.FileName = (Resolve-Path $exe).Path
$psi.Arguments = "--selftest `"$log`""
$psi.UseShellExecute = $false
$p = [Diagnostics.Process]::Start($psi)
if (-not $p.WaitForExit(120000)) { $p.Kill(); throw "EXE の自己診断が2分で終わりませんでした" }
if (Test-Path $log) { Get-Content $log -Encoding UTF8 | Write-Host }
if ($p.ExitCode -ne 0) { throw "EXE の自己診断に失敗しました（終了コード $($p.ExitCode)）" }
Write-Host "EXE の自己診断 OK: $exe"
