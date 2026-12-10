# Setup guide

Use a new isolated demo project; this is not a migration or a production installation. All exported workflows are inactive and credentials have been removed. Import and reconfigure before running. Do not publish the intake form: the original code distinguishes test from production form mode and only supports test communication. The scheduler should remain inactive for manual testing.

## 1. Database

Create a dedicated Supabase project. In SQL Editor run `database/schema.sql` once on a fresh database. The SQL is reconstructed from the project's recorded design and workflow contracts, not a live database dump; validate it in your own environment. Use a server-side Supabase secret key in an n8n Header Auth credential (`apikey`); never place it in a browser or commit it. RLS is enabled and public/anon/authenticated table access revoked. The service credential has elevated access; keep it server-side and scoped to a dedicated project.

## 2. HubSpot demo account

Create a dedicated demo CRM with contact, company and deal read/write access for a private integration. Store its token as an n8n Bearer Auth credential. Verify API versions used by the templates are supported by your account. Create these custom deal properties with the **internal names** shown:

| Property | Type |
|---|---|
| lead_id | single-line text, unique values required |
| lead_qualification_score | number |
| service_category | dropdown: ai_automation, ai_chatbot, website_development, api_integration, business_process_automation, other (internal values) |
| ai_summary | multi-line text |
| recommended_next_action | multi-line text |

The template assumes default pipeline ID `default` and initial stage ID `appointmentscheduled` (renamed New Lead in the original demo). Verify and change both `Prepare CRM Data` in 03 and `Is Deal Still New?` in 04B if using different internal IDs. Verify `hs_priority` accepts high/medium/low. New contact creation uses `hs_legal_basis = Not applicable` only for fictional test submissions; do not reuse this for real contacts. Use USD deal currency for this demo. Avoid real CRM data.

## 3. Credentials and placeholders

Create five n8n credentials: Supabase Header Auth, HubSpot Bearer Auth, OpenAI API, Telegram Bot API, Gmail OAuth2. Select credentials in the nodes listed below. Configure the bot in your own private chat and authorize your own Gmail test mailbox.

| Placeholder | Replacement |
|---|---|
| `https://your-supabase-project.invalid` | actual Supabase project URL in all Supabase HTTP nodes (keep /rest/v1 suffix) |
| `YOUR_TELEGRAM_CHAT_ID` | your private test chat ID in 04 Register Telegram Notification, Claim Telegram Notification, Register Follow-up Reminder, and 05 Send Error Alert |
| `YOUR_GMAIL_ADDRESS` | your own test email, only the first assignment in 04 Register Email Notification; keep the comparison against the placeholder unchanged |
| `https://your-n8n-instance.invalid/` | your n8n URL in 05 Send Error Alert text |
| `00000000-0000-0000-0000-000000000000` | actual test lead UUID in 06 Set Recovery Lead ID |
| `REPLACE_WITH_WORKFLOW_02_ID`, `03_ID`, `04_ID` (full placeholders in JSON) | select imported targets in Execute Sub-workflow nodes in 01 and 06 |

## 4. Import and wire workflows

Use n8n's JSON import in an isolated instance/project. Import 05, 02, 03, 04, 04B, 01, 06. Re-select each sub-workflow from the list in 01 and 06; keep Wait for Sub-Workflow Completion enabled. Sub-workflow triggers accept all data. In settings of 01, 02, 03, 04, 04B and 06 choose 05 as Error Workflow, retain Europe/Kyiv timezone and save failed executions. Use the error handler without pinned data. Check the imported form and regenerated webhook configuration. Keep intake and scheduler unpublished; use manual/test execution. If the editor requires saving/publishing an internal callable workflow, follow your installed n8n version's instructions without exposing a public form or enabling the scheduler. Do not publish secrets or production URLs.

## Credential assignment map

### 01 — Lead Intake

- **Supabase Header Auth:** Save Lead to Supabase.

### 02 — AI Lead Qualification

- **OpenAI API:** OpenAI Chat Model.
- **Supabase Header Auth:** Save Qualification to Supabase, Update Lead Status.

### 03 — CRM Integration

- **Supabase Header Auth:** Load Lead from Supabase, Save CRM IDs to Supabase.
- **HubSpot Bearer Auth:** Find HubSpot Contact, Save HubSpot Contact, Find HubSpot Company, Save HubSpot Company, Find HubSpot Deal, Save HubSpot Deal, Associate Contact with Company, Associate Deal with Contact, Associate Deal with Company.

### 04 — Communication & Follow-up

- **Supabase Header Auth:** Load Synced Lead, Register Telegram Notification, Claim Telegram Notification, Mark Telegram as Sent, Register Email Notification, Claim Email Notification, Mark Email as Sent, Register Follow-up Reminder, Load Notification Results, Mark Lead as Completed, Load Existing Notifications.
- **Telegram Bot API:** Send Telegram Notification.
- **Gmail OAuth2:** Send Confirmation Email.

### 04B — Follow-up Scheduler

- **Supabase Header Auth:** Load Due Reminders, Claim Follow-up Reminder, Mark Reminder as Sent, Cancel Follow-up Reminder.
- **HubSpot Bearer Auth:** Check HubSpot Deal Stage.
- **Telegram Bot API:** Send Follow-up Reminder.

### 05 — Error Handling & Monitoring

- **Supabase Header Auth:** Save Error Log.
- **Telegram Bot API:** Send Error Alert.

### 06 — Lead Recovery

- **Supabase Header Auth:** Load Recovery Lead.

## 5. Smoke test

Run the offline script `python3 scripts/check_exports.py` on the repository templates before editing. In the configured n8n copy, execute the intake workflow manually, submit a fictional @example.com inquiry, verify all sub-executions, three CRM IDs, the two test messages and three notification records. Follow the testing guide. The public JSON templates themselves have not been runtime-tested after sanitization.

Official references: [n8n documentation](https://docs.n8n.io/), [Supabase documentation](https://supabase.com/docs), [HubSpot developer documentation](https://developers.hubspot.com/), [OpenAI API documentation](https://platform.openai.com/docs).
