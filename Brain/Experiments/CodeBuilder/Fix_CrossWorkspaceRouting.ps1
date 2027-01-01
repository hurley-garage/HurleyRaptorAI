param(
    [string]$RootDir = 'C:/hurley-garage/HurleyRaptorAI-net10'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Read-FilePreservingEncoding {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not [System.IO.File]::Exists($Path)) {
        throw "Required file not found: $Path"
    }

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $bomLength = 0
    $bom = New-Object byte[] 0
    $encoding = New-Object System.Text.UTF8Encoding($false, $true)
    $encodingName = 'UTF-8 (no BOM)'

    if ($bytes.Length -ge 4 -and $bytes[0] -eq 0x00 -and $bytes[1] -eq 0x00 -and $bytes[2] -eq 0xFE -and $bytes[3] -eq 0xFF) {
        $bomLength = 4
        $bom = [byte[]]$bytes[0..3]
        $encoding = New-Object System.Text.UTF32Encoding($true, $true, $true)
        $encodingName = 'UTF-32 BE'
    } elseif ($bytes.Length -ge 4 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE -and $bytes[2] -eq 0x00 -and $bytes[3] -eq 0x00) {
        $bomLength = 4
        $bom = [byte[]]$bytes[0..3]
        $encoding = New-Object System.Text.UTF32Encoding($false, $true, $true)
        $encodingName = 'UTF-32 LE'
    } elseif ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        $bomLength = 3
        $bom = [byte[]]$bytes[0..2]
        $encoding = New-Object System.Text.UTF8Encoding($false, $true)
        $encodingName = 'UTF-8 (with BOM)'
    } elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) {
        $bomLength = 2
        $bom = [byte[]]$bytes[0..1]
        $encoding = New-Object System.Text.UnicodeEncoding($true, $true, $true)
        $encodingName = 'UTF-16 BE'
    } elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
        $bomLength = 2
        $bom = [byte[]]$bytes[0..1]
        $encoding = New-Object System.Text.UnicodeEncoding($false, $true, $true)
        $encodingName = 'UTF-16 LE'
    }

    $text = $encoding.GetString($bytes, $bomLength, $bytes.Length - $bomLength)

    return [pscustomobject]@{
        Path          = $Path
        OriginalBytes = $bytes
        BomBytes      = $bom
        Encoding      = $encoding
        EncodingName  = $encodingName
        Text          = $text
    }
}

function ConvertTo-FileBytes {
    param(
        [Parameter(Mandatory = $true)]$FileInfo,
        [Parameter(Mandatory = $true)][string]$Text
    )

    $bodyBytes = $FileInfo.Encoding.GetBytes($Text)
    $outBytes = New-Object byte[] ($FileInfo.BomBytes.Length + $bodyBytes.Length)
    if ($FileInfo.BomBytes.Length -gt 0) {
        [System.Buffer]::BlockCopy($FileInfo.BomBytes, 0, $outBytes, 0, $FileInfo.BomBytes.Length)
    }
    if ($bodyBytes.Length -gt 0) {
        [System.Buffer]::BlockCopy($bodyBytes, 0, $outBytes, $FileInfo.BomBytes.Length, $bodyBytes.Length)
    }
    return ,$outBytes
}

function Get-UniqueLineBlockMatch {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string[]]$ExpectedLines,
        [Parameter(Mandatory = $true)][string]$Label
    )

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('(?m)^')
    for ($i = 0; $i -lt $ExpectedLines.Count; $i++) {
        [void]$sb.Append([regex]::Escape($ExpectedLines[$i]))
        [void]$sb.Append('(?<e')
        [void]$sb.Append($i)
        [void]$sb.Append('>\r?\n)')
    }

    $foundMatches = [regex]::Matches($Text, $sb.ToString())
    if ($foundMatches.Count -ne 1) {
        throw "Expected exactly 1 match for '$Label', found $($foundMatches.Count). No files were modified."
    }

    return $foundMatches[0]
}

