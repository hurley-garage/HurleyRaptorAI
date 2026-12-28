# Raptor Operator Cheat Sheet

Quick reference for the supervised Windows development and evidence workflow. Run repository commands from the repository root.

## Prerequisites

- Git
- .NET 10 SDK
- Windows PowerShell

Verify installations:

```powershell
git --version
dotnet --list-sdks
```

## Open PowerShell

From Command Prompt, if needed:

```cmd
cmd.exe /k powershell.exe -NoExit -ExecutionPolicy Bypass
```

The execution-policy bypass applies only to that PowerShell session. Use it only with trusted scripts.

## Navigate to Raptor

Adjust the path to match your local clone:

```powershell
Set-Location "C:\hurley-garage\HurleyRaptorAI-net10"
```

## Unblock trusted downloaded files

Only run this in a directory whose contents you trust.

```powershell
Get-ChildItem -LiteralPath . -Recurse -File -Force | Unblock-File
```

## Check Git repository

```powershell
git status -sb
git log -1 --oneline
git --no-pager diff --stat
```

## Build Raptor

```powershell
dotnet build Dashboard/Dashboard.csproj
```

## Refresh evidence whenever needed

Raptor can remain running. Wait for agent activity to settle, then run:

```powershell
.\RefreshRaptorEvidence.ps1
```

Working evidence packages are in `Dashboard/Agentlogs/`:

- `LPFastFix_agentlogs.zip`
- `HurleyRaptorAISDLC_agentlogs.zip`

The utility incrementally captures current workspace logs, authoritative queue and status files, and relevant current-cycle run artifacts. It does not clear logs or reset agents. Refresh before sending evidence for review.

## Reset Raptor for the next task

1. Close Raptor normally and ensure all log writers are stopped.
2. Refresh final evidence:

   ```powershell
   .\RefreshRaptorEvidence.ps1
   ```

3. Preview reset:

   ```powershell
   .\ResetRaptorCleanRun.ps1
   ```

4. If preview passes, perform the verified offline reset:

   ```powershell
   .\ResetRaptorCleanRun.ps1 -Apply -OfflineAcknowledged
   ```

5. Confirm success, then restart Raptor.

The reset creates timestamped, verified archives and a reset receipt in each active workspace's run folder. It clears live logs only after archive verification. Working ZIPs and existing supporting artifacts are preserved. If an operation fails, keep Raptor closed and review the receipt and remaining files before retrying.

## Review staged Git changes

```powershell
git --no-pager diff --cached --name-status
git -c core.whitespace=-blank-at-eol --no-pager diff --cached --check
```

Commit only the intended changes and reviewed receipts. Preserve broadly, promote selectively.
