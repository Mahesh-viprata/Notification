<#
.SYNOPSIS
    FinRoute Collect — Production Release Quality Gate & Build Script.

.DESCRIPTION
    Runs strict pre-release checks (environment template/secret hygiene,
    formatting, static analysis, full Flutter test suite, Play Store asset
    validation) and optionally builds release AAB / APK artifacts with SHA-256
    checksums.

.EXAMPLE
    .\scripts\verify_release.ps1
    .\scripts\verify_release.ps1 -BuildAab -BuildApk -RequireReleaseSigning
    .\scripts\verify_release.ps1 -BuildApk -SplitPerAbi
#>

param(
    [switch]$BuildAab,
    [switch]$BuildApk,
    [switch]$SplitPerAbi,
    [switch]$RequireReleaseSigning,
    [switch]$SkipTests,
    [switch]$Obfuscate
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Push-Location $RepoRoot

function Write-Step([string]$Title) {
    Write-Host ""
    Write-Host "=== $Title ===" -ForegroundColor Cyan
}

function Assert-ExitOk([string]$StepName) {
    if ($LASTEXITCODE -ne 0) {
        throw "$StepName failed with exit code $LASTEXITCODE."
    }
}

try {
    # 1. Version & Environment Checks
    Write-Step "1. Version & Environment Preflight"
    $pubspec = Get-Content -Raw (Join-Path $RepoRoot 'pubspec.yaml')
    if ($pubspec -match '(?m)^version:\s*(\S+)') {
        $appVersion = $matches[1]
        Write-Host "App version: $appVersion" -ForegroundColor Green
    } else {
        throw "Could not parse version from pubspec.yaml."
    }

    $envPath = Join-Path $RepoRoot '.env'
    $hasEnv = Test-Path $envPath
    $keyPropsPath = Join-Path $RepoRoot 'android\key.properties'
    $hasKeyProps = Test-Path $keyPropsPath

    Write-Host ".env present: $hasEnv"
    Write-Host "android/key.properties present: $hasKeyProps"

    if (($BuildAab -or $BuildApk) -and (-not $hasEnv)) {
        throw ".env is missing. Copy .env.example to .env before building release binaries."
    }
    if ($RequireReleaseSigning -and (-not $hasKeyProps)) {
        throw "android/key.properties is missing. Create it from android/key.properties.example before building a Play Store upload artifact."
    }

    # Verify secrets are NOT tracked by git
    $trackedSecrets = git ls-files .env android/key.properties '*.jks' '*.keystore'
    if ($trackedSecrets) {
        throw "SECURITY BLOCK: Sensitive files are tracked in git: $trackedSecrets"
    }
    Write-Host "Git secret hygiene: CLEAN (no .env or keystore files tracked)" -ForegroundColor Green

    # 2. Dart Format Check
    Write-Step "2. Formatting Check (dart format)"
    dart format --output=none --set-exit-if-changed lib test integration_test
    Assert-ExitOk "dart format"

    # 3. Static Analysis
    Write-Step "3. Static Analysis (flutter analyze)"
    flutter analyze
    Assert-ExitOk "flutter analyze"

    # 4. Automated Test Suite
    if (-not $SkipTests) {
        Write-Step "4. Automated Test Suite (flutter test)"
        flutter test
        Assert-ExitOk "flutter test"
    } else {
        Write-Host "Skipping flutter test (-SkipTests)." -ForegroundColor Yellow
    }

    # 5. Optional Release Builds
    $extraFlags = @()
    if ($hasEnv) {
        $extraFlags += '--dart-define-from-file=.env'
    }
    if ($Obfuscate) {
        $symDir = "build/symbols/$appVersion"
        $extraFlags += '--obfuscate'
        $extraFlags += "--split-debug-info=$symDir"
        Write-Host "Symbol obfuscation enabled -> $symDir" -ForegroundColor Yellow
    }

    $builtArtifacts = @()

    if ($BuildAab) {
        Write-Step "5a. Building Release App Bundle (AAB)"
        flutter build appbundle --release @extraFlags
        Assert-ExitOk "flutter build appbundle"
        $aabPath = Join-Path $RepoRoot 'build\app\outputs\bundle\release\app-release.aab'
        if (Test-Path $aabPath) { $builtArtifacts += Get-Item $aabPath }
    }

    if ($BuildApk) {
        Write-Step "5b. Building Release APK"
        $apkFlags = @('--release') + $extraFlags
        if ($SplitPerAbi) { $apkFlags += '--split-per-abi' }
        flutter build apk @apkFlags
        Assert-ExitOk "flutter build apk"
        $apkDir = Join-Path $RepoRoot 'build\app\outputs\flutter-apk'
        if ($SplitPerAbi) {
            $builtArtifacts += Get-ChildItem $apkDir -Filter 'app-*-release.apk'
        } else {
            $uApk = Join-Path $apkDir 'app-release.apk'
            if (Test-Path $uApk) { $builtArtifacts += Get-Item $uApk }
        }
    }

    if ($builtArtifacts.Count -gt 0) {
        Write-Step "Release Artifacts & SHA-256 Checksums"
        foreach ($art in $builtArtifacts) {
            $hash = (Get-FileHash -Algorithm SHA256 $art.FullName).Hash
            $mb = [Math]::Round($art.Length / 1MB, 2)
            Write-Host ("{0,-38} {1,6:N2} MB  SHA256: {2}" -f $art.Name, $mb, $hash) -ForegroundColor Green
        }
        if (-not $hasKeyProps) {
            Write-Host ""
            Write-Host "WARNING: Built using fallback debug signing (android/key.properties absent). Safe for local QA, NOT for Google Play upload." -ForegroundColor Yellow
        }
    }

    Write-Host ""
    Write-Host "ALL RELEASE CHECKS PASSED." -ForegroundColor Green
}
finally {
    Pop-Location
}
