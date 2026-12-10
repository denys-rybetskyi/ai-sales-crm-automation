# Manual test report and reproduction guide

## Original demo observations (December 9–10, 2026)

| Test | Evidence observed | Status |
|---|---|---|
| Follow-up send | Telegram message ID recorded; `sent`, attempt 1 | Pass |
| Follow-up replay | no pending item returned | Pass |
| Follow-up cancellation | separate test record `cancelled`, attempt 0, no provider ID | Pass |
| End-to-end intake | form completion, all main nodes green, 3 CRM IDs, visible $15,000 deal, score 75; Telegram and Gmail received; both sent and follow-up pending | Pass |
| Recovery: completed | skipped response | Pass |
| Recovery: communication | 5 existing notification rows and message IDs unchanged; lead completed | Pass |
| Recovery: CRM | synthetic qualified lead completed, three CRM IDs | Pass |
| Recovery: AI | synthetic validated lead completed, score 85 and correct chatbot summary | Pass |
| Recovery: uncertain delivery | simulated sending record remained unchanged, CRM synced, guard raised an error | Pass |
| Error handling | real integrated sub-execution error recorded in processing_logs and Telegram alert received | Pass |
| Recovery after operator reset | simulated test row reset to pending; completion response returned | Pass for completion |

The final recovery notification rows were not separately queried. Tests used fictional leads and the author's own inbox/chat. Tests do not establish production reliability. No raw execution data or screenshots are included.

## Reproduce in a dedicated demo

1. Submit a test form with fictional name, `portfolio.test@example.com`, company `Example Demo Systems`, service AI Automation, budget 15000, a detailed project description and a future deadline. Verify the completion screen. Save the generated lead UUID privately.
2. Use the read-only query below; expect `completed`, a score between 0 and 100, all three CRM IDs, sent Gmail/Telegram and a pending follow-up. Check the CRM UI and your actual test inbox/chat.
3. Set the recovery lead ID to that completed UUID and run 06. Expect `recovery_action: skipped` and no new messages.
4. For the remaining recovery routes, use separate synthetic fixtures in a dedicated database (see `database/test-fixtures.sql`), not a reset of completed records. First run the qualified/validated fixtures through 06 individually. Compare result IDs and notification rows. The uncertain fixture deliberately blocks communication after CRM; check the error log and admin message, then follow the manual resolution instructions in that fixture file only.
5. For follow-up testing use a dedicated demo with only the intended reminder due. Move its scheduled_at into the past and manually execute 04B, first with a New Lead deal; expect sent. Re-run and expect no repeated message. For a different pending fixture, move its deal to Contacted before executing; expect cancelled. Do not change previously sent records or enable the hourly scheduler before validation.

```sql
SELECT l.id, l.processing_status, l.hubspot_contact_id,
       l.hubspot_company_id, l.hubspot_deal_id, q.lead_score,
       n.event_key, n.delivery_status, n.attempt_count,
       n.external_message_id, n.scheduled_at, n.sent_at
FROM public.leads l
LEFT JOIN public.lead_qualifications q ON q.lead_id = l.id
LEFT JOIN public.notifications n ON n.lead_id = l.id
WHERE l.email = 'portfolio.test@example.com'
ORDER BY l.created_at DESC, n.event_key;
```

## Not yet verified

Fresh import of sanitized exports, concurrent intake/recovery, partial HubSpot write replay, retry after AI result persisted but before lead status update, multiple due reminders in one run, failure of the error logger itself, long-running production schedules, and adversarial/edge-case input. These should be tackled before real deployment.
