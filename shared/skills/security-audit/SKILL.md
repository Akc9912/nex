---
name: security-audit
description: Use for a focused security audit of a repository, service, or feature (authentication, authorization, secrets, input handling, file uploads, dependencies), or before a release that touches auth, payments, or user data.
---

# Security audit

Find what an attacker could actually do, with evidence. A finding without a
concrete attack path is noise. This is a report; change nothing unless the user
asks for fixes. For a quick risk check of a single diff, `code-review` is
enough; this skill goes deeper.

## 1. Map the attack surface

- Entry points: HTTP routes, webhooks, background jobs consuming queues, CLI
  commands, file uploads, websocket handlers.
- Trust boundaries: what comes from users, third parties, or the network.
- Assets: credentials, personal data, money, admin actions.
- Who calls what: which roles exist and which routes each may reach.

## 2. Run the scanners

All are installed by nex; run what applies and read the output, do not paste it
raw:

```bash
gitleaks git --redact --no-banner .        # secrets in history
gitleaks dir --redact --no-banner .        # secrets in the working tree
trivy fs --scanners vuln,secret,misconfig . # vulnerable deps, secrets, IaC/Docker config
semgrep scan --config p/default --error .  # code patterns (fetches rules from the registry)
```

Also run the ecosystem's own audit (`pnpm audit --prod`, `npm audit
--omit=dev`, `pip-audit`, `cargo audit`) when available. Scanner hits are leads:
confirm each one is reachable before reporting it.

## 3. Review by hand

Scanners miss logic flaws. Check:

- **Authentication:** session or token handling, expiry, logout, password reset
  and email change flows, rate limiting on login and signup.
- **Authorization:** every handler checks that the caller may act on *this*
  resource (tenant, owner), not just that they are logged in. Look for IDs taken
  from the request without an ownership check.
- **Input:** SQL built from strings, shell commands, path joins with user input,
  HTML output without escaping, server-side requests to user-supplied URLs,
  unsafe deserialization.
- **Files and storage:** upload size and type limits, presigned URL expiry and
  scope, public buckets, paths that let one user reach another's files.
- **Secrets:** in code, logs, error messages, client bundles, or `.env` files
  committed by mistake.
- **Transport and headers:** HTTPS only, cookie flags (`HttpOnly`, `Secure`,
  `SameSite`), CORS limited to known origins, CSRF protection on cookie auth.
- **Dependencies:** unmaintained packages, install scripts, packages pulled
  from unexpected registries.

## 4. Report

For each finding: severity (critical, high, medium, low), `path:line`, the
attack in one or two sentences (who does what to get what), the smallest fix,
and how to verify it. Order by severity. End with what was not checked (for
example infrastructure outside the repository).

If a real secret is exposed, say so immediately, do not print it, and recommend
rotation; removing it from the code does not remove it from history.
