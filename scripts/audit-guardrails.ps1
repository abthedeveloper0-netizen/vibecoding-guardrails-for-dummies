param(
  [string]$ProjectRoot = (Get-Location).Path
)

$ErrorActionPreference = 'Continue'
Write-Host "=== Vibecoding Guardrails for Dummies — Automated Audit ===" -ForegroundColor Cyan
Write-Host "Project: $ProjectRoot`n"

$failures = 0

# 1. Frontend secret pattern scan
Write-Host "[1/6] Scanning frontend/source for hardcoded secret patterns..." -ForegroundColor Yellow
$srcDir = Join-Path $ProjectRoot "src"
if (Test-Path $srcDir) {
  $secretHits = Get-ChildItem $srcDir -Recurse -File -Include *.ts,*.tsx,*.js,*.jsx |
    Where-Object { $_.FullName -notmatch '\\tests\\' } |
    Select-String -Pattern "AIza[0-9A-Za-z_-]{35}|sk_live_[0-9a-zA-Z]{16,}|ghp_[0-9a-zA-Z]{20,}|xoxb-[0-9A-Za-z-]+"
  if ($secretHits) {
    Write-Host "  FAIL: Possible hardcoded secret(s) found:" -ForegroundColor Red
    $secretHits | ForEach-Object { Write-Host "    $($_.Path):$($_.LineNumber)" }
    $failures++
  } else {
    Write-Host "  PASS: No hardcoded secret key patterns found in src/." -ForegroundColor Green
  }
} else {
  Write-Host "  SKIP: No src/ directory found." -ForegroundColor DarkGray
}

# 2. .gitignore check for .env files
Write-Host "[2/6] Checking .gitignore protects .env files..." -ForegroundColor Yellow
$gitignore = Join-Path $ProjectRoot ".gitignore"
if ((Test-Path $gitignore) -and ((Get-Content $gitignore -Raw) -match '\.env')) {
  Write-Host "  PASS: .gitignore mentions .env files." -ForegroundColor Green
} else {
  Write-Host "  FAIL: .gitignore missing or does not exclude .env files!" -ForegroundColor Red
  $failures++
}

# 3. RLS check in SQL migrations
Write-Host "[3/6] Checking SQL migrations for Row-Level Security (RLS)..." -ForegroundColor Yellow
$migDir = Join-Path $ProjectRoot "supabase\migrations"
if (Test-Path $migDir) {
  $sqlText = (Get-ChildItem $migDir -Filter *.sql | ForEach-Object { Get-Content $_.FullName -Raw }) -join "`n"
  if ($sqlText -match 'ENABLE ROW LEVEL SECURITY') {
    Write-Host "  PASS: RLS enabled statements found in migrations." -ForegroundColor Green
  } else {
    Write-Host "  FAIL: No ENABLE ROW LEVEL SECURITY statements found in supabase/migrations!" -ForegroundColor Red
    $failures++
  }
} else {
  Write-Host "  MANUAL: No supabase/migrations folder found — verify DB RLS manually." -ForegroundColor DarkYellow
}

# 4. Pinned dependencies check
Write-Host "[4/6] Checking package.json for unpinned version ranges (^ / ~ / *)..." -ForegroundColor Yellow
$pkgPath = Join-Path $ProjectRoot "package.json"
if (Test-Path $pkgPath) {
  $pkg = Get-Content $pkgPath -Raw | ConvertFrom-Json
  $unpinned = @()
  foreach ($sec in @('dependencies', 'devDependencies')) {
    if ($pkg.$sec) {
      $pkg.$sec.PSObject.Properties | ForEach-Object {
        if ($_.Value -match '^[\^~*]') {
          $unpinned += "$sec/$($_.Name): $($_.Value)"
        }
      }
    }
  }
  if ($unpinned.Count -gt 0) {
    Write-Host "  WARN/FAIL: $($unpinned.Count) unpinned package(s) found." -ForegroundColor Red
    $unpinned | Select-Object -First 10 | ForEach-Object { Write-Host "    $_" }
    $failures++
  } else {
    Write-Host "  PASS: All dependencies are pinned to exact versions." -ForegroundColor Green
  }
} else {
  Write-Host "  SKIP: No package.json found." -ForegroundColor DarkGray
}

# 5. Git repository check
Write-Host "[5/6] Checking Git initialization for rollback readiness..." -ForegroundColor Yellow
if (Test-Path (Join-Path $ProjectRoot ".git")) {
  Write-Host "  PASS: Git repository initialized." -ForegroundColor Green
} else {
  Write-Host "  FAIL: Not a Git repository! Run 'git init' before deploying." -ForegroundColor Red
  $failures++
}

# 6. Manual reminders
Write-Host "[6/6] Manual checks required:" -ForegroundColor Yellow
Write-Host "  - Confirm AI provider hard monthly spending cap is set."
Write-Host "  - Confirm daily DB backups are enabled AND test restoring one."
Write-Host "  - Read auth & payment/webhook handlers line by line."

Write-Host "`nDone. Automated failures: $failures" -ForegroundColor Cyan
exit $failures
