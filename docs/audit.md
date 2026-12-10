# Export audit and limitations

## Static audit

Seven final exports were inspected (86 nodes). The latest 04 export includes both recovery guard nodes and the corrected Telegram/Gmail branches; 06 includes all four recovery routes. All original pinData objects were empty. Original 05 was active; the other six were inactive. The repository uses the latest 04 version, not the earlier 20-node draft.

Sanitization removed all credential bindings, workflow and version IDs, instance metadata, original webhook IDs, private project/instance URLs, real test email and chat ID, and the fixed recovery lead UUID. New non-original webhook IDs are generated for templates. Sub-workflow references use placeholders and cached labels, and the error workflow setting is removed pending reconfiguration. All exports are inactive. Node IDs, node labels, public API URLs, node versions and workflow logic were retained. No raw database data, original screenshots, access tokens or execution logs are shipped. A pattern scan is not a guarantee that arbitrary future exports are safe.

## Important boundaries

- No live credential or provider execution was performed on the sanitized copies. Database SQL is reconstructed, not a verified live dump. No claim of one-click deployment.
- Exact replay protection uses timestamp plus normalized payload; independent resubmissions with new timestamps can create new leads.
- CRM search/create is not atomic. Company names are not unique and simultaneous searches can race. Ensure unique deal lead_id, but partial CRM write replay and concurrent runs still need testing.
- If AI qualification was saved before the stage update failed, replay can call the model again; the existing qualification row is retained by ignore-duplicates.
- Mandatory notification claims only act on pending records. The delivery guard blocks uncertain/failed records but does not reconcile provider state. Do not blindly reset sending/unknown. No automated retry or age-based recovery worker is included; attempt_count is not a general retry counter.
- Follow-up sending has similar claim behavior; stuck reminders need manual investigation. Multiple due reminders, archived/deleted deals and scheduler race conditions need additional validation.
- The AI classification `needs_review` or `out_of_scope` is recorded but does not currently route away from CRM. The AI model name is not persisted by the normal scoring code. The score is a rule-based heuristic; no validation against conversion outcomes.
- The public form is not hardened or authenticated; test-only guards exist later in the pipeline, not before every external call. Keep it unpublished. The demo sends test email only to the configured mailbox. Production requires early authorization, real consent/legal basis, data minimization, retention, access control, and abuse prevention.
- Error logging may fail when Supabase is down; the handler attempts Telegram anyway. Error alert delivery is not guaranteed. Logs omit full error payload; lead_id correlation is not implemented for errors.
- The original demo used a single lead per main/recovery execution. Some Code nodes rely on default run-once mode and single-item behavior; batch input is not supported by the main path.
