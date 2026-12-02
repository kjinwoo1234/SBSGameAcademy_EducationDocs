# 개편한 챕터 검사: 연습문제 0~5개(### 문제, 난이도 구분 없음)와 정답, 메타 문구, 이미지 경로.
# 12/3 이전에 개편한 장의 25개(쉬움 15, 보통 7, 어려움 3)·10개(5, 3, 2) 형식도 통과시킨다.
# 대상: 인자로 준 파일, 없으면 이번 커밋에 스테이징된 docs/**/NN-*.md 중 첫 줄 아래에 '## 연습문제'가 있는 챕터.
# 사용: powershell -NoProfile -File .githooks/check-lecture.ps1 [파일 ...]
param([string[]]$Files)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Resolve-Path "$PSScriptRoot/.."
if (-not $Files -or $Files.Count -eq 0) {
  $Files = @(git -C $root diff --cached --name-only --diff-filter=AM | Where-Object { $_ -match '^docs/.+/\d\d-[^/]+\.md$' } | ForEach-Object { Join-Path $root $_ })
}
$meta = @('이 장에서는', '이번 장에서는', '이 챕터에서는', '앞에서 본 것처럼', '앞에서 살펴본', '이 문서는', '이 문서에서는', '살펴보겠습니다', '알아보겠습니다', '배워 보겠습니다')
$fail = 0
foreach ($f in $Files) {
  $text = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
  if ($text -notmatch '(?m)^## 연습문제') { continue }
  $name = Split-Path $f -Leaf
  $err = @()
  $ex = $text.Substring($text.IndexOf('## 연습문제'))
  $q = ([regex]::Matches($ex, '(?m)^#### ')).Count
  if ($q -eq 0) {
    # 지금 기준: '### 1. 제목' 문제 0~5개, 난이도 구분 없음
    $q = ([regex]::Matches($ex, '(?m)^### ')).Count
    if ($q -gt 5) { $err += "연습문제 $q 개 (0~5개)" }
  } else {
    # 예전 기준: 25개(쉬움 15, 보통 7, 어려움 3) 또는 10개(쉬움 5, 보통 3, 어려움 2)
    if ($q -eq 10) { $sections = @{ '쉬움' = 5; '보통' = 3; '어려움' = 2 } } else { $sections = @{ '쉬움' = 15; '보통' = 7; '어려움' = 3 } }
    foreach ($k in $sections.Keys) {
      $m = [regex]::Match($ex, "(?ms)^### $k\s*\r?\n(.*?)(?=^### |^---|\z)")
      if (-not $m.Success) { $err += "'### $k' 없음"; continue }
      $n = ([regex]::Matches($m.Groups[1].Value, '(?m)^#### ')).Count
      if ($n -ne $sections[$k]) { $err += "$k 문제 $n 개 (필요 $($sections[$k]))" }
    }
  }
  $a = ([regex]::Matches($ex, '<summary>정답</summary>')).Count
  if ($a -ne $q) { $err += "정답 $a 개, 문제 $q 개" }
  $body = $text -replace '(?s)```.*?```', ''
  foreach ($p in $meta) { if ($body.Contains($p)) { $err += "메타 문구: '$p'" } }
  foreach ($im in [regex]::Matches($text, '!\[[^\]]*\]\((\./img/[^)]+)\)')) {
    $ip = Join-Path (Split-Path $f) ($im.Groups[1].Value -replace '^\./','')
    if (-not (Test-Path -LiteralPath $ip)) { $err += "이미지 없음: $($im.Groups[1].Value)" }
  }
  if ($err.Count) { $fail++; Write-Output "[실패] $name"; $err | ForEach-Object { Write-Output "  - $_" } }
}
if ($fail) { exit 1 }
Write-Output "챕터 검사 통과"
