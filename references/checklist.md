# Vibecoding Guardrails for Dummies — Detailed Reference Checklist

Use this reference when auditing or fixing any guardrail in depth.

---

## 1. Frontend API Keys & Secrets
- **Rule:** Anything shipped to the browser (JS bundle, `NEXT_PUBLIC_*`, `VITE_*`, `EXPO_PUBLIC_*`) is public.
- **Check:**
  - Grep client files for `SERVICE_ROLE`, `SECRET`, `PRIVATE_KEY`, `API_KEY`, `AIza`, `sk_live_`, `sk_test_`, `ghp_`, `xoxb-`.
  - Confirm `.env`, `.env.local`, `.env.production` are in `.gitignore`.
  - Confirm secret-entry settings pages only return booleans like `has_secret_key: true`, never raw secret values.
- **Fix:** Move calls using secrets into server-side API routes / Server Actions / Edge Functions.

## 2. Authorization & IDOR (403)
- **Rule:** Changing `/users/123` to `/users/456` must return `403 Forbidden` (or `404`).
- **Check:**
  - Every API route authenticates first (`401` if unauthenticated).
  - Ownership or role check runs on the server using the authenticated user ID from the verified session/JWT, never a user ID passed in JSON body or query string.
- **Fix:** Add explicit `if (record.owner_id !== session.userId) return 403` or `requireRole(...)`.

## 3. Database Row-Level Security (RLS)
- **Rule:** Never trust the frontend not to query the database directly.
- **Check:**
  - Every table created in SQL migrations has `ALTER TABLE <table> ENABLE ROW LEVEL SECURITY;`.
  - Policies explicitly restrict `SELECT` / `INSERT` / `UPDATE` / `DELETE` to `auth.uid()` or active verified roles.
  - Service-role keys are NEVER used in browser clients.
- **Example policy:**
  ```sql
  ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
  CREATE POLICY orders_owner_read ON orders
    FOR SELECT USING (auth.uid() = user_id);
  ```

## 4. AI Endpoint Abuse & Cost Protection
- **Rule:** Assume a bot will hit every public AI endpoint 10,000 times tonight.
- **Check:**
  - Endpoint requires authenticated session OR cryptographic webhook signature.
  - Per-user rate limit enforced (e.g., 10–30 requests/min via Redis/Upstash fixed-window).
  - Hard monthly spending cap / budget alert configured directly in the AI provider console.
  - Input length capped (e.g., Zod `.max(1000)`).

## 5. Supply-Chain & Package Audit
- **Rule:** AI tools can hallucinate or typosquat packages.
- **Check:**
  - Verify every dependency in `package.json` is a real, maintained project.
  - Pin exact versions (`"zod": "3.25.76"` instead of `"^3.25.76"`) matching your lockfile.
  - Run `npm audit` and resolve critical/high advisories before deploying.

## 6. Git Hygiene & One-Click Rollback
- **Rule:** If an AI edit breaks production tomorrow, you must be able to undo it in seconds.
- **Check:**
  - Repo is initialized with `git init`.
  - Clean commit exists prior to deploy (`git status` is clean).
  - Secrets and `.env*` files are absent from Git history.
  - Hosting platform (Vercel, Railway, Render, etc.) supports instant deployment rollback.

## 7. Database Backups & Tested Restore
- **Rule:** An untested backup is hope, not a backup.
- **Check:**
  - Paid/managed DB: enable daily automated backups + point-in-time recovery (PITR) where available.
  - Free-tier Supabase: schedule a weekly/daily `pg_dump` (e.g., GitHub Actions writing encrypted backup artifacts) OR upgrade when revenue starts.
  - **Restore drill:** Restore one backup into a scratch/staging database and verify row counts on key tables (`users`, `orders`, `payments`).

## 8. Line-by-Line Auth & Payments Review
- **Rule:** Read login, RBAC, and payment/webhook code line by line — never skim AI-generated money code.
- **Check (Auth):**
  - Uses server-verified user lookup (`supabase.auth.getUser()`), not unverified client session data.
  - Session cookies are `HttpOnly`, `Secure`, `SameSite`.
- **Check (Payments):**
  - Verifies provider HMAC signature over the **raw** request body.
  - Checks exact event type (`charge.success` / `payment_intent.succeeded`).
  - Checks currency and exact amount in smallest unit (kobo/cents) against DB total — never trusts client-supplied totals.
  - Idempotent on duplicate webhooks (unique reference/hash or status guard).
  - Atomic DB transaction/RPC updates order status, receipt, and stock together.
