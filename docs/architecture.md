# Architecture and workflow contracts

## Modules

| Workflow | Nodes | Input | Result |
|---|---:|---|---|
| 01 Lead Intake | 13 | n8n test form | completion page or validation/duplicate response |
| 02 AI Lead Qualification | 8 | normalized persisted lead | lead_id, qualified, success |
| 03 CRM Integration | 20 | lead_id | lead_id, three CRM IDs, crm_synced, success |
| 04 Communication & Follow-up | 22 | lead_id | lead_id, completed, success |
| 04B Follow-up Scheduler | 10 | hourly trigger | sent/cancelled notification rows, or no work |
| 05 Error Handling & Monitoring | 4 | n8n error event | error record and admin alert |
| 06 Lead Recovery | 9 | manually selected lead_id | completion result or skipped |

The main workflow waits for each sub-workflow. The scheduler and error handler run separately. Each intake/recovery invocation is designed for one lead.

## State and storage

`validated → qualified → crm_synced → completed` is the persisted successful path. `received`, `needs_review` and `failed` are available schema states but not all are persisted by the current flow. Invalid input exits before the database write. The AI's `qualification_status` is recorded but does not gate CRM synchronization; the processing state `qualified` means the analysis stage finished, not that the lead is necessarily sales-qualified.

- `leads`: normalized fields, raw form payload, unique submission key, stage and CRM IDs.
- `lead_qualifications`: one row per lead, AI result, score components and recommendations.
- `notifications`: unique `(lead_id, channel, event_key)`; pending → sending → sent; reminders may be cancelled. Ambiguous sends require operator review.
- `processing_logs`: failure metadata, generic error description and execution ID. Lead ID is nullable; full error payloads are deliberately excluded.

## AI and scoring

The Basic LLM Chain uses GPT-4.1 mini (temperature 0.2, max tokens 1500, max retries 2) and a manually specified JSON Schema. The prompt includes service, budget, currency, deadline and free-text description, not the dedicated name/email fields. Free text may itself contain sensitive content. The system prompt instructs the model not to follow customer instructions or invent requirements; this does not guarantee immunity to prompt injection.

Deterministic score: budget 30, supported service 25, deadline urgency 15, completeness 15, specificity 15. High ≥75, medium ≥45, low otherwise. Specificity uses English length/keyword heuristics; this is not a trained prediction model.

## CRM and communication

Contact lookup uses email; company search uses exact-name filter; deal lookup uses the custom unique lead_id property. Existing deal name, amount, pipeline and stage are preserved. Contact and company updates may overwrite submitted properties. Three default associations link the contact, company and deal. APIs mix version 2026-09, v3 and v4 as in the tested exports.

Notification registration ignores unique conflicts. Conditional PATCH from pending to sending claims an event; only a returned claim permits sending. A separate PATCH records the provider message ID and timestamp. The guard blocks uncertain/failed mandatory notifications and the final verifier requires both sent records plus a valid follow-up registration. It does not ensure the recipient read the message.

A reminder becomes eligible 24 hours after the lead's creation time; the hourly scheduler loads up to 50 due pending reminders and checks the deal stage. It sends only for default pipeline / appointmentscheduled / non-archived deals; otherwise it cancels a pending reminder. A failure during a batch can interrupt other items.

Manual recovery routes by the database's stage. A completed lead is skipped. No global per-lead lock or automatic retry policy is implemented.
