# Makes the Android signing key of this app, once, and hands its two values to
# the clipboard for GitHub's secrets page. The key never leaves this computer
# otherwise. Keep a copy of the folder somewhere safe: without the key no new
# version installs over an older one.
param(
  [string]$Folder = "$env:USERPROFILE\Documents\rozaneh-signing-key",
  [string]$Repo = 'taharajati/rozanehvpnv.02',
  [switch]$MakeOnly
)
$ErrorActionPreference = 'Stop'
$key = Join-Path $Folder 'release.p12'
$pass = Join-Path $Folder 'password.txt'

if (Test-Path $key) {
  Write-Host "The key is already there, and is used as it is: $Folder"
} else {
  $openssl = @(
    (Get-Command openssl -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    "$env:ProgramFiles\Git\usr\bin\openssl.exe"
    "$env:ProgramFiles\Git\mingw64\bin\openssl.exe"
    "$env:ProgramFiles\Git\ucrt64\bin\openssl.exe"
  ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
  if (-not $openssl) { throw 'openssl was not found (it comes with Git for Windows).' }
  New-Item -ItemType Directory -Force $Folder | Out-Null
  $bytes = New-Object byte[] 24
  $random = [Security.Cryptography.RandomNumberGenerator]::Create()
  $random.GetBytes($bytes)
  $env:ROZANEH_KEY_PASS = -join ($bytes | ForEach-Object { $_.ToString('x2') })
  $pem = Join-Path $Folder 'key.tmp'; $crt = Join-Path $Folder 'crt.tmp'; $cnf = Join-Path $Folder 'cnf.tmp'
  $new = Join-Path $Folder 'new.tmp'
  try {
    # Messages of openssl go to its error stream, which is no error here.
    $ErrorActionPreference = 'Continue'
    [IO.File]::WriteAllText($cnf, "[req]`ndistinguished_name=dn`nprompt=no`n[dn]`nCN=Rozaneh VPN`n")
    & $openssl req -x509 -newkey rsa:4096 -sha256 -days 12000 -config $cnf -keyout $pem -out $crt -passout env:ROZANEH_KEY_PASS 2>$null
    if ($LASTEXITCODE -ne 0) { throw 'openssl could not make the key.' }
    & $openssl pkcs12 -export -name release -inkey $pem -in $crt -out $new -passin env:ROZANEH_KEY_PASS -passout env:ROZANEH_KEY_PASS 2>$null
    if ($LASTEXITCODE -ne 0) { throw 'openssl could not save the key.' }
    $ErrorActionPreference = 'Stop'
    [IO.File]::WriteAllText($pass, $env:ROZANEH_KEY_PASS)
    Move-Item $new $key
  } finally {
    Remove-Item $pem, $crt, $cnf, $new -Force -ErrorAction SilentlyContinue
    Remove-Item Env:\ROZANEH_KEY_PASS -ErrorAction SilentlyContinue
  }
  Write-Host "The key was made: $Folder"
}
if ($MakeOnly) { return }

$page = "https://github.com/$Repo/settings/secrets/actions/new"
foreach ($secret in @(
    @{ Name = 'ANDROID_KEYSTORE_BASE64'; Value = [Convert]::ToBase64String([IO.File]::ReadAllBytes($key)) }
    @{ Name = 'ANDROID_KEYSTORE_PASSWORD'; Value = [IO.File]::ReadAllText($pass) }
  )) {
  Set-Clipboard $secret.Value
  Start-Process $page
  Write-Host ''
  Write-Host "On the page that opened:"
  Write-Host "  Name:   $($secret.Name)"
  Write-Host '  Secret: press Ctrl+V (it is already copied), then Add secret'
  Read-Host 'Then press Enter here' | Out-Null
}
Set-Clipboard ' '
Write-Host ''
Write-Host 'Done. Now copy this folder to a USB stick or another safe place:'
Write-Host "  $Folder"
