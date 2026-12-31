---
name: vibecoding-guardrails-for-dummies
description: >-
  Pre-deployment security, safety, cost-control, and reliability checklist for
  vibe-coded apps (also matches "vibecoding guardraild for dummys", "vibecoding
  guardrails", "pre-deploy audit", or "before I deploy"). Audits frontend API
  keys, backend IDOR/403 authorization, database Row-Level Security (RLS), AI
  endpoint auth/rate limits/spending caps, supply-chain package pinning, Git
  rollback readiness, tested database backups, and line-by-line review of auth
  and payment code. Modular and designed to grow with new guardrails over time.
---

# Vibecoding Guardrails for Dummies

**Version:** `1.0.0`

Use this skill whenever a user is about to deploy a vibe-coded (AI-generated) app, asks for a pre-deploy safety check, or wants to audit an existing codebase against real-world launch disasters.

> **Core rule:** Anything running in the browser is public. Trust nothing from the client. Verify ownership, limits, and money on the server.

## Runbook (Execute in Order)

Run the automated scanner first when available:
- Windows PowerShell: [audit-guardrails.ps1](./scripts/audit-guardrails.ps1)
- macOS / Linux / CI: [audit-guardrails.sh](./scripts/audit-guardrails.sh)

Then walk through all **8 Guardrails** and report **PASS / FAIL / MANUAL** for each one. Fix every `FAIL` before recommending deploy.

1. **Frontend API Keys & Secrets**
   - Confirm no secret keys, service-role keys, AI keys, payment secrets, or webhook tokens appear in client components, browser bundles, or `NEXT_PUBLIC_*` / `VITE_*` / `REACT_APP_*` variables.
   - Verify `.env` / `.env.local` are listed in `.gitignore` and never committed to Git.

2. **Authorization & IDOR Check (403 on Tampered IDs)**
   - Inspect every dynamic route (`[id]`, `:id`, `?userId=...`) and state-changing API endpoint.
   - Confirm the backend derives the actor from a server-verified session/token (never from request body/query params) and returns `401` when logged out or `403` when the actor does not own the record / lacks the role.

3. **Database Row-Level Security (RLS)**
   - Confirm RLS is enabled on every public table (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`).
   - Confirm policies scope rows to `auth.uid()` or verified roles, and that no anon/browser key can dump other users' rows directly.

4. **AI Endpoint Abuse & Cost Protection**
   - Confirm every AI/LLM endpoint requires authentication (or strict webhook signature verification).
   - Confirm per-user rate limiting is enforced (e.g., Redis/Upstash fixed-window or sliding-window).
   - Remind the user to verify a **hard monthly spending cap** inside their AI provider dashboard (Gemini, OpenAI, Anthropic, etc.).

5. **Supply-Chain & Package Audit**
   - Check `package.json` (or `requirements.txt`) for unpinned ranges (`^`, `~`, `*`), unfamiliar/hallucinated packages, and run `npm audit`.
   - Pin exact versions matching the lockfile for reproducible builds.

6. **Git Hygiene & One-Click Rollback**
   - Confirm the project is inside a Git repository with clean commits before deploying (so any broken AI edit can be rolled back with `git revert` or a hosting rollback).
   - Never commit `.env*` secrets or build artifacts.

7. **Database Backups & Tested Restore**
   - Confirm daily automated backups are configured (or a scheduled `pg_dump` workflow for free tiers that do not include daily downloadable backups).
   - Confirm the user has **tested restoring** at least one backup into a scratch/staging database — an untested backup is not a backup.

8. **Line-by-Line Auth & Payments Review**
   - Read every line of login/session/RBAC and payment/webhook handlers.
   - For payments: verify webhook HMAC signature over raw body, exact currency + smallest-unit amount match, idempotency on duplicate events, and atomic server-side order updates.

## Output Format

Summarize findings in a short table:

| # | Guardrail | Status | Finding / Fix Applied |
|---|-----------|--------|-----------------------|
| 1 | Frontend API keys | PASS / FAIL / MANUAL | ... |
| ... | ... | ... | ... |

List exact manual steps only the user can perform in external dashboards (e.g., AI hard spending cap, backup restore drill).

## Deep References & Extensibility

- Full explanations, copy-paste snippets, and manual checklists: [checklist.md](./references/checklist.md)
- Version history & roadmap for future guardrails: [changelog.md](./references/changelog.md)

### Adding New Guardrails Later
1. Add the new check to [checklist.md](./references/checklist.md) under the next number (e.g., Guardrail #9).
2. Add the automated check (if scriptable) to both [audit-guardrails.ps1](./scripts/audit-guardrails.ps1) and [audit-guardrails.sh](./scripts/audit-guardrails.sh).
3. Add a concise 2-line entry to `SKILL.md` and bump the version in [changelog.md](./references/changelog.md).
