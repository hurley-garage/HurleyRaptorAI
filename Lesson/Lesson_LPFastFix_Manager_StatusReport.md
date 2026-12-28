# Q-015 Status-Report Lesson

## Reusable Manager process

1. Treat `Brain/LPFastFix_Pipeline/queue.json` as the sole authoritative queue. Take a fresh snapshot and derive the work presentation and status report from its complete contents; do not rely on stale run-local summaries.
2. Before presenting or persisting a report, compare every queue item one by one against the authoritative queue snapshot, verifying its ID, priority, status, summary, and exact next action. Show each item exactly once in its appropriate category:
   - current work, including status, priority, and next action;
   - held work, which must not be presented as active work;
   - available backlog;
   - completion and integration-hold context when relevant.
3. Preserve every queue entry and every completion-receipt reference in the presentation. Do not omit completed history merely because the active work view is concise.
4. Ask the human whether to continue with the presented work or switch work. Readiness is not execution authorization; never automatically start, route, or modify work.
5. After an authorized and confirmed queue change, take a fresh snapshot of `Brain/LPFastFix_Pipeline/queue.json`, then reconcile the report at the exact root-relative path `Brain/LPFastFix_Pipeline/status_report.md`.
6. Record the confirmed current date in the reconciled report. Do not infer the date from `queue.json.updated_at` or another stale field.
7. Validate that the reconciled report reflects the fresh queue snapshot, preserves all entries and receipt references, and states the correct next actions.
8. Do not claim reconciliation succeeded until persistence of `Brain/LPFastFix_Pipeline/status_report.md` has been explicitly confirmed.
<!-- q029-confirmed-date -->
## Confirming the report date

Use a reliable current date supplied by the runtime or confirmed
session context while it remains applicable.

Do not assume that an LLM independently knows the current date.
Do not derive it from stale queue metadata, historical receipts,
or an earlier report.

Ask the human only when a reliable date is unavailable, stale,
or conflicting. Preserve historical dates when reporting historical
events.
