$ErrorActionPreference = 'Stop'

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments)
    & git @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "git $($Arguments -join ' ') failed with exit code $LASTEXITCODE"
    }
}

function Write-Utf8File {
    param([string]$Path, [string]$Content)
    if (-not [IO.Path]::IsPathRooted($Path)) {
        $Path = Join-Path (Get-Location).Path $Path
    }
    [IO.File]::WriteAllText($Path, $Content, [Text.UTF8Encoding]::new($false))
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$workRoot = Join-Path $repoRoot 'work'
$demoRepo = Join-Path $workRoot 'git-workflow-demo'
$resolvedWorkRoot = [IO.Path]::GetFullPath($workRoot)
$resolvedDemoRepo = [IO.Path]::GetFullPath($demoRepo)

if (-not $resolvedDemoRepo.StartsWith($resolvedWorkRoot, [StringComparison]::OrdinalIgnoreCase) -or
    [IO.Path]::GetFileName($resolvedDemoRepo) -ne 'git-workflow-demo') {
    throw 'Refusing to clean an unexpected demo path.'
}

if (Test-Path -LiteralPath $demoRepo) {
    Remove-Item -LiteralPath $demoRepo -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $demoRepo | Out-Null
Set-Location $demoRepo

Write-Host 'Step 1 - initialize repository' -ForegroundColor Cyan
Invoke-Git init -b main
Invoke-Git config user.name 'Day 3 Presenter'
Invoke-Git config user.email 'presenter@example.com'
Write-Utf8File README.md @'
# Day 3 Git Workflow Demo

This repository demonstrates branching, merging, rebasing, hooks, and bisect.
'@
Invoke-Git add README.md
Invoke-Git commit -m 'chore: initialize Git workflow demo'

Write-Host 'Step 2 - create user authentication branch' -ForegroundColor Cyan
Invoke-Git checkout -b feature/user-auth
Write-Utf8File auth.py @'
def login(username, password):
    """Return True for this teaching stub."""
    return bool(username and password)


def logout(user_id):
    return bool(user_id)
'@
Invoke-Git add auth.py
Invoke-Git commit -m 'feat(auth): add authentication stubs'
Write-Utf8File main.py @'
from auth import login


def main():
    print(f"User logged in: {login('testuser', 'password')}")


if __name__ == "__main__":
    main()
'@
Invoke-Git add main.py
Invoke-Git commit -m 'feat(main): integrate authentication'

Write-Host 'Step 3 - create independent logging branch' -ForegroundColor Cyan
Invoke-Git checkout main
Invoke-Git checkout -b feature/logging
Write-Utf8File logger.py @'
from datetime import datetime, timezone


def log(message, level="INFO"):
    timestamp = datetime.now(timezone.utc).isoformat()
    print(f"[{timestamp}] {level}: {message}")


def error(message):
    log(message, "ERROR")
'@
Invoke-Git add logger.py
Invoke-Git commit -m 'feat(logging): add structured logger'
Write-Utf8File main.py @'
from logger import log


def main():
    log("Application starting")
    log("Application running")


if __name__ == "__main__":
    main()
'@
Invoke-Git add main.py
Invoke-Git commit -m 'feat(main): integrate logging'

Write-Host 'Step 4 - fast-forward logging into main' -ForegroundColor Cyan
Invoke-Git checkout main
Invoke-Git merge --ff-only feature/logging

Write-Host 'Step 5 - demonstrate and resolve a merge conflict' -ForegroundColor Cyan
& git merge feature/user-auth
if ($LASTEXITCODE -eq 0) {
    throw 'Expected main.py to conflict, but the merge completed automatically.'
}
Write-Utf8File main.py @'
from auth import login
from logger import error, log


def main():
    try:
        log("Application starting")
        authenticated = login("testuser", "password")
        log(f"User logged in: {authenticated}")
        log("Application running")
    except Exception as exception:
        error(f"Application failed: {exception}")


if __name__ == "__main__":
    main()
'@
Invoke-Git add main.py
Invoke-Git commit -m 'merge: combine authentication and logging'

Write-Host 'Step 6 - rebase feature commits onto an advanced main branch' -ForegroundColor Cyan
Invoke-Git checkout -b feature/rebase-demo
Write-Utf8File feature1.py "def feature_one():`n    return 1`n"
Invoke-Git add feature1.py
Invoke-Git commit -m 'feat(rebase): add feature one'
Write-Utf8File feature2.py "def feature_two():`n    return 2`n"
Invoke-Git add feature2.py
Invoke-Git commit -m 'feat(rebase): add feature two'
Invoke-Git checkout main
Write-Utf8File RELEASE_NOTES.md "# Release notes`n"
Invoke-Git add RELEASE_NOTES.md
Invoke-Git commit -m 'docs: add release notes'
Invoke-Git checkout feature/rebase-demo
Invoke-Git rebase main

Write-Host 'Step 7 - install and test local Git hooks' -ForegroundColor Cyan
$preCommit = @'
#!/bin/sh
hook_dir=${0%/*}
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$hook_dir/pre-commit.ps1"
exit $?
'@
Write-Utf8File (Join-Path $demoRepo '.git/hooks/pre-commit') $preCommit

$preCommitPowerShell = @'
$ErrorActionPreference = 'Stop'
Write-Host 'Running pre-commit checks...'

$diffLines = @(& git diff --cached --no-ext-diff --unified=0)
if ($LASTEXITCODE -ne 0) {
    Write-Error 'Could not inspect the staged diff.'
    exit 1
}

$addedText = ($diffLines | Where-Object {
    $_.StartsWith('+') -and -not $_.StartsWith('+++')
}) -join "`n"

if ($addedText -match '(?i)(SECRET|PASSWORD|API_KEY|TOKEN|PRIVATE_KEY)\s*=') {
    Write-Host 'BLOCKED: staged content appears to contain a secret assignment.'
    exit 1
}

$files = @(& git diff --cached --name-only --diff-filter=ACMR)
if ($LASTEXITCODE -ne 0) {
    Write-Error 'Could not list staged files.'
    exit 1
}

foreach ($file in $files) {
    $sizeText = (& git cat-file -s ":$file" 2>$null)
    if ($LASTEXITCODE -ne 0) {
        continue
    }

    $size = 0L
    if ([long]::TryParse(($sizeText | Select-Object -First 1), [ref]$size) -and
        $size -gt 1MB) {
        Write-Host "BLOCKED: staged file exceeds 1 MiB: $file"
        exit 1
    }
}

& git diff --cached --check
if ($LASTEXITCODE -ne 0) {
    exit 1
}

Write-Host 'Pre-commit checks passed.'
exit 0
'@
Write-Utf8File (Join-Path $demoRepo '.git/hooks/pre-commit.ps1') $preCommitPowerShell

$commitMessageHook = @'
#!/bin/sh
hook_dir=${0%/*}
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$hook_dir/commit-msg.ps1" "$1"
exit $?
'@
Write-Utf8File (Join-Path $demoRepo '.git/hooks/commit-msg') $commitMessageHook

$commitMessagePowerShell = @'
param(
    [Parameter(Mandatory = $true)]
    [string]$MessageFile
)

$firstLine = Get-Content -LiteralPath $MessageFile -TotalCount 1
if ($firstLine -notmatch '^(feat|fix|docs|style|refactor|test|chore|merge)(\([^)]+\))?: .+') {
    Write-Host 'Commit message must follow: type(optional-scope): subject'
    exit 1
}

exit 0
'@
Write-Utf8File (Join-Path $demoRepo '.git/hooks/commit-msg.ps1') $commitMessagePowerShell

Write-Utf8File secret.env "API_KEY=not-a-real-key`n"
Invoke-Git add secret.env
& git commit -m 'test: verify secret hook blocks commit'
if ($LASTEXITCODE -eq 0) {
    throw 'The secret-scanning hook did not block the test commit.'
}
Invoke-Git restore --staged secret.env
Remove-Item -LiteralPath secret.env
Write-Utf8File safe.txt "This staged content is safe.`n"
Invoke-Git add safe.txt
Invoke-Git commit -m 'test: verify safe commit passes hooks'

Write-Host 'Step 8 - find a real regression with git bisect' -ForegroundColor Cyan
Invoke-Git checkout main
Invoke-Git checkout -b demo/bisect
Write-Utf8File app.py @'
def calculate_total(items):
    return sum(item["price"] for item in items)
'@
Invoke-Git add app.py
Invoke-Git commit -m 'feat(calc): add total calculation'
$goodCommit = (& git rev-parse HEAD).Trim()
Write-Utf8File docs.txt "Calculation documentation.`n"
Invoke-Git add docs.txt
Invoke-Git commit -m 'docs(calc): document calculation'
Write-Utf8File app.py @'
def calculate_total(items):
    total = sum(item["price"] for item in items)
    return total / len(items)
'@
Invoke-Git add app.py
Invoke-Git commit -m 'feat(calc): calculate average price'
$badCommit = (& git rev-parse HEAD).Trim()
Write-Utf8File ui.txt "Display totals in the UI.`n"
Invoke-Git add ui.txt
Invoke-Git commit -m 'feat(ui): display calculation result'

$bisectTest = Join-Path $workRoot 'test_empty_total.py'
Write-Utf8File $bisectTest @'
import sys
from pathlib import Path

sys.path.insert(0, str(Path.cwd()))
from app import calculate_total

try:
    sys.exit(0 if calculate_total([]) == 0 else 1)
except Exception:
    sys.exit(1)
'@
Invoke-Git bisect start HEAD $goodCommit
Invoke-Git bisect run python $bisectTest
$identifiedCommit = (& git rev-parse refs/bisect/bad).Trim()
if ($identifiedCommit -ne $badCommit) {
    throw "Bisect identified $identifiedCommit, but the regression commit is $badCommit."
}
Invoke-Git bisect reset

Write-Host "`nFinal branch graph:" -ForegroundColor Cyan
Invoke-Git log --oneline --graph --decorate --all
Write-Host "`nGit workflow demo passed: $demoRepo" -ForegroundColor Green
