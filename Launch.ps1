$ErrorActionPreference = 'Stop'
try {
    $required275=@(
        'CareerUI.dll',
        'AwardIcons.png',
        'Card.ps1',
        'Games.ps1',
        'player-games.zip',
        'game-logs.zip',
        'CardHeading.ps1',
        'DataFolder.ps1',
        'Retrosheet-credit.txt',
        'award-voting.zip',
        'bio-extras.json',
        'bio-notes.zip',
        'career-teams.zip',
        'championship-clubs.json',
        'field-extras.json',
        'historical-aliases.json',
        'history.zip',
        'startup.zip',
        'honors.zip',
        'league-ranks.zip',
        'league-rates.json',
        'league-titles.json',
        'milestones.zip',
        'percentiles.zip',
        'player-links.json',
        'postseason.zip',
        'profiles.zip',
        'rank-summaries.zip',
        'season-highlights.zip',
        'team-context.json',
        'teams.json',
        'transactions.zip',
        'two-way-seasons.json',
        'uniforms.json',
        'war-hints.json',
        'weighted-rates.json',
        'world-series.json'
    )
    $bad275=@(foreach ($file275 in $required275) {
        $folder275=if ($file275 -match '[.](zip|json|png)$') { Join-Path $PSScriptRoot '../Data' } else { $PSScriptRoot }
        $path275=Join-Path $folder275 $file275
        if (![IO.File]::Exists($path275) -or [IO.FileInfo]::new($path275).Length -eq 0) { $file275 }
    })
    if ($bad275.Count) {
        throw ("Missing or empty files in 2.10.12.6 - " + ($bad275 -join ', ') + ". Extract the full ZIP into a new folder and run Check Installation.cmd.")
    }
    & (Join-Path $PSScriptRoot 'Card.ps1')
} catch {
    $failure = $_
    try {
        $directory = Join-Path $env:LOCALAPPDATA 'APC Career Card'
        [void][IO.Directory]::CreateDirectory($directory)
        $entry = "{0:u}  {1}
{2}
{3}
" -f [DateTime]::UtcNow,$failure.Exception.Message,$failure.InvocationInfo.PositionMessage,$failure.ScriptStackTrace
        [IO.File]::AppendAllText((Join-Path $directory 'startup.log'),$entry,[Text.Encoding]::Unicode)
    } catch {
        Add-Type -AssemblyName System.Windows.Forms
        [void][Windows.Forms.MessageBox]::Show($failure.Exception.Message, 'APC Career Card')
    }
    exit 1
}
exit 0
