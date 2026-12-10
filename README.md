# NovaFlow AI — Sales & CRM Automation


[![Project Presentation](https://img.shields.io/badge/Project_Presentation-PDF-2563EB?style=for-the-badge)](presentation/NovaFlow_AI_Portfolio.pdf)
[![Status](https://img.shields.io/badge/Status-Tested_MVP-16A34A?style=for-the-badge)](docs/testing.md)
[![Workflows](https://img.shields.io/badge/Workflows-7-EA4B71?style=for-the-badge)](workflows/)
[![Documentation](https://img.shields.io/badge/Documentation-Available-64748B?style=for-the-badge)](docs/)

An n8n portfolio project that transforms a B2B project inquiry into an AI-qualified lead, a linked HubSpot CRM deal, and a verified communication record. Built as a controlled demo with fictional customers, not a live sales system.

**Stack:** n8n · JavaScript · OpenAI GPT-4.1 mini · Supabase / PostgreSQL · HubSpot REST API · Telegram Bot API · Gmail OAuth2

**Scope:** 7 modular workflows, 86 nodes, 4 database tables. Tested end-to-end in the original demo environment in December 2026.

## Architecture

```mermaid
flowchart TD
  A[01 Lead Intake] --> B[02 AI Qualification]
  B --> C[03 CRM Integration]
  C --> D[04 Communication and Follow-up]
  D --> E[Completed]
  D --> N[(Notification records)]
  F[04B Follow-up Scheduler] --> N
  F --> H[Check HubSpot stage]
  H --> T[Send or cancel reminder]
  R[06 Manual Lead Recovery] --> B
  R --> C
  R --> D
  A -. failure .-> X[05 Error Handling]
  B -. failure .-> X
  C -. failure .-> X
  D -. failure .-> X
  F -. failure .-> X
  R -. failure .-> X
  X --> L[(Processing logs)]
  X --> M[Telegram error alert]
```

## Business capabilities

- Validate and normalize form submissions; deduplicate exact submission replays using a SHA-256 key and database uniqueness.
- Extract customer needs with a structured LLM output; calculate a separate deterministic score and priority.
- Find or create HubSpot contacts, companies and deals; associate CRM records and preserve manager-owned deal fields on updates.
- Send a manager Telegram notification and a test Gmail confirmation to a configured mailbox; register a 24-hour follow-up.
- Check the CRM stage before sending or cancelling a reminder. Use conditional notification claims to prevent repeated sends for the same event.
- Log failures centrally, alert the administrator and manually resume processing from the last persisted state.

## Results demonstrated

| Scenario | Result in original demo |
|---|---|
| New lead → AI → CRM → communication | Passed; $15,000 fictional deal, score 75, completed |
| Follow-up send / replay / cancellation | Passed in manual scheduler tests |
| Completed lead recovery | Skipped |
| Resume communication | Passed; existing message IDs and row count unchanged |
| Resume qualified lead | Passed |
| Resume validated lead | Passed |
| Simulated uncertain delivery | Blocked; error log and Telegram alert confirmed |
| Resume after resolving simulated delivery | Completed |

These are observed demo results, not automated regression tests or production guarantees. The anonymized templates in this repository have not been re-imported and executed.

## Repository

- [`workflows/`](workflows/) — inactive sanitized n8n exports; reconnect credentials and sub-workflows before use.
- [`database/schema.sql`](database/schema.sql) — reconstructed schema for a fresh Supabase project.
- [`docs/setup-guide.md`](docs/setup-guide.md) — configuration and import instructions.
- [`docs/architecture.md`](docs/architecture.md) — state model, workflow contracts and design decisions.
- [`docs/testing.md`](docs/testing.md) — observed tests and reproducible manual checks.
- [`docs/audit.md`](docs/audit.md) — sanitization and known limitations.
- [`scripts/check_exports.py`](scripts/check_exports.py) — offline structural checks for exported JSON.

## Getting started

Read the [setup guide](docs/setup-guide.md). Use only a separate demo environment, fictional `@example.com` customers, your own test mailbox and your own private Telegram chat. The form and scheduler are inactive in these exports. Do not expose them as a public service.

## Limitations

This is a portfolio MVP. Recovery is operator-initiated; it is not an automatic retry service. Exactly-once delivery, concurrent recovery, partial CRM write failures, and multi-item scheduler behavior are not guaranteed. Production privacy, legal basis, access control, retention, monitoring and rate limiting require further work. A successful provider send response is not proof of end-user delivery. See [audit](docs/audit.md).