function Apply-LineBlockEdit {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string[]]$ExpectedLines,
        [Parameter(Mandatory = $true)][scriptblock]$BuildReplacement,
        [Parameter(Mandatory = $true)][string]$Label
    )

    $m = Get-UniqueLineBlockMatch -Text $Text -ExpectedLines $ExpectedLines -Label $Label
    $eols = New-Object string[] $ExpectedLines.Count
    for ($i = 0; $i -lt $ExpectedLines.Count; $i++) {
        $eols[$i] = $m.Groups["e$i"].Value
    }

    $replacement = [string](& $BuildReplacement $eols)
    return $Text.Substring(0, $m.Index) + $replacement + $Text.Substring($m.Index + $m.Length)
}

function Assert-NotAlreadyPatched {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string[]]$Markers,
        [Parameter(Mandatory = $true)][string]$FileLabel
    )

    foreach ($marker in $Markers) {
        if ($Text.Contains($marker)) {
            throw "$FileLabel already contains '$marker'. Aborting without modifying any files."
        }
    }
}

$workspacePath = [System.IO.Path]::GetFullPath((Join-Path $RootDir 'Dashboard/ViewModels/WorkspaceViewModel.cs'))
$mainWindowPath = [System.IO.Path]::GetFullPath((Join-Path $RootDir 'Dashboard/ViewModels/MainWindowViewModel.cs'))

$wsFile = Read-FilePreservingEncoding -Path $workspacePath
$mwFile = Read-FilePreservingEncoding -Path $mainWindowPath

Write-Host "Loaded: $workspacePath [$($wsFile.EncodingName)]"
Write-Host "Loaded: $mainWindowPath [$($mwFile.EncodingName)]"

Assert-NotAlreadyPatched -Text $wsFile.Text -FileLabel 'WorkspaceViewModel.cs' -Markers @(
    '_crossWorkspaceAgentResolver',
    '_agentsSnapshot',
    'GetAgentsSnapshot()'
)

Assert-NotAlreadyPatched -Text $mwFile.Text -FileLabel 'MainWindowViewModel.cs' -Markers @(
    '_workspacesSnapshot',
    'ResolveUniqueAgentAcrossWorkspaces'
)

# --- Stage WorkspaceViewModel.cs edits in memory ---
$wsText = $wsFile.Text

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel fields' -ExpectedLines @(
    '    private AgentViewModel? _selectedAgent;'
    '    private readonly WorkspaceConfig _config;'
) -BuildReplacement {
    param($e)
    $nl = $e[1]
    return (
        '    private AgentViewModel? _selectedAgent;' + $e[0] +
        '    private readonly WorkspaceConfig _config;' + $e[1] +
        '    private readonly Func<string, AgentViewModel?>? _crossWorkspaceAgentResolver;' + $nl +
        '    private volatile AgentViewModel[] _agentsSnapshot = Array.Empty<AgentViewModel>();' + $nl +
        $nl +
        '    internal AgentViewModel[] GetAgentsSnapshot() => _agentsSnapshot;' + $nl
    )
}

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel constructor' -ExpectedLines @(
    '    public WorkspaceViewModel(WorkspaceConfig config)'
    '    {'
    '        _config = config;'
    '        WorkspaceTitle = config.Name;'
    '        LoadAgents(config.AgentNames);'
    '        WireBackchannelPeers();'
    '    }'
) -BuildReplacement {
    param($e)
    $nl = $e[0]
    return (
        '    public WorkspaceViewModel(' + $nl +
        '        WorkspaceConfig config,' + $nl +
        '        Func<string, AgentViewModel?>? crossWorkspaceAgentResolver = null)' + $e[0] +
        '    {' + $e[1] +
        '        _config = config;' + $e[2] +
        '        _crossWorkspaceAgentResolver = crossWorkspaceAgentResolver;' + $e[2] +
        '        WorkspaceTitle = config.Name;' + $e[3] +
        '        Agents.CollectionChanged += (_, _) => _agentsSnapshot = Agents.ToArray();' + $e[3] +
        '        LoadAgents(config.AgentNames);' + $e[4] +
        '        WireBackchannelPeers();' + $e[5] +
        '    }' + $e[6]
    )
}

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel WireBackchannelPeers broadcast' -ExpectedLines @(
    '                var t = selector.Trim();'
    ''
    '                if (t.Equals("all", StringComparison.OrdinalIgnoreCase) ||'
    '                    t.Equals("broadcast", StringComparison.OrdinalIgnoreCase))'
    '                {'
    '                    return Agents;'
    '                }'
) -BuildReplacement {
    param($e)
    return (
        '                var t = selector.Trim();' + $e[0] +
        '                var localAgents = _agentsSnapshot;' + $e[0] +
        $e[1] +
        '                if (t.Equals("all", StringComparison.OrdinalIgnoreCase) ||' + $e[2] +
        '                    t.Equals("broadcast", StringComparison.OrdinalIgnoreCase))' + $e[3] +
        '                {' + $e[4] +
        '                    return localAgents;' + $e[5] +
        '                }' + $e[6]
    )
}

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel WireBackchannelPeers roleMatch' -ExpectedLines @(
    '                    var roleMatch = Agents.FirstOrDefault(a =>'
) -BuildReplacement {
    param($e)
    return '                    var roleMatch = localAgents.FirstOrDefault(a =>' + $e[0]
}

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel WireBackchannelPeers local match' -ExpectedLines @(
    '                var match = Agents.FirstOrDefault(a =>'
) -BuildReplacement {
    param($e)
    return '                var match = localAgents.FirstOrDefault(a =>' + $e[0]
}

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel WireBackchannelPeers fallback' -ExpectedLines @(
    '                return match != null ? new[] { match } : Enumerable.Empty<AgentViewModel>();'
) -BuildReplacement {
    param($e)
    $nl = $e[0]
    return (
        '                if (match != null)' + $nl +
        '                    return new[] { match };' + $nl +
        $nl +
        '                // Cross-workspace fallback: exact, unique AgentName across loaded workspaces only' + $nl +
        '                var remoteMatch = _crossWorkspaceAgentResolver?.Invoke(t);' + $nl +
        '                return remoteMatch != null ? new[] { remoteMatch } : Enumerable.Empty<AgentViewModel>();' + $nl
    )
}

