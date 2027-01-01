@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "SCRIPT_NAME=build_android_release.bat"
set "PROJECT_SUBDIR=meowoirs_flutter"
set "FLUTTER_MIN_MAJOR=3"
set "ENV_PREFIX=MEOWOIRS_REVENUECAT"

echo ==========================================================
echo  MEOWOIRS - Android Release AAB Build
echo ==========================================================
echo.

rem ============================================================
rem 1. Verify project directory
rem ============================================================
cd /d "%~dp0"
if not exist "%PROJECT_SUBDIR%\pubspec.yaml" (
    echo [FAIL] %PROJECT_SUBDIR%\pubspec.yaml not found. Run this script from the MEOWOIRS repository root.
    exit /b 1
)
for /f "tokens=*" %%v in ('findstr /b /c:"version:" "%PROJECT_SUBDIR%\pubspec.yaml"') do set "PUBSPEC_VERSION_LINE=%%v"
echo [OK]   Project directory verified.
echo [INFO]  %PUBSPEC_VERSION_LINE%

rem ============================================================
rem 2. Verify Flutter SDK version
rem ============================================================
where flutter >nul 2>&1
if errorlevel 1 (
    echo [FAIL] flutter is not on PATH. Do not change the Flutter SDK path - fix PATH and retry.
    exit /b 1
)
for /f "tokens=*" %%v in ('flutter --version 2^>nul ^| findstr /b /c:"Flutter"') do set "FLUTTER_VERSION_LINE=%%v"
echo [INFO]  %FLUTTER_VERSION_LINE%
echo %FLUTTER_VERSION_LINE% | findstr /r /c:"Flutter %FLUTTER_MIN_MAJOR%\." >nul
if errorlevel 1 (
    echo [FAIL] Unexpected Flutter major version. Expected Flutter %FLUTTER_MIN_MAJOR%.x on PATH.
    exit /b 1
)
echo [OK]   Flutter SDK version verified.

rem ============================================================
rem 3. Find the MEOWOIRS_REVENUECAT* Windows User environment variable
rem    (auto-detects the exact name; value is NEVER printed)
rem ============================================================
set "RC_VAR_NAME="
for /f "tokens=*" %%n in ('powershell -NoProfile -Command "[Environment]::GetEnvironmentVariables('User').Keys | Where-Object { $_ -like '%ENV_PREFIX%*' } | Select-Object -First 1"') do set "RC_VAR_NAME=%%n"
if not defined RC_VAR_NAME (
    echo [FAIL] No Windows User environment variable starting with %ENV_PREFIX% was found.
    echo        Create it in System Properties - Advanced - Environment Variables - User variables,
    echo        then retry. This script never creates or modifies environment variables.
    exit /b 1
)
echo [OK]   Found Windows User environment variable: %RC_VAR_NAME%

rem ============================================================
rem 4. + 5. Validate value exists and has goog_ format (secret-safe:
rem    only prefix/length are read into this shell, never the value)
rem ============================================================
for /f "tokens=* delims=" %%p in ('powershell -NoProfile -Command "$v = [Environment]::GetEnvironmentVariable('%RC_VAR_NAME%','User'); if ([string]::IsNullOrWhiteSpace($v)) { 'EMPTY' } elseif (-not $v.StartsWith('goog_')) { 'BADFORMAT' } elseif ($v.StartsWith('sk_')) { 'SECRET' } else { 'VALID' }"') do set "RC_CHECK=%%p"
if "%RC_CHECK%"=="EMPTY" (
    echo [FAIL] The environment variable %RC_VAR_NAME% is empty. Fix its value in Windows settings and retry.
    exit /b 1
)
if "%RC_CHECK%"=="BADFORMAT" (
    echo [FAIL] The value of %RC_VAR_NAME% does not start with goog_. Android RevenueCat Public SDK Keys must use the goog_ prefix. sk_ secret keys are rejected.
    exit /b 1
)
if "%RC_CHECK%"=="SECRET" (
    echo [FAIL] The value of %RC_VAR_NAME% is an sk_ secret key. Secret keys must never be embedded in the app. Provide the goog_ public Android SDK key.
    exit /b 1
)
if not "%RC_CHECK%"=="VALID" (
    echo [FAIL] Could not validate %RC_VAR_NAME%. Build stopped.
    exit /b 1
)
echo [OK]   RevenueCat Android key format validated (goog_ public SDK key).

