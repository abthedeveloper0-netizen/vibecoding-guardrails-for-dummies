#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$(pwd)}"
FAILURES=0

echo "=== Vibecoding Guardrails for Dummies — Automated Audit ==="
echo "Project: $PROJECT_ROOT"
echo ""

echo "[1/6] Scanning src/ for hardcoded secret patterns..."
if [ -d "$PROJECT_ROOT/src" ]; then
  if grep -rnE --exclude-dir=tests 'AIza[0-9A-Za-z_-]{35}|sk_live_[0-9a-zA-Z]{16,}|ghp_[0-9a-zA-Z]{20,}|xoxb-[0-9A-Za-z-]+' "$PROJECT_ROOT/src" >/dev/null 2>&1; then
    echo "  FAIL: Possible hardcoded secret(s) found!"
    FAILURES=$((FAILURES + 1))
  else
    echo "  PASS: No hardcoded secret key patterns found in src/."
  fi
else
  echo "  SKIP: No src/ directory found."
fi

echo "[2/6] Checking .gitignore protects .env files..."
if [ -f "$PROJECT_ROOT/.gitignore" ] && grep -q '\.env' "$PROJECT_ROOT/.gitignore"; then
  echo "  PASS: .gitignore mentions .env files."
else
  echo "  FAIL: .gitignore missing or does not exclude .env files!"
  FAILURES=$((FAILURES + 1))
fi

echo "[3/6] Checking SQL migrations for Row-Level Security (RLS)..."
if [ -d "$PROJECT_ROOT/supabase/migrations" ]; then
  if grep -rqi 'ENABLE ROW LEVEL SECURITY' "$PROJECT_ROOT/supabase/migrations"; then
    echo "  PASS: RLS enabled statements found in migrations."
  else
    echo "  FAIL: No ENABLE ROW LEVEL SECURITY statements found!"
    FAILURES=$((FAILURES + 1))
  fi
else
  echo "  MANUAL: No supabase/migrations folder found — verify DB RLS manually."
fi

echo "[4/6] Checking package.json for unpinned version ranges..."
if [ -f "$PROJECT_ROOT/package.json" ]; then
  if grep -qE '"\s*[\^~*]' "$PROJECT_ROOT/package.json"; then
    echo "  FAIL: Unpinned package range(s) found in package.json."
    FAILURES=$((FAILURES + 1))
  else
    echo "  PASS: All dependencies look pinned."
  fi
else
  echo "  SKIP: No package.json found."
fi

echo "[5/6] Checking Git initialization..."
if [ -d "$PROJECT_ROOT/.git" ]; then
  echo "  PASS: Git repository initialized."
else
  echo "  FAIL: Not a Git repository! Run 'git init' before deploying."
  FAILURES=$((FAILURES + 1))
fi

echo "[6/6] Manual checks required:"
echo "  - Confirm AI provider hard monthly spending cap is set."
echo "  - Confirm daily DB backups are enabled AND test restoring one."
echo "  - Read auth & payment/webhook handlers line by line."

echo ""
echo "Done. Automated failures: $FAILURES"
exit "$FAILURES"
