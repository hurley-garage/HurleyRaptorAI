& {
    $ErrorActionPreference = 'Stop'

    $archives = @(
        "Dashboard/Agentlogs/LPFastFix_agentlogs.zip"
        "Dashboard/Agentlogs/HurleyRaptorAISDLC_agentlogs.zip"
    )

    $archives += @(git ls-files --others --exclude-standard -- `
        Brain/LPFastFix_Pipeline/runs/fastfix_live_001 `
        Brain/HurleyRaptorAISDLC_Pipeline/runs/sdlc_live_001 |
        Where-Object { $_ -like '*.zip' })

    $archives = $archives | Sort-Object -Unique

    $source = Get-Content .\ScanRaptorSecurity.ps1 -Raw
    $start = $source.IndexOf("if (`$Mode -eq 'Working') {")
    $end = $source.IndexOf('$security = @(')

    if ($start -lt 0 -or $end -le $start) {
        throw "Unexpected scanner structure. Stopped."
    }

    $archiveScan = @'
Add-Type -AssemblyName System.IO.Compression.FileSystem

foreach ($archive in $archives) {
    Write-Host "Scanning archive: $archive"

    $zip = [IO.Compression.ZipFile]::OpenRead(
        (Get-Item -LiteralPath $archive).FullName
    )

    try {
        foreach ($entry in $zip.Entries) {
            if (!$entry.Name) { continue }

            $location = "${archive}::$($entry.FullName)"

            if ($entry.Length -gt $maxBytes) {
                Add-Skip $location 'Archive' 'Large' ''
                continue
            }

            $stream = $entry.Open()
            $memory = [IO.MemoryStream]::new()

            try {
                $stream.CopyTo($memory)
                Scan-Bytes ($memory.ToArray()) $location 'Archive' ''
            }
            finally {
                $stream.Dispose()
                $memory.Dispose()
            }
        }
    }
    finally {
        $zip.Dispose()
    }
}
'@

    $scan = $source.Substring(0, $start) +
        "`n" + $archiveScan + "`n" +
        $source.Substring($end)

    & ([scriptblock]::Create($scan))
}