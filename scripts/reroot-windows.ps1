#Requires -Version 5.1
<#
K60U (corot) temporary KernelSU root - Windows launcher.
Target kernel: 5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251
Usage: double-click reroot-windows.cmd, or run this script from PowerShell.
Environment:
  ADB  path to adb.exe (default: adb on PATH)
  SER  optional device serial (needed when several devices are attached)
#>
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Adb = if ($env:ADB) { $env:ADB } else { 'adb' }
$Ser = $env:SER
$Root = Split-Path -Parent $PSScriptRoot
$Bin = Join-Path $Root 'bin'
$ExpectedKernel = '5.15.197-android13-8-00017-g6a42d5ffa908-ab15936251'
$AdbArgs = @()
if ($Ser) { $AdbArgs = @('-s', $Ser) }

if (-not (Get-Command $Adb -ErrorAction SilentlyContinue)) {
    throw "adb not found: $Adb. Put adb on PATH or set ADB to the full path of adb.exe."
}

function Get-AdbText {
    param([string]$Command)
    $out = & $Adb @AdbArgs shell $Command 2>$null | Out-String
    return $out.Trim()
}

Write-Host '[*] Waiting for the device (connect over USB, unlock it, keep USB debugging enabled)...'
& $Adb @AdbArgs wait-for-device
if ($LASTEXITCODE -ne 0) { throw 'adb wait-for-device failed' }

$alreadyRoot = Get-AdbText "su -c id 2>/dev/null"
if ($alreadyRoot -match 'uid=0') {
    Write-Host '[+] Temporary root is already active (su returned uid=0). Nothing to do.' -ForegroundColor Green
    exit 0
}

$moduleState = Get-AdbText "grep -q '^kernelsu ' /proc/modules 2>/dev/null && echo yes || echo no"
if ($moduleState -eq 'yes') {
    Write-Host '[!] The kernelsu module is already loaded, but su did not return uid=0.' -ForegroundColor Red
    Write-Host '    Do NOT run EXP again on this boot. Fully reboot the phone (not a soft reboot), then rerun this script.'
    exit 1
}

$kernel = Get-AdbText 'uname -r'
if ($kernel -ne $ExpectedKernel) {
    Write-Host "[!] Unsupported kernel: $kernel" -ForegroundColor Red
    Write-Host "    This package only supports: $ExpectedKernel"
    Write-Host '    Running the exploit on another kernel can crash or panic the device. Aborting.'
    exit 1
}

$device = Get-AdbText 'getprop ro.product.device'
if ($device -ne 'corot') {
    Write-Host "[!] Unexpected device codename: $device (expected corot). Aborting." -ForegroundColor Red
    exit 1
}

$enforce = Get-AdbText 'getenforce'
if ($enforce -ne 'Enforcing') {
    Write-Host "[!] SELinux state is '$enforce' (expected Enforcing). Aborting." -ForegroundColor Red
    exit 1
}

$shellId = Get-AdbText 'id'
if (($shellId -notmatch '(^|[^0-9])3011([^0-9]|$)') -or ($shellId -notmatch '(^|[^0-9])3012([^0-9]|$)')) {
    Write-Host '[!] The adb shell user lacks group 3011 (uhid) or 3012 (readtracefs).' -ForegroundColor Red
    Write-Host "    Got: $shellId"
    Write-Host '    This package needs the stock shell groups of the target ROM. Aborting.'
    exit 1
}

$pmPath = Get-AdbText 'pm path me.weishu.kernelsu'
if ($pmPath -notmatch 'package:') {
    Write-Host '[!] KernelSU manager (me.weishu.kernelsu) is not installed.' -ForegroundColor Red
    $apk = Join-Path (Join-Path $Root 'manager') 'KernelSU_v3.3.2_32767-release.apk'
    Write-Host ('    Install it first: adb install "' + $apk + '"')
    Write-Host '    Then rerun this script.'
    exit 1
}

