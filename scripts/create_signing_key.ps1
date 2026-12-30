# Run on your own Windows PC (requires JDK/keytool). Never upload the generated files to GitHub.
$ErrorActionPreference = "Stop"
if (-not (Get-Command keytool -ErrorAction SilentlyContinue)) {
    throw "Java JDK keytool bulunamadi. Once JDK 17 kurup PATH ayarlayin."
}
$folder = Join-Path $HOME "BilgiArena-Private-Signing"
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$key = Join-Path $folder "bilgiarena-signing.p12"
$base64 = Join-Path $folder "bilgiarena-keystore-base64.txt"
if (Test-Path $key) {
    throw "Mevcut anahtar bulundu. Silmeyin veya yeniden olusturmayin. $key"
}
& keytool -genkeypair -v -storetype PKCS12 -keystore $key -alias bilgiarena -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=BilgiArena, O=BilgiArena"
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $key)) { throw "Anahtar olusturulamadi." }
[IO.File]::WriteAllText($base64, [Convert]::ToBase64String([IO.File]::ReadAllBytes($key)))
Write-Host "Anahtar ve Base64 dosyasi: $folder"
Write-Host "Bunlari GitHub deposuna yuklemeyin. Base64 metnini yalniz GitHub Actions secret olarak ekleyin."