$wsText = Apply-LineBlockEdit -Text $wsText -Label 'WorkspaceViewModel Dispose' -ExpectedLines @(
    '    public void Dispose()'
    '    {'
    '        foreach (var agent in Agents)'
    '        {'
    '            agent.Dispose();'
    '        }'
    '        Agents.Clear();'
    '    }'
) -BuildReplacement {
    param($e)
    return (
        '    public void Dispose()' + $e[0] +
        '    {' + $e[1] +
        '        _agentsSnapshot = Array.Empty<AgentViewModel>();' + $e[2] +
        '        foreach (var agent in Agents)' + $e[2] +
        '        {' + $e[3] +
        '            agent.Dispose();' + $e[4] +
        '        }' + $e[5] +
        '        Agents.Clear();' + $e[6] +
        '    }' + $e[7]
    )
}

# --- Stage MainWindowViewModel.cs edits in memory ---
$mwText = $mwFile.Text

$mwText = Apply-LineBlockEdit -Text $mwText -Label 'MainWindowViewModel snapshot field' -ExpectedLines @(
    '    private WorkspaceViewModel? _selectedWorkspace;'
) -BuildReplacement {
    param($e)
    return (
        '    private WorkspaceViewModel? _selectedWorkspace;' + $e[0] +
        '    private volatile WorkspaceViewModel[] _workspacesSnapshot = Array.Empty<WorkspaceViewModel>();' + $e[0]
    )
}

$mwText = Apply-LineBlockEdit -Text $mwText -Label 'MainWindowViewModel constructor' -ExpectedLines @(
    '    public MainWindowViewModel()'
    '    {'
    '        InitializeWorkspaces();'
) -BuildReplacement {
    param($e)
    return (
        '    public MainWindowViewModel()' + $e[0] +
        '    {' + $e[1] +
        '        Workspaces.CollectionChanged += (_, _) => _workspacesSnapshot = Workspaces.ToArray();' + $e[2] +
        '        InitializeWorkspaces();' + $e[2]
    )
}

