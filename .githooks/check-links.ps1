# 링크 검사: docs/, README.md, curriculum.md 안의 저장소 내부 링크와 앵커(#제목)를 lychee로 확인한다. 외부 웹 링크는 보지 않는다.
# 검사에서 뺄 링크는 .lycheeignore에 정규식 한 줄씩.
# lychee가 temp/tools/lychee/에 없으면 GitHub 릴리스에서 받아 해시를 맞춰 본 뒤 그 자리에 둔다.
# 사용: powershell -NoProfile -File .githooks/check-links.ps1
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Set-Location (Split-Path $PSScriptRoot)

$ver = '0.24.2'
$sha = '32975d1493ee1a975d6bb41e4fb56fe419cb442ded628bb772ba2e614acfacad'
$dir = 'temp/tools/lychee'
$exe = Join-Path $dir 'lychee.exe'

if (-not (Test-Path $exe) -or ((& $exe --version) -ne "lychee $ver")) {
  Write-Host "lychee $ver 받는 중..."
  New-Item -ItemType Directory -Force $dir | Out-Null
  $zip = Join-Path $dir 'lychee.zip'
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  Invoke-WebRequest -UseBasicParsing -OutFile $zip "https://github.com/lycheeverse/lychee/releases/download/lychee-v$ver/lychee-x86_64-pc-windows-msvc.zip"
  if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $sha) { Remove-Item $zip; Write-Host 'lychee 파일 해시가 다름. 받지 않음.'; exit 1 }
  Expand-Archive -Force $zip $dir
  $sub = Join-Path $dir 'lychee-x86_64-pc-windows-msvc'
  Move-Item (Join-Path $sub '*') $dir -Force
  Remove-Item $sub, $zip -Recurse
}

& $exe --offline --include-fragments --no-progress --format compact docs README.md curriculum.md
if ($LASTEXITCODE -ne 0) { Write-Host '링크 검사 실패: 위 [ERROR] 줄의 링크를 고친다. 일부러 둔 예시면 .lycheeignore에 넣는다.'; exit 1 }
Write-Host '링크 검사 통과'
