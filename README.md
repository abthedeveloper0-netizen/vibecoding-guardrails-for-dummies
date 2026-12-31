# Vibecoding Guardrails for Dummies

An extensible pre-deployment security, safety, cost-control, and reliability skill for **vibe-coded (AI-generated)** apps.

## What It Checks (v1.0.0)
1. **Frontend API Keys & Secrets** — no secrets leaked to browser code or Git.
2. **Authorization & IDOR (403)** — server verifies ownership/role on every request.
3. **Database Row-Level Security (RLS)** — nobody can dump other users' rows from the browser.
4. **AI Endpoint Protection** — login required, per-user rate limits, and hard provider spending cap.
5. **Supply-Chain Package Audit** — real maintained packages pinned to exact versions.
6. **Git & One-Click Rollback** — clean commits so broken AI edits can be reverted instantly.
7. **Database Backups & Tested Restore** — daily backups plus a verified restore drill.
8. **Line-by-Line Auth & Payments Review** — verify JWT/session checks, HMAC signatures, exact amounts, idempotency, and atomic DB commits.

## Structure
```text
vibecoding-guardrails-for-dummies/
├── SKILL.md                     # Main agent skill runbook
├── scripts/
│   ├── audit-guardrails.ps1     # Automated Windows/PowerShell scanner
│   └── audit-guardrails.sh      # Automated macOS/Linux/CI scanner
└── references/
    ├── checklist.md             # Deep checklist & copy-paste snippets
    └── changelog.md             # Version history & future roadmap
```

## Contributing / Extending
See `references/changelog.md` for planned guardrails (#9–#15). To add a new guardrail, update `references/checklist.md`, add script checks if automatable, add a short summary line to `SKILL.md`, and bump the version.
