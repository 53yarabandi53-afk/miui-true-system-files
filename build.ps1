param(
    [string]$AndroidSdk = $env:ANDROID_HOME,
    [string]$JavaHome = $env:JAVA_HOME
)

$ErrorActionPreference = 'Stop'

if (-not $AndroidSdk) {
    throw '请通过 -AndroidSdk 或 ANDROID_HOME 指定 Android SDK 目录。'
}

if (-not $JavaHome) {
    throw '请通过 -JavaHome 或 JAVA_HOME 指定 JDK 目录。'
}

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$BuildDir = Join-Path $ProjectRoot 'build'
$OutDir = Join-Path $ProjectRoot 'dist'
$BuildTools = Join-Path $AndroidSdk 'build-tools\35.0.0'
$AndroidJar = Join-Path $AndroidSdk 'platforms\android-35\android.jar'
$KeyStore = Join-Path $ProjectRoot 'debug.keystore'

Remove-Item -LiteralPath $BuildDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $BuildDir, "$BuildDir\classes", "$BuildDir\dex", "$BuildDir\gen", $OutDir | Out-Null

$env:PATH = "$JavaHome\bin;$BuildTools;$env:PATH"

& "$BuildTools\aapt2.exe" compile --dir "$ProjectRoot\app\src\main\res" -o "$BuildDir\compiled.zip"
& "$BuildTools\aapt2.exe" link -o "$BuildDir\unsigned-res.apk" --manifest "$ProjectRoot\app\src\main\AndroidManifest.xml" -I $AndroidJar "$BuildDir\compiled.zip" --java "$BuildDir\gen" --auto-add-overlay
& javac -encoding UTF-8 -source 8 -target 8 -bootclasspath $AndroidJar -d "$BuildDir\classes" `
    (Get-ChildItem "$ProjectRoot\app\src\main\java" -Recurse -Filter *.java | Select-Object -ExpandProperty FullName) `
    (Get-ChildItem "$BuildDir\gen" -Recurse -Filter *.java | Select-Object -ExpandProperty FullName)
& "$BuildTools\d8.bat" --min-api 23 --output "$BuildDir\dex" `
    (Get-ChildItem "$BuildDir\classes" -Recurse -Filter *.class | Select-Object -ExpandProperty FullName)

Copy-Item "$BuildDir\unsigned-res.apk" "$BuildDir\unsigned.apk"
& jar uf "$BuildDir\unsigned.apk" -C "$BuildDir\dex" classes.dex
& "$BuildTools\zipalign.exe" -f 4 "$BuildDir\unsigned.apk" "$BuildDir\aligned.apk"

if (-not (Test-Path $KeyStore)) {
    & keytool -genkeypair -keystore $KeyStore -storepass android -keypass android -alias launcher `
        -dname 'CN=MIUI True System Files,O=Community,C=CN' -keyalg RSA -keysize 2048 -validity 10000
}

& "$BuildTools\apksigner.bat" sign --ks $KeyStore --ks-pass pass:android --key-pass pass:android `
    --out "$OutDir\MIUI的真正系统文件管理.apk" "$BuildDir\aligned.apk"
& "$BuildTools\apksigner.bat" verify --verbose "$OutDir\MIUI的真正系统文件管理.apk"

Write-Host "已生成：$OutDir\MIUI的真正系统文件管理.apk"
