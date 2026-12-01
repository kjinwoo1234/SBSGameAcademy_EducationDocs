# 학습 문서 취소선 검사. 코드 밖에서 한 블록(문단·목록 항목·표 칸)에 `~`가 2개 이상이거나
# <del>/<s>/<strike> 태그가 있으면 GitHub에서 취소선으로 보이므로 실패한다.
# 범위 표기 `1~3`은 `1\~3`으로 이스케이프한다.
# 사용: powershell -NoProfile -File .cursor/skills/docs-review/scripts/check-strikethrough.ps1 [-Fix]
param([switch]$Fix)
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$root = Resolve-Path "$PSScriptRoot/../../../.."
$files = @(Get-ChildItem "$root/docs" -Recurse -Filter *.md) + @(Get-Item "$root/README.md", "$root/curriculum.md")
$utf8 = New-Object System.Text.UTF8Encoding $false
$bad = 0

function Get-Prose([string]$s) { ($s -replace '(`+).+?\1', '') -replace '\\~', '' }
function Get-Tildes([string]$s) { ([regex]::Matches((Get-Prose $s), '~')).Count }
function Format-Escaped([string]$s) {
    # 코드 스팬 밖의 이스케이프 안 된 ~ 만 \~ 로
    $parts = [regex]::Split($s, '((`+).+?\2)')
    $out = ''
    for ($i = 0; $i -lt $parts.Count; $i++) {
        if ($parts[$i] -match '^`') { $out += $parts[$i]; $i++ } else { $out += ($parts[$i] -replace '(?<!\\)~', '\~') }
    }
    $out
}

foreach ($f in $files) {
    $lines = [IO.File]::ReadAllLines($f.FullName, $utf8)
    $fence = $null; $block = @(); $changed = $false
    $flush = {
        if ((($block | ForEach-Object { Get-Tildes $lines[$_] }) | Measure-Object -Sum).Sum -ge 2) {
            $script:bad++
            Write-Output ("{0}:{1}: {2}" -f $f.FullName.Substring($root.Path.Length + 1), ($block[0] + 1), $lines[$block[0]].Trim())
            if ($Fix) { foreach ($n in $block) { $lines[$n] = Format-Escaped $lines[$n] }; $script:changed = $true }
        }
        $script:block = @()
    }
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($fence) { if ($l -match "^\s*$([regex]::Escape($fence))+\s*$") { $fence = $null }; continue }
        if ($l -match '^\s*(```+|~~~+)') { & $flush; $fence = $Matches[1]; continue }
        if ((Get-Prose $l) -match '<(del|s|strike)\b') {
            $bad++; Write-Output ("{0}:{1}: HTML 취소선 태그" -f $f.FullName.Substring($root.Path.Length + 1), ($i + 1))
        }
        if ($l -match '^\s*$') { & $flush; continue }
        if ($l -match '^\s*\|') {
            & $flush
            # 표 칸마다 따로 검사
            foreach ($cell in ($l -split '(?<!\\)\|')) {
                if ((Get-Tildes $cell) -ge 2) {
                    $bad++; Write-Output ("{0}:{1}: {2}" -f $f.FullName.Substring($root.Path.Length + 1), ($i + 1), $cell.Trim())
                    if ($Fix) { $lines[$i] = $lines[$i].Replace($cell, (Format-Escaped $cell)); $changed = $true }
                }
            }
            continue
        }
        if ($l -match '^\s*(#|[-*+]\s|\d+[.)]\s|>)') { & $flush }
        $block += $i
    }
    & $flush
    if ($changed) { [IO.File]::WriteAllLines($f.FullName, $lines, $utf8) }
}

if ($bad -gt 0 -and -not $Fix) { Write-Output "취소선 위험 $bad 곳. -Fix 로 ~ 를 \~ 로 이스케이프하세요."; exit 1 }
Write-Output "취소선 검사 통과 (수정 $bad 곳)"