$files = @(
    @{ Local = (Join-Path $Bin 'exp'); Remote = '/data/local/tmp/exp' },
    @{ Local = (Join-Path $Bin 'ko-syms-5.15.197-corot.txt'); Remote = '/data/local/tmp/ko-syms-5.15.178.txt' },
    @{ Local = (Join-Path $Bin 'ksu-a13.ko'); Remote = '/data/local/tmp/ksu-a13.ko' },
    @{ Local = (Join-Path $Bin 'ksud'); Remote = '/data/local/tmp/ksud' }
)
foreach ($f in $files) {
    if (-not (Test-Path -LiteralPath $f.Local)) { throw "Missing release file: $($f.Local)" }
}

Write-Host '[*] Pushing binaries and the corot symbol table...'
foreach ($f in $files) {
    & $Adb @AdbArgs push $f.Local $f.Remote | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "adb push failed: $($f.Local)" }
}

& $Adb @AdbArgs shell 'chmod 755 /data/local/tmp/exp /data/local/tmp/ksud && chmod 644 /data/local/tmp/ksu-a13.ko /data/local/tmp/ko-syms-5.15.178.txt'
if ($LASTEXITCODE -ne 0) { throw 'adb chmod failed' }

Write-Host '[*] Starting EXP. This usually takes 1-3 minutes; keep USB connected and the screen on.'
& $Adb @AdbArgs shell 'rm -f /data/local/tmp/exp-run.log /data/local/tmp/go.flag /data/local/tmp/ksu.cfg /data/local/tmp/cve99491.out /data/local/tmp/cve99491.exec.out /data/local/tmp/cve99491.sh.out /data/local/tmp/cve99491.ksu.out; cd /data/local/tmp && (nohup ./exp > /data/local/tmp/exp-run.log 2>&1 < /dev/null &); sleep 1; pidof exp || true'
if ($LASTEXITCODE -ne 0) { throw 'failed to launch EXP' }

$stillRunning = $true
for ($i = 0; $i -lt 120; $i++) {
    Start-Sleep -Seconds 2
    $pids = Get-AdbText 'pidof exp 2>/dev/null'
    if ([string]::IsNullOrWhiteSpace($pids)) {
        $state = (& $Adb @AdbArgs get-state 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $state -ne 'device') {
            Write-Host '[!] The device is no longer reachable. EXP may have caused a reboot or panic.' -ForegroundColor Red
            Write-Host '    Reconnect the phone, wait for it to boot, and check its state before trying again.'
            exit 1
        }
        $stillRunning = $false
        break
    }
    if ((($i + 1) % 15) -eq 0) {
        Write-Host ("    ...EXP still running ({0} s)" -f (($i + 1) * 2))
    }
}

if ($stillRunning) {
    Write-Host '[!] EXP is still running after 240 seconds. Showing the log so far; do not start another copy.' -ForegroundColor Yellow
}

Write-Host ''
Write-Host '[*] EXP log (/data/local/tmp/exp-run.log):'
& $Adb @AdbArgs shell "cat /data/local/tmp/exp-run.log 2>/dev/null || echo '(no log file)'"

Write-Host ''
Write-Host '[*] Verifying temporary root:'
$verify = (& $Adb @AdbArgs shell "su -c 'id; getenforce; cat /proc/self/attr/current'" 2>$null | Out-String)
Write-Host $verify.Trim()
if ($verify -notmatch 'uid=0') {
    Write-Host '[!] Verification failed: su did not return uid=0. Do not run EXP again on this boot.' -ForegroundColor Red
    Write-Host '    Save the log above and see docs/VALIDATION.md for the known failure states.'
    exit 1
}

Write-Host ''
Write-Host '[+] Success: temporary root is active.' -ForegroundColor Green
Write-Host '    Expected: uid=0(root), Enforcing, context u:r:ksu:s0.'
exit 0