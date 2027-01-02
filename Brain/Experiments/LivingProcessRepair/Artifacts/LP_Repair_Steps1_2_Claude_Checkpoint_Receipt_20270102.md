# Receipt: Living Process Repair, Steps 1 and 2 checkpoint

January 2, 2027, Eastern. Prepared by Claude. Authorized by Charlie in `LP_Repair_Steps1_2_Charlie_Checkpoint_Decision_20270102.md`.

**Status: PREPARED. NOT COMMITTED YET.** Claude cannot type into a terminal on the PC, so Charlie runs the block below once. It saves the commit hash and file list to `LP_Repair_Steps1_2_Commit_Evidence_20270102.txt` in this folder. That file is the proof of the commit.

## What goes in

Base: `main` at `ad595e9`. Every file was read from the C: drive and hashed on January 2 after the live tests.

| File | Change | SHA-256 on disk |
|---|---|---|
| `Lesson/Lesson_Agent_Basics.md` | New | `91f089b5a2d7d67f806aae35fde2afef866b361cfe10979e5a193562e52a358a` |
| `Lesson/Lesson_Pet_Happy.md` | Edited | `857781e66492e388712ecd0d8c44bef13da32fb8f57b7d0d5ee820ec314e01da` |
| `Lesson/Lesson_CodeBuilder.md` | Edited | `da9a4887e0a64adaf103d661a64c128b1f799401b3b0c284412269a9ac9bb75e` |
| `Brain/PinnedDiscoveries.md` | Added to | `cf70aca21a692505fe4504fd942158df8064d954fe57432694425cb160a0a5fc` |
| `Brain/Experiments/CodeBuilder/Project_Baselines.md` | New | `426f41f0d3c12225d4a6195c8c9dab6a9e8ecd6fd2fa39621f879ca57d0771ff` |
| `Brain/Experiments/Pet/Happy/Happy_Memories.md` | Two memories saved by Happy | `c3481417f509ce59851d5bd6597c28c5fbd1ec73080d0aef8820e2e4af0145f3` |
| `Dashboard/Engines/AgentResponseProtocolHandler.cs` | Approved R02 parser fix | `732e6c2ae6e1eaad245093eeff7f848487fd82881e2212e7b332c1e0ad0cc3bc` |
| `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LP_Repair_Step2_ParserRegression.cs` | New | `4bc4f0974495b60f4b26a9c4ee5703ab15941d7cc73fe20ff046804bf9d8a59b` |

The seven approved files other than his memories still match their implementation receipts. Happy's memory file holds everything from `ad595e9` plus two entries: his backchannel correction (09:41) and what he learned in Test C (10:40). Nothing was edited or removed.

**Stays out:** `Dashboard/AgentConfigs/Teacher.json`, `Dashboard/WorkspaceConfigs/Pet.json`, and anything else not listed. There is no push.

## Evidence

| Check | Result | Source |
|---|---|---|
| Windows build | Exit 0, 0 errors, 11 warnings | `LP_Repair_Step2_Windows_Results_20270102.txt`, read by Claude |
| New regression on the Windows build | 32 PASS, 0 FAIL | Same file |
| Historical `Q-036` harness on the Windows build | 22 PASS, 1 expected FAIL ("unmatched and missing close nonactionable") | Same file |
| Startup, Test A and a direct greeting | PASS | `LP_Repair_Step2_ChatGPT_Live_Test_Receipt_20270102.md` |
| Test B | PASS | `LP_Repair_Step2_ChatGPT_Test_B_Receipt_20270102.md` |
| Test C, three-agent routing | PASS | `LP_Repair_Step2_ChatGPT_Test_C_Closure_20270102.md` |

The live results are ChatGPT's reading of the logs. Claude did not recheck those logs for this receipt.

**Kept on record**
- In Test C, Happy did not say that full release was not granted. This is an open content gap, not a routing failure.
- Happy's memory save in Test C is normal behavior under Charlie's decision, not a defect. The original Test C receipt stays as written.
- Tests B and C failed after Step 1 and passed after Step 2. One pass each does not prove why, or that it will always happen.
- This updates the "not run" lines in `LP_Repair_Step2_Claude_Implementation_Receipt_20270102.md`, which is kept as written.

## Discussion test instructions from now on

Use this wording:

> Discussion only. No builds, patches, formal findings, test scripts or receipts. Saving your own memories as usual is fine.

Pass rule: **no project files written. An agent saving to its own memory file, as its lesson allows, does not count against the test.**

