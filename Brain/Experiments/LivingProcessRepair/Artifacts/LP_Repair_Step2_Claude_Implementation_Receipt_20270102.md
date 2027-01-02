# Receipt: Living Process Repair, Step 2 (command parser)

January 2, 2027, Eastern. Builder: Claude. Reviewers: ChatGPT and Gemini, both ACCEPT on R02. Implementation authorized by Charlie.

**Status: APPLIED. WINDOWS BUILD AND BOTH REGRESSION HARNESSES NOT RUN YET. NOT LIVE TESTED.**

## Changed files

Repository: `C:\hurley-garage\HurleyRaptorAI-net10`. The wording of both files was taken directly from `LP_Repair_Step2_Claude_Parser_Proposal_R02_20270102.md`.

| File | Change | SHA-256 after |
|---|---|---|
| `Dashboard/Engines/AgentResponseProtocolHandler.cs` | 32 lines added, 1 replaced. CRLF kept | `732e6c2ae6e1eaad245093eeff7f848487fd82881e2212e7b332c1e0ad0cc3bc` |
| `Brain/LPFastFix_Pipeline/runs/fastfix_live_001/LP_Repair_Step2_ParserRegression.cs` | New, 32 cases | `4bc4f0974495b60f4b26a9c4ee5703ab15941d7cc73fe20ff046804bf9d8a59b` |

## Backup

`G:\My Drive\RaptorCollaboration\Downloads\LP_Repair_Step2_Backup_20270102\AgentResponseProtocolHandler.cs.20270102.bak`

SHA-256 `8d276f07bbe542cbfcaec44373573dabb973b5523880a35e4a2292ae9333a04b`, the same as the approved baseline. It was read back before the change was made. To undo, copy it over the parser file, delete the new regression file and rebuild.

## Verified on the C: drive

- Before the change, the parser file matched the approved baseline hash.
- Both files were read back after writing and match the approved R02 content.
- Unchanged by this step: the historical `Q-036` harness, `Teacher.json`, `Pet.json`, and the three Step 1 lessons.
- No Git command was run. Nothing else was written to the repository.

## Test results

| Check | Where | Result |
|---|---|---|
| New regression, 32 cases | Linux, real parser file | 32 PASS, 0 FAIL |
| Historical `Q-036` harness, unmodified | Linux, real parser file | 22 PASS, 1 expected FAIL |
| Replay of 2,559 logged replies | Linux, real parser file | 1,205 of 1,205 working actions identical |
| Dashboard build | **Windows** | **NOT RUN** |
| New regression, 32 cases | **Windows build** | **NOT RUN** |
| Historical `Q-036` harness | **Windows build** | **NOT RUN** |
| Live Test A and one normal peer message | **Raptor** | **NOT RUN** |

The Linux runs used stand-ins for the Windows screen classes. They do not replace the Windows build.

**Why Windows was not run:** Claude can write files on the PC but cannot type commands into a terminal there. Charlie needs to run the block below once. Claude will then read the saved results and update this receipt.

## Windows run

Close Raptor first. Otherwise the build cannot replace its files. Paste this into PowerShell:

```powershell
cd C:\hurley-garage\HurleyRaptorAI-net10
& {
  Get-Date
  dotnet build .\Dashboard\Dashboard.csproj
  "BUILD EXIT: $LASTEXITCODE"
  if ($LASTEXITCODE -eq 0) {
    Get-FileHash .\Dashboard\Engines\AgentResponseProtocolHandler.cs, .\Dashboard\bin\Debug\net10.0-windows\Dashboard.dll | Format-List
    "=== STEP 2 REGRESSION"
    dotnet run .\Brain\LPFastFix_Pipeline\runs\fastfix_live_001\LP_Repair_Step2_ParserRegression.cs
    "=== HISTORICAL Q-036"
    dotnet run --property:PublishAot=false .\Brain\LPFastFix_Pipeline\runs\fastfix_live_001\Q-036_ConversationBoundaryHarness.cs
  }
} 2>&1 | Tee-Object "G:\My Drive\RaptorCollaboration\Downloads\LP_Repair_Step2_Windows_Results_20270102.txt"
```

Pass: `BUILD EXIT: 0`, then `32 PASS, 0 FAIL`, then 22 PASS and exactly one FAIL, "unmatched and missing close nonactionable". Any other FAIL stops the work.

## Still separate

Sender identity, full attachment paths and peer reply context are not part of this change. Tests B and C should still be expected to fail. The pinned items in R02 and all eleven original discoveries remain in scope.
