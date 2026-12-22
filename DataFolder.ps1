# APC Baseball 2026/2027 setup uses a 150-byte ANSI active-season field.
function Read-ApcSeason([string]$DataRoot) {
    if (!$DataRoot) { throw 'Choose the APC data folder in Settings.' }
    $setupPath = [IO.Path]::Combine($DataRoot,'BaseballSetup.dat')
    try { $bytes = [IO.File]::ReadAllBytes($setupPath) }
    catch { throw "Cannot read BaseballSetup.dat in $DataRoot. Check Settings > Locate APC Data Folder." }
    if ($bytes.Length -lt 17017) { throw 'Incomplete BaseballSetup.dat. Open a season in APC and try again.' }
    $season = [Text.Encoding]::Default.GetString($bytes,16867,150).Split([char]0)[0].Trim().Trim('"')
    if (!$season) { throw 'Open a season in APC first.' }
    if ([IO.Path]::IsPathRooted($season)) {
        if ($season -notmatch '^(?:[A-Za-z]:[\\/]|\\\\[^\\]+\\[^\\]+)') { throw 'Invalid season path. Reopen your league in APC.' }
    } else {
        $season = [IO.Path]::Combine($DataRoot,$season)
    }
    $season = [IO.Path]::GetFullPath($season)
    $roster = [IO.FileInfo]::new([IO.Path]::Combine($season,'BBPLAYER'))
    if (!$roster.Exists -or !$roster.Length -or ($roster.Length % 1200)) {
        throw "Missing or incomplete BBPLAYER in $season. Reopen the league or check Settings > Locate APC Data Folder."
    }
    return $season
}

function Find-ApcRoots([string[]]$Candidates) {
    foreach ($candidate in ($Candidates | Select-Object -Unique)) {
        try { [void](Read-ApcSeason $candidate) } catch { continue }
        $candidate
    }
}

function Get-ApcCandidates {
    'C:\dksports-data\baseball'
    foreach ($drive in [IO.DriveInfo]::GetDrives()) {
        try {
            if ($drive.DriveType -in 'Fixed','Removable' -and $drive.IsReady) {
                foreach ($suffix in 'dksports-data\baseball','baseball','') {
                    [IO.Path]::Combine($drive.Name,$suffix)
                }
            }
        } catch { continue }
    }
    foreach ($parent in @([Environment]::GetFolderPath('MyDocuments'),$env:USERPROFILE,$env:PUBLIC,$env:ProgramData)) {
        if ($parent) { [IO.Path]::Combine($parent,'dksports-data\baseball') }
    }
}

function Set-ApcRoot([string]$NewRoot) {
    $script:apcRoot = $NewRoot
    $script:identity = ''
    $script:lastKey = ''
    $script:recordStamp = ''
    $script:verifiedReplay = $null
    $script:projectionKey = $null
    $script:projectionNotes1932 = @{}
    $script:seasonByRecord = @{}
    $script:placedCard = ''
    $script:jerseyKey = $null
    $script:peekSelection = ''
    $script:peekToken = ''
    $script:peekEvidence = @{}
}

function Select-ApcFolder([string]$Why) {
    $picker = [Windows.Forms.FolderBrowserDialog]::new()
    try {
        $picker.ShowNewFolderButton = $false
        $picker.Description = "$Why Select the folder containing BaseballSetup.dat. Open your league in APC first."
        if ($script:apcRoot) { $picker.SelectedPath = $script:apcRoot }
        while ($picker.ShowDialog($form) -eq 'OK') {
            $chosen = $picker.SelectedPath
            try { [void](Read-ApcSeason $chosen) }
            catch {
                [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Check APC folder')
                continue
            }
            try {
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($script:apcPref))
                [IO.File]::WriteAllText($script:apcPref,$chosen)
            } catch {
                [void][Windows.Forms.MessageBox]::Show($form,'Using this folder for this session only. Could not save the preference.','APC data folder')
            }
            Set-ApcRoot $chosen
            return
        }
    } finally { $picker.Dispose() }
}

function Initialize-ApcFolder([switch]$Quiet) {
    $saved = ''
    try { $saved = [IO.File]::ReadAllText($script:apcPref).Trim() } catch {}
    if ($saved -and $saved -match '^(?:[A-Za-z]:[\\/]|\\\\)' -and $saved.IndexOfAny([IO.Path]::GetInvalidPathChars()) -lt 0) {
        try { [void](Read-ApcSeason $saved); Set-ApcRoot $saved; return } catch {}
    }
    if ($Quiet -and $saved) { return }
    $found = @(Find-ApcRoots (Get-ApcCandidates))
    if ($found.Count -eq 1 -and !$saved) { Set-ApcRoot $found[0]; return }
    if ($Quiet) { return }
    $reason = if ($saved) { 'Saved folder unavailable.' } elseif ($found.Count) { 'Multiple installations found.' } else { 'No active season found.' }
    Select-ApcFolder $reason
}

function Edit-ApcFolder([bool]$Automatic) {
    $timer.Stop()
    try {
        if ($Automatic) {
            [IO.File]::Delete($script:apcPref)
            $script:folderPrompted = $true
            Set-ApcRoot ''
            Initialize-ApcFolder
        } else { Select-ApcFolder 'Choose APC data.' }
        Update-Card
    } catch { Clear-Card $_.Exception.Message }
    finally { $timer.Start() }
}
