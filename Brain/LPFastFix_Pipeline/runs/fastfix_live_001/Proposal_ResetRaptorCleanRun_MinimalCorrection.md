# Proposed Minimal Correction — ResetRaptorCleanRun_v2

**Status:** Proposal for external ChatGPT review only. Do not apply or execute.

## Objective

Add the smallest safeguards needed for the reconciled offline contract:

- prevent concurrent reset instances;
- make writer quiescence explicit;
- preserve incrementally maintained evidence ZIPs unchanged;
- distinguish incomplete archives from verified archives;
- leave durable recovery evidence after success or failure.

## Proposed correction

### 1. Require explicit offline acknowledgment

Add a required switch such as:

```powershell
param([switch]$Apply, [switch]$OfflineAcknowledged)
```

For `-Apply`, fail closed unless `-OfflineAcknowledged` is present. Before any archive or deletion operation, require the documented operator precondition:

> Raptor, Dashboard, and every process that can write `Dashboard/Agentlogs/*.log` are stopped for the complete reset operation.

Retain the existing process check as a warning/fail-closed check, but do not treat a `Dashboard` process-name check alone as proof of quiescence.

### 2. Add a single-instance guard

For every invocation that can inspect or apply a reset, acquire one exclusive guard before mutable work begins, for example:

```text
Dashboard/Agentlogs/ResetRaptorCleanRun.lock
```

Use an exclusive create/open operation. If the guard already exists or cannot be acquired, stop without changing files. Release it in a `finally` block. If stale-lock recovery is needed, require explicit operator review rather than silently deleting the lock.

### 3. Stage generated archives and mark verification state

For each active lane, write new archives first to names that cannot be mistaken for complete output:

```text
<lane>_Logs_<stamp>.incomplete.zip
<lane>_Evidence_<stamp>.incomplete.zip
```

The existing incrementally maintained working evidence ZIP remains the source and is copied byte-for-byte; it is never rebuilt, normalized, replaced, or deleted.

After creation/copy, perform the existing entry and hash verification. Only after successful verification should each staged file be renamed to its final name:

```text
<lane>_Logs_<stamp>.zip
<lane>_Evidence_<stamp>.zip
```

If verification fails, retain the `.incomplete.zip` artifact, mark it failed in the durable report, and do not delete live logs. A final-name archive represents verified output only.

### 4. Add durable status reporting

Create a per-run report in a known report directory, using a temporary report followed by an atomic rename where supported:

```text
Dashboard/Agentlogs/ResetRaptorCleanRun_<stamp>.status.json
```

Record at minimum:

- run ID and start/end timestamps;
- requested mode and offline acknowledgment;
- guard acquisition and release state;
- lane names and source log paths;
- source SHA-256 hashes;
- staged archive paths and hashes;
- archive verification state: `Incomplete`, `Verified`, or `Failed`;
- evidence source path and unchanged source hash;
- live-log revalidation result;
- each deletion result;
- overall state: `Preview`, `VerifiedNotDeleted`, `Completed`, or `Failed`.

On exceptions, update the report before rethrowing. A failure report must identify whether any live log was deleted and which artifacts are incomplete or verified.

### 5. Preserve the existing safety ordering

Keep these existing behaviors:

1. preview mode writes nothing;
2. all active lanes complete preflight before archive creation;
3. all generated archives are verified before any deletion;
4. live log set and hashes are rechecked immediately before deletion;
5. stop-on-error behavior remains enabled;
6. fresh timestamp naming remains enabled.

The proposed changes do not authorize execution or alter the working evidence ZIPs.

## Focused disposable validation plan

Use a disposable fixture outside the live workspace with two synthetic lanes and generated test logs.

1. **Preview and contract**
   - Run preview with and without offline acknowledgment.
   - Confirm no files change and the status distinguishes preview from apply.

2. **Guard**
   - Hold the lock from a second process.
   - Confirm the reset stops before archive or log changes.
   - Test normal release and simulated exception cleanup.

3. **Archive state**
   - Inject archive creation, copy, and verification failures.
   - Confirm `.incomplete.zip` remains, no final archive is published, and live logs are not deleted.
   - Confirm only verified archives receive final names.

4. **Evidence preservation**
   - Hash each working evidence ZIP before and after.
   - Confirm the source ZIP is byte-identical and was not rebuilt or removed.

5. **Offline/writer condition**
   - Run with the known writer stopped.
   - Simulate a writer or changed log during the operation.
   - Confirm the operation fails closed and reports the condition.

6. **Partial deletion**
   - Inject a failure after one deletion.
   - Confirm the durable report identifies the partial state, remaining logs, verified archives, and recovery action.

7. **Successful canary**
   - Run once on the disposable fixture.
   - Independently verify archive contents and hashes, status JSON, preserved evidence ZIPs, and expected cleanup.
   - Do not promote to live use until the report and recovery behavior are reviewed.

## Review boundary

This is a proposed design artifact for external ChatGPT review. No script was modified, executed, or dispatched.
