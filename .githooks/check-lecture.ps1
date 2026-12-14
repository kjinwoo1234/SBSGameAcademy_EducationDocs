# 개편한 챕터 검사: 연습문제 0~5개(### 문제, 난이도 구분 없음)와 정답, 메타 문구, 이미지 경로, 가입과 로그인 절차 그림, 주석으로 숨긴 그림 자리.
# 12/3 이전에 개편한 장의 25개(쉬움 15, 보통 7, 어려움 3)·10개(5, 3, 2) 형식도 통과시킨다.
# 하단 링크: 모든 챕터가 README 목차 순서대로 '<< 이전 문서 / 다음 문서 >>'(없는 쪽은 ...)와 상위 문서 링크로 끝나야 한다.
# 대상: 인자로 준 파일, 없으면 이번 커밋에 스테이징된 docs/**/NN-*.md. 연습문제 검사는 '## 연습문제'가 있는 챕터만.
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
  $name = Split-Path $f -Leaf
  $err = @()
  $order = @([regex]::Matches([IO.File]::ReadAllText((Join-Path (Split-Path $f) 'README.md'), [Text.Encoding]::UTF8), '\]\(\./(\d\d-[^)#]+\.md)\)') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
  $i = [array]::IndexOf($order, $name)
  if ($i -lt 0) { $err += "README 목차에 없음" } else {
    $prev = if ($i -gt 0) { "[<< 이전 문서](./$($order[$i-1]))" } else { '...' }
    $next = if ($i -lt $order.Count - 1) { "[다음 문서 >>](./$($order[$i+1]))" } else { '...' }
    $want = "---`n`n$prev / $next`n`n[상위 문서로 돌아가기](./README.md)"
    if (-not ($text -replace "`r`n", "`n").TrimEnd().EndsWith($want)) { $err += "하단 링크가 '$prev / $next'와 상위 문서 링크가 아님" }
  }
  if ($text -match '<!--\s*그림 필요') { $err += "못 찍은 그림을 주석으로 표시함: ![설명]() 으로 바꿀 것" }
  if ($text -notmatch '(?m)^## 연습문제') {
    if ($err.Count) { $fail++; Write-Output "[실패] $name"; $err | ForEach-Object { Write-Output "  - $_" } }
    continue
  }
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
  foreach ($g in [regex]::Matches($text, '!\[[^\]]*(가입|로그인 (창|버튼)|로그인 화면\])')) { $err += "가입이나 로그인 절차를 그림으로 설명함: $($g.Value)" }
  foreach ($im in [regex]::Matches($text, '!\[[^\]]*\]\((\./img/[^)]+)\)')) {
    $ip = Join-Path (Split-Path $f) ($im.Groups[1].Value -replace '^\./','')
    if (-not (Test-Path -LiteralPath $ip)) { $err += "이미지 없음: $($im.Groups[1].Value)" }
  }
  if ($err.Count) { $fail++; Write-Output "[실패] $name"; $err | ForEach-Object { Write-Output "  - $_" } }
}
if ($fail) { exit 1 }
Write-Output "챕터 검사 통과"