$mwText = Apply-LineBlockEdit -Text $mwText -Label 'MainWindowViewModel InitializeWorkspaces creation site' -ExpectedLines @(
    '            Workspaces.Add(new WorkspaceViewModel(config));'
) -BuildReplacement {
    param($e)
    return '            Workspaces.Add(new WorkspaceViewModel(config, ResolveUniqueAgentAcrossWorkspaces));' + $e[0]
}

$mwText = Apply-LineBlockEdit -Text $mwText -Label 'MainWindowViewModel AddWorkspace creation site' -ExpectedLines @(
    '        var vm = new WorkspaceViewModel(config);'
) -BuildReplacement {
    param($e)
    return '        var vm = new WorkspaceViewModel(config, ResolveUniqueAgentAcrossWorkspaces);' + $e[0]
}

$mwText = Apply-LineBlockEdit -Text $mwText -Label 'MainWindowViewModel insert resolver method' -ExpectedLines @(
    '    private void OnPropertyChanged([CallerMemberName] string? prop = null)'
) -BuildReplacement {
    param($e)
    $nl = $e[0]
    return (
        '    private AgentViewModel? ResolveUniqueAgentAcrossWorkspaces(string agentName)' + $nl +
        '    {' + $nl +
        '        AgentViewModel? found = null;' + $nl +
        $nl +
        '        foreach (var workspace in _workspacesSnapshot)' + $nl +
        '        {' + $nl +
        '            foreach (var agent in workspace.GetAgentsSnapshot())' + $nl +
        '            {' + $nl +
        '                if (agent.AgentName.Equals(agentName, StringComparison.OrdinalIgnoreCase))' + $nl +
        '                {' + $nl +
        '                    if (found != null && !ReferenceEquals(found, agent))' + $nl +
        '                        return null;' + $nl +
        $nl +
        '                    found = agent;' + $nl +
        '                }' + $nl +
        '            }' + $nl +
        '        }' + $nl +
        $nl +
        '        return found;' + $nl +
        '    }' + $nl +
        $nl +
        '    private void OnPropertyChanged([CallerMemberName] string? prop = null)' + $e[0]
    )
}

$mwText = Apply-LineBlockEdit -Text $mwText -Label 'MainWindowViewModel Dispose' -ExpectedLines @(
    '    public void Dispose()'
    '    {'
    '        _bootCts?.Cancel();'
    '        _bootCts?.Dispose();'
    '        _bootCts = null;'
    ''
    '        foreach (var ws in Workspaces)'
) -BuildReplacement {
    param($e)
    return (
        '    public void Dispose()' + $e[0] +
        '    {' + $e[1] +
        '        _bootCts?.Cancel();' + $e[2] +
        '        _bootCts?.Dispose();' + $e[3] +
        '        _bootCts = null;' + $e[4] +
        $e[5] +
        '        _workspacesSnapshot = Array.Empty<WorkspaceViewModel>();' + $e[6] +
        '        foreach (var ws in Workspaces)' + $e[6]
    )
}

# --- Encode both outputs before writing anything ---
$wsOutBytes = ConvertTo-FileBytes -FileInfo $wsFile -Text $wsText
$mwOutBytes = ConvertTo-FileBytes -FileInfo $mwFile -Text $mwText

# --- Write both files with rollback if the second write fails ---
$wsWritten = $false
try {
    [System.IO.File]::WriteAllBytes($wsFile.Path, $wsOutBytes)
    $wsWritten = $true
    [System.IO.File]::WriteAllBytes($mwFile.Path, $mwOutBytes)
} catch {
    if ($wsWritten) {
        try {
            [System.IO.File]::WriteAllBytes($wsFile.Path, $wsFile.OriginalBytes)
        } catch {
            Write-Warning "Rollback of $($wsFile.Path) failed: $($_.Exception.Message)"
        }
    }
    throw
}

Write-Host 'PATCH APPLIED SUCCESSFULLY.'
Write-Host "  Updated: $($wsFile.Path) [$($wsFile.EncodingName)]"
Write-Host "  Updated: $($mwFile.Path) [$($mwFile.EncodingName)]"
Write-Host 'Next step: build Dashboard and test Happy -> TARS7 cross-workspace routing.'