rem ============================================================
rem 6. Pre-build configuration checks
rem ============================================================
if not exist "%PROJECT_SUBDIR%\android\app\google-services.json" (
    echo [FAIL] android\app\google-services.json is missing ^(Firebase configuration^).
    exit /b 1
)
echo [OK]   Firebase google-services.json present.
findstr /c:"admobAppId" "%PROJECT_SUBDIR%\android\app\build.gradle.kts" >nul 2>&1
if errorlevel 1 (
    echo [WARN] admobAppId manifest placeholder not found in build.gradle.kts - verify AdMob configuration.
) else (
    echo [OK]   AdMob manifest placeholder configured.
)
if not exist "%PROJECT_SUBDIR%\android\keystore.properties" (
    echo [WARN] android\keystore.properties not found - release signing may fall back or fail.
) else (
    echo [OK]   Release keystore properties present.
)

rem ============================================================
rem 7. flutter pub get
rem ============================================================
echo.
echo [STEP] flutter pub get
cd /d "%~dp0%PROJECT_SUBDIR%"
call flutter pub get
if errorlevel 1 (
    echo [FAIL] flutter pub get failed.
    exit /b 1
)
echo [OK]   Dependencies resolved.

rem ============================================================
rem 8. Static analysis + tests
rem ============================================================
echo.
echo [STEP] flutter analyze
call flutter analyze --no-fatal-infos
if errorlevel 1 (
    echo [FAIL] flutter analyze reported issues. Build stopped.
    exit /b 1
)
echo [OK]   Static analysis clean.

echo.
echo [STEP] flutter test (full suite)
call flutter test
if errorlevel 1 (
    echo [FAIL] flutter test failed. Build stopped.
    exit /b 1
)
echo [OK]   All tests passed.

rem ============================================================
rem 9. Build release AAB with the Dart Define injected from the
rem    Windows User environment variable (value stays in
rem    PowerShell memory; it is never echoed or logged)
rem ============================================================
echo.
echo [STEP] flutter build appbundle --release (with REVENUECAT_ANDROID_API_KEY dart-define)
powershell -NoProfile -Command "$rcKey = [Environment]::GetEnvironmentVariable('%RC_VAR_NAME%','User'); if ([string]::IsNullOrWhiteSpace($rcKey)) { exit 2 }; $psi = New-Object System.Diagnostics.ProcessStartInfo; $psi.FileName = 'cmd.exe'; $psi.Arguments = '/c flutter build appbundle --release --dart-define=REVENUECAT_ANDROID_API_KEY=' + $rcKey; $psi.UseShellExecute = $false; $p = [System.Diagnostics.Process]::Start($psi); $p.WaitForExit(); exit $p.ExitCode"
if errorlevel 1 (
    echo [FAIL] AAB build failed.
    exit /b 1
)
set "AAB_PATH=build\app\outputs\bundle\release\app-release.aab"
if not exist "%AAB_PATH%" (
    echo [FAIL] Build reported success but %AAB_PATH% was not found.
    exit /b 1
)
echo [OK]   Release AAB built.

rem ============================================================
rem 10. Verify signature (checks that the release signing config
rem     produced a signed bundle; never prints key material)
rem ============================================================
echo.
echo [STEP] Signature verification
set "KEYTOOL="
where keytool >nul 2>&1 && set "KEYTOOL=keytool"
if not defined KEYTOOL if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\keytool.exe" set "KEYTOOL=%ProgramFiles%\Android\Android Studio\jbr\bin\keytool.exe"
if defined KEYTOOL (
    "%KEYTOOL%" -printcert -jarfile "%AAB_PATH%" 2>nul | findstr /c:"Owner:" >nul
    if errorlevel 1 (
        echo [WARN] Could not read JAR certificate block ^(AAB signing blocks are validated by Google Play on upload^).
    ) else (
        echo [OK]   Signing certificate present in bundle.
    )
) else (
    echo [WARN] keytool not found - signature block not inspected locally. Google Play validates the signature on upload.
)

rem ============================================================
rem 11. SHA256 + size + final report
rem ============================================================
echo.
echo [STEP] SHA256 checksum
for /f "tokens=1" %%h in ('powershell -NoProfile -Command "(Get-FileHash -Path '%AAB_PATH%' -Algorithm SHA256).Hash"') do set "AAB_SHA256=%%h"
for %%f in ("%AAB_PATH%") do set "AAB_BYTES=%%~zf"
set /a AAB_MB=%AAB_BYTES% / 1048576

echo ==========================================================
echo  BUILD SUCCESSFUL
echo ==========================================================
echo  AAB          : %AAB_PATH%
echo  Version      : %PUBSPEC_VERSION_LINE%
echo  Size         : %AAB_BYTES% bytes (~%AAB_MB% MB)
echo  SHA256       : %AAB_SHA256%
echo  Dart Define  : REVENUECAT_ANDROID_API_KEY (from %RC_VAR_NAME%, redacted)
echo.
echo  Next steps (manual):
echo   - Verify versionCode is higher than the latest one used in Google Play Console.
echo   - Upload manually to Play Console Internal Testing. This script never uploads.
echo ==========================================================
endlocal
exit /b 0