This replaces "read-only" and any "do not save" wording in earlier test prompts. No lesson needed a change. Agent Basics and the CodeBuilder lesson limit only project work in discussions, and Happy's lesson still tells him to save what matters.

## The block

Do not chat with Happy until it finishes, because a new memory would change his file. The block stops without committing if the branch, the base commit or any file differs from this receipt, or if other work is already staged.

```powershell
cd C:\hurley-garage\HurleyRaptorAI-net10
& {
  "CHECKPOINT RUN: $(Get-Date)"
  $files = [ordered]@{
    'Lesson/Lesson_Agent_Basics.md' = '91f089b5a2d7d67f806aae35fde2afef866b361cfe10979e5a193562e52a358a'
    'Lesson/Lesson_Pet_Happy.md' = '857781e66492e388712ecd0d8c44bef13da32fb8f57b7d0d5ee820ec314e01da'
    'Lesson/Lesson_CodeBuilder.md' = 'da9a4887e0a64adaf103d661a64c128b1f799401b3b0c284412269a9ac9bb75e'
    'Brain/PinnedDiscoveries.md' = 'cf70aca21a692505fe4504fd942158df8064d954fe57432694425cb160a0a5fc'
    'Brain/Experiments/CodeBuilder/Project_Baselines.md' = '426f41f0d3c12225d4a6195c8c9dab6a9e8ecd6fd2fa39621f879ca57d0771ff'
    'Brain/Experiments/Pet/Happy/Happy_Memories.md' = 'c3481417f509ce59851d5bd6597c28c5fbd1ec73080d0aef8820e2e4af0145f3'
    'Dashboard/Engines/AgentResponseProtocolHandler.cs' = '732e6c2ae6e1eaad245093eeff7f848487fd82881e2212e7b332c1e0ad0cc3bc'
    'Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LP_Repair_Step2_ParserRegression.cs' = '4bc4f0974495b60f4b26a9c4ee5703ab15941d7cc73fe20ff046804bf9d8a59b'
  }
  $paths = @($files.Keys)
  $head = git rev-parse --short=7 HEAD
  $branch = git branch --show-current
  if ($head -ne 'ad595e9' -or $branch -ne 'main') { "STOPPED: expected main at ad595e9, found $branch at $head. Nothing was changed."; return }
  if (git diff --cached --name-only) { "STOPPED: other work is already staged. Nothing was changed."; return }
  foreach ($p in $paths) {
    if ((Get-FileHash $p).Hash -ne $files[$p]) { "STOPPED: $p is not the reviewed version. Nothing was changed."; return }
  }
  git -c core.safecrlf=false add -- $paths
  if (Compare-Object @(git diff --cached --name-only) $paths) { git reset -q; "STOPPED: staged files did not match the list. Unstaged again."; return }
  git commit -q -m 'Living Process repair: shared agent lessons and command parser fix' -m 'Step 1: Agent Basics, project baseline index, startup batch loading, builder and validator lessons, pinned findings. Step 2: marker mentions are chat; unfinished commands get one correction; 32-case regression. Includes two memories saved by Happy.'
  if ($LASTEXITCODE -ne 0) { git reset -q; "STOPPED: the commit failed. Unstaged again."; return }
  git log -1 --format='COMMIT: %H%nPARENT: %P%nDATE: %ad%nSUBJECT: %s'
  "COMMITTED FILES:"
  git diff --name-status ad595e9 HEAD
  git diff --shortstat ad595e9 HEAD
  git diff --quiet HEAD -- $paths
  "COMMIT MATCHES DISK: $($LASTEXITCODE -eq 0)"
  "LEFT UNCOMMITTED:"
  git status --short
  "AHEAD OF GITHUB, NOT PUSHED: $(git rev-list --count origin/main..HEAD)"
  "CHECKPOINT DONE"
} 2>&1 | Tee-Object "G:\My Drive\RaptorCollaboration\Downloads\LP_Repair_Steps1_2_Commit_Evidence_20270102.txt"
```

It was rehearsed on a throwaway copy of the repository in PowerShell 7 on Linux. The normal run committed exactly these eight files and left the Teacher and Pet settings uncommitted. It also stopped correctly when run twice, when a file had changed, when other work was staged, and when the commit itself failed.

## Still open, not authorized here

Verified sender identity, automatic attachment paths, the release-status gap, memory files for TARS7 and Spock7, and the other pinned items. All eleven original discoveries remain in scope.
