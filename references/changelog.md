# Changelog & Improvement Roadmap

## v1.0.0 — 2026-12-31
Initial release covering the 8 core pre-deploy guardrails for vibe-coded apps:
1. Frontend API keys & secrets audit
2. Backend authorization & IDOR (403) check
3. Database Row-Level Security (RLS)
4. AI endpoint login, per-user rate limits & hard spending caps
5. Supply-chain & exact package version pinning
6. Git hygiene & one-click rollback
7. Daily database backups & tested restore drill
8. Line-by-line auth & payments review

Includes automated scanners (`scripts/audit-guardrails.ps1` and `scripts/audit-guardrails.sh`) and detailed reference checklist (`references/checklist.md`).

---

## Backlog (Room for Future Improvements)
Add new guardrails here as real-world lessons come up:
- **#9 Security Headers & CSP**: Enforce `Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options`, and `Content-Security-Policy`.
- **#10 Webhook Replay & Timeout Protection**: Verify timestamp tolerance on webhooks and log failures to a dead-letter/error table.
- **#11 Input Validation & Injection Checks**: Confirm every API route validates bodies with Zod/Pydantic and uses parameterized queries.
- **#12 Observability & Uptime Alerts**: Error tracking (Sentry/system_errors) + uptime ping + alert channel.
- **#13 Secret Rotation Schedule**: Track API key creation dates and rotate production secrets quarterly.
- **#14 File Upload Safety**: Check MIME types, file sizes, SHA-256 deduplication, and private storage buckets with signed URLs.
- **#15 Automated CI Gate**: Run `audit-guardrails.sh` in GitHub Actions on every pull request.
