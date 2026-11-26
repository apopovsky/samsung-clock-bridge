$ErrorActionPreference = "Stop"

$projectDir = $PSScriptRoot
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { "$env:LOCALAPPDATA\Android\Sdk" }
$platformJar = "$sdk\platforms\android-35\android.jar"
$buildTools = "$sdk\build-tools\35.0.0"

$buildDir = "$projectDir\build"
if (Test-Path $buildDir) { Remove-Item -Recurse -Force $buildDir }
New-Item -ItemType Directory -Force -Path "$buildDir\classes", "$buildDir\dex" | Out-Null

Write-Host "1. Compiling Java..."
& javac --release 11 -classpath $platformJar -d "$buildDir\classes" "$projectDir\src\com\local\samsungclockbridge\ClockBridgeActivity.java"
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Write-Host "2. Converting to DEX..."
& "$buildTools\d8.bat" --lib $platformJar --min-api 26 --output "$buildDir\dex" "$buildDir\classes\com\local\samsungclockbridge\ClockBridgeActivity.class"
if ($LASTEXITCODE -ne 0) { throw "d8 failed" }

Write-Host "3. Linking manifest into APK..."
$unsignedApk = "$buildDir\unsigned.apk"
& "$buildTools\aapt2.exe" link -o $unsignedApk -I $platformJar --manifest "$projectDir\AndroidManifest.xml"
if ($LASTEXITCODE -ne 0) { throw "aapt2 link failed" }

Write-Host "4. Adding classes.dex to APK..."
Push-Location "$buildDir\dex"
try {
    & jar uf $unsignedApk classes.dex
    if ($LASTEXITCODE -ne 0) { throw "jar uf failed" }
} finally {
    Pop-Location
}

Write-Host "5. Aligning APK..."
$alignedApk = "$buildDir\aligned.apk"
& "$buildTools\zipalign.exe" -f -p 4 $unsignedApk $alignedApk
if ($LASTEXITCODE -ne 0) { throw "zipalign failed" }

Write-Host "6. Preparing keystore & signing APK..."
$keystore = "$projectDir\bridge-debug.jks"
if (-not (Test-Path $keystore)) {
    & keytool -genkeypair -v -keystore $keystore -storepass android -alias bridge -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=SamsungClockBridge, O=Local, C=US"
    if ($LASTEXITCODE -ne 0) { throw "keytool failed" }
}

$finalApk = "$buildDir\samsung-clock-bridge.apk"
& "$buildTools\apksigner.bat" sign --ks $keystore --ks-pass pass:android --key-pass pass:android --out $finalApk $alignedApk
if ($LASTEXITCODE -ne 0) { throw "apksigner failed" }

Write-Host "7. Verifying signature..."
& "$buildTools\apksigner.bat" verify $finalApk
if ($LASTEXITCODE -ne 0) { throw "apksigner verify failed" }

Write-Host "SUCCESS: $finalApk"
