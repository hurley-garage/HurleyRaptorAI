# Manager Recovery Procedure

1. **Create a checkpoint before interruption**
   - Record the active queue item, authoritative queue status, last confirmed completed action, pending action, exact specialist destination, known blockers, and authorization requirements.
   - Reference all supporting artifacts using complete repository-relative paths.
   - Do not represent intended, emitted, or interrupted work as completed without confirmed evidence.

2. **Recover against the authoritative queue**
   - On restart, treat `Brain/LPFastFix_Pipeline/queue.json` as authoritative.
   - Reconcile the checkpoint with the matching queue item, including its ID, status, priority, summary, and exact next action.
   - Preserve unrelated held, backlog, and completed work; do not infer progress from stale summaries or intent.

3. **Separate confirmed evidence from recovery context**
   - Identify which facts are confirmed by persisted artifacts, which actions remain pending, and which details were manually supplied in the checkpoint.
   - Manually supplied recovery context may identify a pending action but does not prove that an interrupted command executed or persisted successfully.
   - Automatic recovery of interrupted commands is not established by recovering metadata.

4. **Respect authorization boundaries**
   - Previous authorization does not renew automatically after restart.
   - Obtain fresh human authorization before any execution, dispatch, retry, queue transition, or other continuation.
   - Identify the specifically authorized continuation before issuing an action.

5. **Use exact attachment paths**
   - Attach checkpoint, investigation, and relevant evidence using complete repository-relative paths, for example:
     - `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-002_ResumeCheckpoint.md`
     - `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/Q-002_RestartResumeInvestigation.md`
     - `Brain/Lesson/Lesson_Raptor_SpecialistEvidence.md`

6. **Do not blindly retry**
   - Never retry an unfinished or unconfirmed action solely because it appears pending.
   - First determine whether execution, persistence, partial execution, or a receipt is confirmed.
   - If evidence is absent, stop at the authorization boundary and ask the human for direction.

7. **Report and await confirmation**
   - Report the recovered state, last confirmed action, pending action, destination, blockers, and authorization requirement.
   - After an authorized action, await explicit result or persistence confirmation before claiming success.
   - Do not mark the queue item complete unless completion is separately authorized and confirmed.
