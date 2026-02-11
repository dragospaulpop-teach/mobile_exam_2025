#Requires -RunAsAdministrator
# Flutter Windows Defender Exclusion Setup
# -----------------------------------------
# Run this script as Administrator on any new Windows machine to fix
# "Access is denied" (errno 5) and "file being used by another process" (errno 32)
# errors when building Flutter apps for Android.
#
# Usage: Right-click -> Run with PowerShell (as Admin)
#        Or from an admin terminal: powershell -ExecutionPolicy Bypass -File setup_defender_exclusions.ps1

Write-Host "`n=== Flutter Windows Defender Exclusion Setup ===" -ForegroundColor Cyan

# --- Detect Flutter SDK path ---
$flutterPath = $null
try {
    $flutterCmd = Get-Command flutter -ErrorAction Stop
    $flutterPath = (Resolve-Path (Split-Path (Split-Path $flutterCmd.Source -Parent) -Parent)).Path
} catch {
    # Fallback: ask user
    $flutterPath = Read-Host "Could not auto-detect Flutter SDK. Enter the Flutter SDK root path"
}

if (-not (Test-Path $flutterPath)) {
    Write-Host "ERROR: Flutter SDK path not found at '$flutterPath'" -ForegroundColor Red
    exit 1
}

Write-Host "Flutter SDK: $flutterPath" -ForegroundColor Green

# --- Collect paths to exclude ---
$exclusionPaths = @($flutterPath)

# Common user code directories
$userProfile = $env:USERPROFILE
$commonDevDirs = @(
    "$userProfile\AndroidStudioProjects",
    "$userProfile\code",
    "$userProfile\source",
    "$userProfile\projects",
    "$userProfile\dev"
)
foreach ($dir in $commonDevDirs) {
    if (Test-Path $dir) {
        $exclusionPaths += $dir
        Write-Host "Dev directory found: $dir" -ForegroundColor Green
    }
}

# Android SDK
$androidSdk = $env:ANDROID_HOME
if (-not $androidSdk) { $androidSdk = $env:ANDROID_SDK_ROOT }
if (-not $androidSdk) { $androidSdk = "$userProfile\AppData\Local\Android\Sdk" }
if (Test-Path $androidSdk) {
    $exclusionPaths += $androidSdk
    Write-Host "Android SDK: $androidSdk" -ForegroundColor Green
}

# Gradle cache
$gradleDir = "$userProfile\.gradle"
if (Test-Path $gradleDir) {
    $exclusionPaths += $gradleDir
    Write-Host "Gradle cache: $gradleDir" -ForegroundColor Green
}

# Pub cache
$pubCache = "$userProfile\AppData\Local\Pub\Cache"
if (Test-Path $pubCache) {
    $exclusionPaths += $pubCache
    Write-Host "Pub cache: $pubCache" -ForegroundColor Green
}

# --- Process exclusions ---
$exclusionProcesses = @("dart.exe", "java.exe", "javac.exe", "gradle.exe")

# --- Apply exclusions ---
Write-Host "`nApplying path exclusions..." -ForegroundColor Yellow
foreach ($path in $exclusionPaths) {
    try {
        Add-MpPreference -ExclusionPath $path -ErrorAction Stop
        Write-Host "  + $path" -ForegroundColor Green
    } catch {
        Write-Host "  ! Failed to add: $path ($($_.Exception.Message))" -ForegroundColor Red
    }
}

Write-Host "`nApplying process exclusions..." -ForegroundColor Yellow
foreach ($proc in $exclusionProcesses) {
    try {
        Add-MpPreference -ExclusionProcess $proc -ErrorAction Stop
        Write-Host "  + $proc" -ForegroundColor Green
    } catch {
        Write-Host "  ! Failed to add: $proc ($($_.Exception.Message))" -ForegroundColor Red
    }
}

# --- Verify ---
Write-Host "`nVerifying exclusions..." -ForegroundColor Yellow
$prefs = Get-MpPreference
Write-Host "`nPath exclusions:" -ForegroundColor Cyan
$prefs.ExclusionPath | ForEach-Object { Write-Host "  $_" }
Write-Host "`nProcess exclusions:" -ForegroundColor Cyan
$prefs.ExclusionProcess | ForEach-Object { Write-Host "  $_" }

Write-Host "`n=== Done! Restart any running Flutter builds. ===" -ForegroundColor Cyan
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
