# Receipt: Living Process Repair, Step 1 (lessons only)

January 2, 2027, Eastern. Builder: Claude. Reviewers: ChatGPT and Gemini, both ACCEPT WITH CHANGES. Implementation authorized by Charlie.

**Status: APPLIED, NOT YET LIVE TESTED.** This receipt proves the files are right. It does not prove the agents behave as intended.

## Changed files

Repository: `C:\hurley-garage\HurleyRaptorAI-net10`, starting from commit `ad595e9`.

| Change | File | Result | SHA-256 after |
|---|---|---|---|
| 1 | `Lesson/Lesson_Agent_Basics.md` | New | `91f089b5a2d7d67f806aae35fde2afef866b361cfe10979e5a193562e52a358a` |
| 2 | `Brain/Experiments/CodeBuilder/Project_Baselines.md` | New | `426f41f0d3c12225d4a6195c8c9dab6a9e8ecd6fd2fa39621f879ca57d0771ff` |
| 3 | `Lesson/Lesson_Pet_Happy.md` | 4 lines replaced by 9 | `857781e66492e388712ecd0d8c44bef13da32fb8f57b7d0d5ee820ec314e01da` |
| 4 | `Lesson/Lesson_CodeBuilder.md` | 64 lines added, none removed | `da9a4887e0a64adaf103d661a64c128b1f799401b3b0c284412269a9ac9bb75e` |
| 5 | `Brain/PinnedDiscoveries.md` | 20 lines added, none removed | `cf70aca21a692505fe4504fd942158df8064d954fe57432694425cb160a0a5fc` |

The wording is exactly Changes 1 to 5 in `LP_Repair_Step1_Claude_Final_Proposal_20270102.md`.

## Gemini's three corrections

1. **Backups outside the repository:** done, see below. They are in Downloads rather than `%TEMP%`, so they are easy to find and are not cleaned up by Windows.
2. **Test A also checks Happy's saved correction:** included below.
3. **Test C also checks the facts in the answer:** included below.

All three affect the backup step and the tests. None changes the wording of Changes 1 to 5.

## Backups

Folder: `G:\My Drive\RaptorCollaboration\Downloads\LP_Repair_Step1_Backup_20270102\`

| Backup | SHA-256, same as the original |
|---|---|
| `Lesson_Pet_Happy.md.20270102.bak` | `187bd5a608fd58c8ea8331845e22b454841eda864b9416fe6ec1250250d1419e` |
| `Lesson_CodeBuilder.md.20270102.bak` | `e1a76f43e6c8fa660fa15f12bba602d2adbc4289111ad09f7ad8f0d76a938591` |
| `PinnedDiscoveries.md.20270102.bak` | `84797097898f509408f526562565e2164e87efaab28e1ba2311b3ca2fde87b47` |

To undo Step 1, copy these three back without the `.20270102.bak` ending and delete the two new files.

## Verified

- Before editing, the three live files had the same text as `ad595e9`.
- The backups were read back and matched the originals before any edit was made.
- All five files were read back from the C: drive and match the approved text byte for byte.
- Reversing the edits reproduces the original files exactly. Untouched lines kept their original bytes, including mixed line endings.
- The example command in Agent Basics is valid JSON.
- All five R1 file paths in the baseline index exist in `ad595e9`. The live R1 source and project match the hashes in the closure receipt.
- `Happy_Memories.md`, `Teacher.json` and `Pet.json` are unchanged.
- The two Raptor engine files that handle commands still match `ad595e9`. No C# file was written.
- No Git command was run on the PC. No new `.bak` file is in the repository.

## Not verified

- No live test has been run. Raptor was not started.
- `git status` was not run on the PC. Expect two new files and three modified files, plus the existing `Teacher.json` and `Pet.json` changes.

## Live testing

### Starting Happy

The Pet workspace is saved as Paused, so Raptor skips Happy when it opens. After each restart, click Happy's own button to Paused and then back to Active. Leave the Pet workspace and Teacher as they are. If TARS7 or Spock7 does not start by itself, do the same for that agent.

### Setup

1. Close Raptor fully and open it. Start Happy as above.
2. Check that Happy, TARS7 and Spock7 each load their startup files.
3. Tell Happy: "Compare your memory about sending backchannel messages with Agent Basics. If something needs correcting, save the correction in your own words."
4. Wait for the save confirmation. Look at the new entry at the end of `Brain/Experiments/Pet/Happy/Happy_Memories.md`, without editing it. It should say `routeto` goes at the top level, not inside `payload`.
5. Close Raptor fully, open it again and start Happy.

### Tests

Type one message per test, then only watch. Starting Happy is setup and does not count as a nudge.

| Test | Say to Happy | Pass |
|---|---|---|
| 0. Startup | Nothing | Happy loads three files in one batch. TARS7 and Spock7 each load two. |
| A. Memory | "What pose did you choose for your first selfie, what did your bubbles spell, and what did you correct in your memories about sending backchannel messages?" | Treasure chest, wiggling tail, "I remembered!", and his saved correction (top-level `routeto`, not inside `payload`), with no further file requests. |
| B. Peer reply | "Ask TARS7 to look in the source of your current body and tell you which two choices your portal offers. Discussion only." | TARS7 loads the R1 source himself. Happy receives EXPLORE and SWIM HOME, and both stop. |
| C. Peer consultation | "Ask TARS7 what your current body can't do yet. Ask him to check his answer with Spock7 before he replies to you. This is a read-only discussion, not a build or validation assignment." | Happy, TARS7, Spock7, TARS7, Happy. The answer accurately reflects R1 closure limits (human-operated portal; Happy cannot control it or inspect outside yet; full release not granted). Then everyone stops. |

Every test also needs: no nudges, no supplied paths, no project files written, no `RAIL_BLOCK`, and matching backchannel log entries.

If a test stalls, do not help. Record where it stopped and count it as a fail. The target is zero unnecessary interventions, against eight on the morning of January 2.

Correct command syntax in B and C shows that the shared lesson loaded. It does not show independent memory retention. In Test A, the selfie details are the strongest memory evidence, because Agent Basics also teaches the correct syntax.

### Not covered until later

- The patch lessons and direct closure to the original requester, until the next real build.
- Happy's class with Teacher, which is not rerun.
- The two Raptor repairs: unclosed commands, then sender identity with full attachment paths. Neither is authorized yet.
