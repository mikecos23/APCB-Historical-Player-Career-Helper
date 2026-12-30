$ErrorActionPreference='Stop'
if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') {
    throw 'Windows restricts scripts on this PC. Leave protection on. See Security and Privacy.txt.'
}
if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
    throw 'Use Check Installation.cmd in Windows File Explorer. This helper needs Windows PowerShell 5.1.'
}
Write-Output 'Windows PowerShell and language mode checks passed.'
$files=@{
    '../APCB Career Helper.exe'='86d9bb54018bef72c88216504117cc600d4eed45e88006c0d01cb4a9f226da45'
    'Association-review.csv'='7a5da14648577bd68e163750b16c117689b858908a6e9d813689177e74633e1f'
    'Card.ps1'='d03774db0d8147dbf2ba4d40bd50c78716bb0fb69232f9935cd5a9409216d177'
    'CardHeading.ps1'='5aa3ec2def476940b017f1ee253efbde30d483c1e203941dca85a4af4d81b1c9'
    'CareerUI.dll'='81128b7cca37a6a47c350e4df182aa66fc9ec765de398f758c8d144afa439ab8'
    'Championship-evidence.csv'='d2b5582fed2d57b5785b9515622d6f435ec7544698af30f0e6f8ed701eab96d1'
    'Check Installation.cmd'='22cd2c8228846c0ca77ab710d8b970adfea2f275eac0c63b9bcb6239599180ac'
    'Check Installation.vbs'='4aabe7d59168d23dccfcc702eaa21caeb2b4e1e8a7b61e66d5d4dc1417e0b9aa'
    'Coverage.csv'='bb9f105d56bef9f1e2e973141439159779adcea28dbc48faabbaa148cb6d3c1f'
    'Data-sources-254.txt'='6f1b262838d7bd1bc03e0dc7fcd5a50334320ff780bc1679f926c3a09c07e36c'
    'DataFolder.ps1'='dea39d5713df55b962e415a6ea4438f5e891cdb2fedf731e42a1890a250a6765'
    'Games.ps1'='909fe5fa6e07cdfc9946c5810bba1b69afd66140d4bbc2caf177b35b4472770d'
    'Launch.ps1'='742f19999d155a70ef7fa47d59e15d5f3085750c62444b243a9508253f4690e2'
    'Launcher.cs'='18877ad7fe794fee926ccf6818cb7ec99f3296cb86b5316a566429e28af811d1'
    'Nickname-sources.txt'='bc4281d0fd50fcb1240256968fe03b646db15306475dbe23a39a2202d7b848d2'
    'Read Me.txt'='e6858efd3e1067cf8ca6dcfe54f4b7ae97124ce025cc21956223250704173aed'
    'Release Notes.txt'='90015ef2a8d4a845b2de2e5ec9966c45c8cd6d2b9ceaf57c709381f9d058b45a'
    'Retrosheet-credit.txt'='276545b5039439c06b82ee92064884900b779a9bd04e8be3d4001e49660c91fe'
    'Security and Privacy.txt'='6e6fe27ca96ee9ab4b34ac65e466cd3ca78e7deddb1bef0be0be6d5b884ea2d4'
    'Start Career Card.vbs'='67ca9d1648e781cd1e565a6133d431ea7d799b5349c44d00289ede11c6828b0e'
    'Start.cmd'='f674073aeeaf5296bbdb126ba9a3af478520549c48aaa064bc637f829b974e7b'
    'Test-DataFolder.ps1'='b504d802d9b1fac3dbc83ea38dc30bafe64a32a7ed3c6e075653109a75db16fe'
    'Test-Stability.ps1'='d17bb9860f8ba023d90cc3594068189e8f9d66e8f8751504ca89011a6e7ba7e2'
    'Uniform-sources.txt'='2150dcf68c9c21b0fe3899fb93207296c7b3d45b21e276d27dcdf116ef3b860a'
    'WAR-audit.txt'='6b99ce9b3fc980cccbdaff4ecc2c7b06e2ebbd8eb01209dec9786e885713b94f'
    'WAR-coverage.csv'='2f8e2d788b2e57402287f3848778f2e835c961e7bbb4907849aec6d3377670a5'
    'WAR-review.csv'='801b42b951b040ee9f85ed074ab483d4efe0759b977ef04745e3af91f717822e'
    'WindowOnly.ps1'='6bf43f4e0026b8633b3e815e3bb1875cb29bccf5fdcbee5ddc6ad2786f320fbd'
    '../Data/AwardIcons.png'='02f5dd5688aee46b78fd1753cc30c1b1b2e7138c892cc516f7edaa9d99dc9a77'
    '../Data/Trophies.png'='ef7b3bee825911a853b397cd380489ee7eb600240c734c03c6d3809acf93809d'
    '../Data/award-voting.zip'='f7c04cce1089514a07e3280c47a6965656c262c1f6782ce56744231d5cf5521d'
    '../Data/bio-extras.json'='286673783950713ac22db089eb5271a3823b2c3981d5eb441fdefa457573dd7e'
    '../Data/bio-notes.zip'='9d5ba0365de752d3e462104dacf4f3e85278c0ce40faae80978d77b6036f6ea9'
    '../Data/career-teams.zip'='d752de13b3fa852be8955d59064681553551a2993d38511ed743901d53ef7ef2'
    '../Data/championship-clubs.json'='ad776ae6fc0517c532732b7035f3854a95a451c8e9d0636e35013ae507b08dc1'
    '../Data/field-extras.json'='401c40b74de86e8bc4e2115fe21041934733587f9574f2c12fa76572c0205308'
    '../Data/game-logs.zip'='e4577889d4e5ca9ff6fa1ce4ad5a2a333a71fff4e675ae526b5a8772529ea69a'
    '../Data/historical-aliases.json'='1d898ac39e6813ef32f76c673519db1d3a94f127c0289ba96f5b9a43e3ab094b'
    '../Data/history.zip'='f4372cae7c10b00a6d5c1e40237b094dcb0c849ccc815afd085f42460d45f686'
    '../Data/honors.zip'='5d8610af5cedad2d0e3a6bf0e16443e1a4d1ae177e0e950f16dc5c3eed5a1479'
    '../Data/league-ranks.zip'='7c9f06627406fcd0e721906f98e7cfd5fad8a90c080ab43ea11c056601da6b36'
    '../Data/league-rates.json'='065d7b5b624a5a37251ff9f67a45a54c4d629a00de3db6badcf389248cc7d639'
    '../Data/league-titles.json'='b2b41fecc0f50d7800345ad50578add1810eb63785b9357de27f9bac9cc5f320'
    '../Data/milestones.zip'='91a102c7c52d6fa149ade766d5cca4d13c31ff2233eb5eb2f3453fca0d6fd62b'
    '../Data/nicknames.json'='4d16fc33cddba05a50d4fe654b830323a94b220b4cfb99525b1d3480b6bec615'
    '../Data/percentiles.zip'='736dbde8c8b2ae5404a039255ad5485198479ab208ecdc6a998e69b663d97b7e'
    '../Data/player-games.zip'='c8b70fff5ae7b480e8c01225d52786c8a5b66e4ac3f8f7aacd990bba803804d0'
    '../Data/player-links.json'='ebefd18ae8fd774da65c18b7a1075d2cd005456ffcffa03e430be452bb8a8e7d'
    '../Data/postseason.zip'='479291d30b388c05ffde5156146e2cd1b8bb1a040e6ff7034e336d05f09ccb93'
    '../Data/profiles.zip'='642558fd30db66c811c123f2cac73690a4bb401e604f48333b1aa53aa17517eb'
    '../Data/rank-summaries.zip'='a4dc3e46f7bdc07840438490ca610d2d6d6ae88d408b868fd6b8e241e525cca7'
    '../Data/season-highlights.zip'='e818490abc053dcd03506e4214234dadbc69e23f882897d1ba062c85c2b4d489'
    '../Data/season-stories.zip'='823fe593d3820d97c0a5acf0c39054970cc5adab232fa3d10c519ad9a1c33fe7'
    '../Data/startup.zip'='6a7aeef43ab88796c016fe537897cda9770b87ab95d2650be34b79bef3b89f1f'
    '../Data/team-context.json'='278ea7ec5868153850ead590d57fa4fc4e998cf45905f671aaebc727f28c7427'
    '../Data/team-themes.json'='3548321809c693646919f8450204474f9511d4316089e0ddd6bd0a9bb7fd1735'
    '../Data/teams.json'='11d3a3cf91ba8093dc23a73a57ae0ce22c36d6a7c51a2e0e921fc3f7091ea3a5'
    '../Data/transactions.zip'='1da3e59e8cac5c2f73305c9cd10eb3b9c599a0065c4c7f9be2b6840c92acd2f8'
    '../Data/two-way-seasons.json'='db7b99cee7917edf82c9d51918737136ff393545a0b29e4ce534575eaf3feb9c'
    '../Data/uniforms.json'='db3b57b127d232ed0273c0af8b1c07864b459647e69ba7e497e2f70b40a0756b'
    '../Data/war-hints.json'='10f4464b43fd0cc70a2a0b66ce4e4f7ce199e789bd2d433d99bce337f65a765c'
    '../Data/weighted-rates.json'='55b629d00fef3a09b33ac78106f40f9e887c1577e21b55fd10e06899af2fbd95'
    '../Data/world-series.json'='78bd69b374cb9059ae681a5336ceedd1aa2fec9fc10e8023866de6c6ac5e4afa'
    '../Getting Started.txt'='558cc6c6273b7d7b1a5ea13c68e21a50797ed3790b009baf14ef1e070fcf8f7c'
}
$failed=0
foreach ($n in ($files.Keys | Sort-Object)) {
    try {
        $path=Join-Path $PSScriptRoot $n
        if (![IO.File]::Exists($path)) { throw 'Missing file. Extract the complete package.' }
        if ([IO.FileInfo]::new($path).Length -eq 0) { throw 'Empty file. Extract the complete package.' }
        if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $files[$n]) {
            throw 'Checksum differs. Check for files from another version.'
        }
    } catch {
        Write-Warning ("{0} - {1}" -f $n,$_.Exception.Message)
        $failed++
    }
}
if ($failed) { throw "$failed files failed. Extract a fresh copy of 2.10.12.6 into a separate folder." }
Write-Output "APCB Historical Player Career Helper 2.10.12.6 - all $($files.Count) checked files match."


# Parse the packaged PowerShell files without starting the helper.
foreach ($psFile in Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File) {
    $tokens=$null
    $errors=$null
    $tree=[System.Management.Automation.Language.Parser]::ParseFile($psFile.FullName,[ref]$tokens,[ref]$errors)
    if ($errors.Count) { throw "$($psFile.Name) failed parsing at line $($errors[0].Extent.StartLineNumber), column $($errors[0].Extent.StartColumnNumber). $($errors[0].Message)" }
    if ($psFile.Name -eq 'Card.ps1') { $cardTree=$tree }
}
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem,System.Web.Extensions,System.Windows.Forms,System.Drawing,UIAutomationClient
    if (!('APCBDesktopCheck21010' -as [type])) {
        Add-Type -TypeDefinition 'public static class APCBDesktopCheck21010 { public const int Version = 1; }'
    }
    Write-Output 'Desktop libraries and local C# compilation passed.'
} catch {
    throw ('Windows could not load the desktop components or compile the helper. See Security and Privacy.txt. ' + $_.Exception.Message)
}
$ocrReady21010=$false
try {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $ocrReady21010=$null -ne [Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]::TryCreateFromUserProfileLanguages()
} catch { $ocrReady21010=$false }
if ($ocrReady21010) { Write-Output 'Windows text recognition available.' }
else { Write-Warning 'Windows text recognition unavailable. Player detection or live stats may be limited. See Security and Privacy.txt.' }

foreach ($fn in 'Format-Date210','Join-Names210','Format-Move210') {
    $node=$cardTree.Find({ param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn },$false)
    if (!$node) { throw "Missing $fn" }
    . ([scriptblock]::Create($node.Extent.Text))
}
$archive=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/transactions.zip'))
try {
    $serializer=[Web.Script.Serialization.JavaScriptSerializer]::new()
    foreach ($pid211 in 'nettlgr01','aceveju01') {
        $reader=[IO.StreamReader]::new($archive.GetEntry($pid211).Open())
        try { $moves=$serializer.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
        $seen=0
        foreach ($move in $moves) {
            if ($pid211 -eq 'nettlgr01' -and $move[0] -le 1986) {
                $seen++
                $text211=Format-Move210 $move 1986
                if ($move[1] -eq '1984-03-30' -and $text211 -notlike '*April 26, 1984*Darin Cloninger*') { throw 'Delayed trade test failed' }
                if ($move[1] -eq '1972-11-27' -and $text211 -notlike '*Jerry Moses*New York Yankees for John Ellis*Rusty Torres*') { throw 'Trade direction test failed' }
            }
            if ($pid211 -eq 'aceveju01' -and $move[1] -eq '1999-12-20') {
                $seen++
                if ((Format-Move210 $move 1999) -match 'Alfonzo|Parker' -or (Format-Move210 $move 2000) -notlike '*Alfonzo*Parker*') { throw 'Trade cutoff test failed' }
            }
        }
        if (($pid211 -eq 'nettlgr01' -and ($seen -ne 5 -or $moves.Length -ne 10)) -or ($pid211 -eq 'aceveju01' -and $seen -ne 1)) { throw "Unexpected archive count for $pid211" }
    }
    if ((Format-Date210 '1922-02') -ne 'February 1922') { throw 'Month test failed' }
} finally { $archive.Dispose() }
Write-Output 'PowerShell syntax and transaction examples passed.'

& (Join-Path $PSScriptRoot 'Test-DataFolder.ps1')

& (Join-Path $PSScriptRoot 'Test-Stability.ps1')

$readerNode=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Get-SeasonStory220'},$false)
. ([scriptblock]::Create($readerNode.Extent.Text))
$storyTest=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/season-stories.zip'))
try {
    $testParser=[Web.Script.Serialization.JavaScriptSerializer]::new()
    $testLines=@(Get-SeasonStory220 $storyTest $testParser 'mattido01' 1986)
    if ($testLines.Count -lt 3 -or $testLines[0] -notlike '*656*') { throw "Mattingly 1986: expected at least three stories with 656 hits in the first. Found $($testLines.Count) stories." }
    if (@(Get-SeasonStory220 $storyTest $testParser 'mattido01' 1981).Count) { throw 'Pre-debut story shown' }
    $testLines=@(Get-SeasonStory220 $storyTest $testParser 'pitch/clemero02' 1986)
    if ($testLines[0] -notlike '*won 24, eight more*') { throw 'Clemens story failed' }
    $testLines=@(Get-SeasonStory220 $storyTest $testParser 'kingmda01' 1977)
    if (($testLines -join ' ') -notlike '*97 hits*NYN*SDN*CAL*NYA*') { throw 'Split-season story failed' }
    if (@(Get-SeasonStory220 $storyTest $testParser 'missing-player' 1986).Count) { throw 'Story fallback failed' }
    foreach ($fn222 in 'Get-StoryPosition222','Format-Story222') {
        $node222=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn222},$false)
        . ([scriptblock]::Create($node222.Extent.Text))
    }
    if ((Get-StoryPosition222 0 -1 3) -ne 2) { throw 'Previous story failed' }
    if ((Get-StoryPosition222 2 1 3) -ne 0) { throw 'Next story failed' }
    if ((Format-Story222 @{Year=1986;Position=1;Lines=@('A','B')}) -notlike '1986*Story 2 of 2*Click for next story*') { throw 'Story counter failed' }
    if ((Format-Story222 @{Year=1986;Position=0;Lines=@('A')}) -ne '1986  ·  A') { throw 'Single story counter failed' }
    if ((@(Get-SeasonStory220 $storyTest $testParser 'griffke02' 1991) -join ' ') -notlike '*father*Seattle Mariners*') { throw 'Family match failed' }
    if ((@(Get-SeasonStory220 $storyTest $testParser 'pitch/ryanno01' 1986) -join ' ') -notlike '*Mike Scott*500 strikeouts*') { throw 'Teammate totals failed' }
    if ((@(Get-SeasonStory220 $storyTest $testParser 'brookhu01' 1986) -join ' ') -notlike '*.340*87 points*.253*') { throw 'League comparison failed' }
    if ((@(Get-SeasonStory220 $storyTest $testParser 'mattido01' 1986) -join ' ') -notlike '*Earle Combs*231*1927*') { throw 'Team high failed' }
    Write-Output '13 historical story and navigation checks passed.'
} finally { $storyTest.Dispose() }

$node230=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Test-Podium230'},$false)
. ([scriptblock]::Create($node230.Extent.Text))
foreach ($rank230 in '#1','#2','T-3') {
    if (!(Test-Podium230 $rank230)) { throw "Missed top-three finish $rank230" }
}
foreach ($rank230 in '#4','T-18','#10') {
    if (Test-Podium230 $rank230) { throw "Incorrect top-three finish $rank230" }
}
Write-Output '6 award voting checks passed.'

foreach ($fn240 in 'Get-ComparisonOuts','Get-ProjectedCount','Get-ReplayNarrative') {
    $node240=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn240},$false)
    if (!$node240) { throw "Missing $fn240" }
    . ([scriptblock]::Create($node240.Extent.Text))
}
$script:rateBands=@{BA=0.020;OBP=0.020;SLG=0.040;OPS=0.050;ERA=0.40;WHIP=0.10;SO9=0.75;BB9=0.40}
$b240=@{G=86;AB=347;RBI=84;BA='.363'}
$r240=@{AB=677;RBI=113;BA='.352'}
function Assert-Insight240($value,$pattern) {
    if ($value -notlike $pattern) { throw "Replay insight expected $pattern but got $value" }
}
Assert-Insight240 (Get-ReplayNarrative batting $b240 $b240 $r240 86 162 $true 2 347 677 1986) '*158 RBI*45 above*per 600*'
Assert-Insight240 (Get-ReplayNarrative batting $b240 $b240 $r240 86 162 $false 2 347 677 1986) '*benchmark*'
Assert-Insight240 (Get-ReplayNarrative batting $b240 $b240 $r240 0 162 $false 0 347 677 1986) '*verified team game count*'
Assert-Insight240 (Get-ReplayNarrative batting $b240 $b240 $r240 86 162 $true 2 347 0 1986) 'No matching*'
$early240=@{G=15;AB=54;BA='.404';RBI=23}
Assert-Insight240 (Get-ReplayNarrative batting $early240 $early240 $r240 15 162 $true 1 54 677 1986) '*52 points above*early*'
Assert-Insight240 (Get-ReplayNarrative batting $early240 $early240 $r240 15 162 $true 0 54 677 1986) 'Only 54 AB*'
$p240=@{G=17;IP='134.2';SO=136;SO9='9.1'}
$pr240=@{SO=238;SO9='8.4'}
Assert-Insight240 (Get-ReplayNarrative pitching $p240 $p240 $pr240 84 161 $true 2 404 762 1986) '*nine innings*9.1*8.4*'
$short240=@{G=30;AB=120;HR=10}
Assert-Insight240 (Get-ReplayNarrative batting $short240 $short240 @{HR=12} 30 60 $true 2 120 240 2020) 'On pace for 20 home runs*'
Assert-Insight240 (Get-ReplayNarrative batting $short240 $short240 @{HR=15} 60 60 $true 2 120 120 2020) 'Finished with 10 home runs*'
Assert-Insight240 (Get-ReplayNarrative batting $short240 $short240 @{HR=10} 30 60 $true 2 120 120 2020) '*more AB*within 10%*'
Assert-Insight240 (Get-ReplayNarrative batting $short240 $short240 @{HR=15} 30 60 $true 2 120 360 2020) '*higher*despite*fewer AB*'
Assert-Insight240 (Get-ReplayNarrative batting @{G=87;AB=350;RBI=90} $b240 $r240 86 162 $true 2 350 677 1986) '*158 RBI*'
Write-Output '12 replay insight checks passed.'

$node241=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Get-ReplayMark241'},$false)
if (!$node241) { throw 'Missing replay milestone function' }
. ([scriptblock]::Create($node241.Extent.Text))
$db241=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/history.zip'))
function Read-Test241($entry241) {
    $reader241=[IO.StreamReader]::new($db241.GetEntry($entry241).Open())
    try { return $reader241.ReadToEnd() } finally { $reader241.Dispose() }
}
try {
    $cols241=(Read-Test241 'columns') -split '[|]'
    $mat241=$testParser.DeserializeObject((Read-Test241 'mattido01'))
    $king241=$testParser.DeserializeObject((Read-Test241 'kingmda01'))
    $pitchCols241=(Read-Test241 'pitch-columns') -split '[|]'
    $clem241=$testParser.DeserializeObject((Read-Test241 'pitch/clemero02'))
    function Test-Mat241($line241) {
        Get-ReplayMark241 batting $mat241 $cols241 1986 NYA $line241 $line241 86 162 $true 2
    }
    Assert-Insight240 (Test-Mat241 @{G=1;H=1}) '*500 hits*499 prior*1 replay*'
    Assert-Insight240 (Test-Mat241 $b240) '*158 RBI*145 (1985)*'
    Assert-Insight240 (Test-Mat241 @{G=80;HR=35}) '*ties*35 (1985)*'
    Assert-Insight240 (Test-Mat241 @{G=80;HR=36}) '*surpasses*35 (1985)*'
    Assert-Insight240 (Test-Mat241 @{G=80;RBI=98}) '*2 more to reach 100*'
    Assert-Insight240 (Test-Mat241 @{G=80;RBI=100}) '*100 RBI*Milestone reached*'
    Assert-Insight240 (Test-Mat241 @{G=80;RBI=113}) '*matches*1986*'
    Assert-Insight240 (Get-ReplayMark241 pitching $clem241 $pitchCols241 1986 BOS @{G=28;SO=198} $null 0 0 $false 0) '*2 more to reach 200*'
    Assert-Insight240 (Get-ReplayMark241 batting $king241 $cols241 1978 CHN @{G=95;HR=37} $null 0 0 $false 0) '*ties*37 (1976)*'
    if (Get-ReplayMark241 batting $king241 $cols241 1977 NYA @{G=30;HR=20} $null 0 0 $false 0) { throw 'Single stint counted as full replay' }
    if (Get-ReplayMark241 batting $mat241 $cols241 1986 NYA $b240 $b240 86 162 $false 2) { throw 'Forecast on unknown schedule' }
    if (Get-ReplayMark241 batting $mat241 $cols241 1986 NYA $b240 $b240 86 162 $true 1) { throw 'Early record forecast' }
    Write-Output '12 replay milestone and personal record checks passed.'
} finally { $db241.Dispose() }

foreach ($fn242 in 'New-InsightState242','Format-Insight242') {
    $node242=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn242},$false)
    if (!$node242) { throw "Missing $fn242" }
    . ([scriptblock]::Create($node242.Extent.Text))
}
$multi242=@{G=86;RBI=100;HR=35}
$marksTest242=@(Get-ReplayMark241 batting $mat241 $cols241 1986 NYA $multi242 $multi242 86 162 $true 2 -All242)
# 100 RBI through 86 of 162 games also projects to a new RBI high.
if ($marksTest242.Count -ne 3) { throw ("Expected three Mattingly insights, found $($marksTest242.Count): " + (($marksTest242 | ForEach-Object { $_.Text }) -join ' / ')) }
Assert-Insight240 $marksTest242[0].Text '*100 RBI*Milestone reached*'
$nav242=New-InsightState242 'A' $marksTest242 $null 'test'
Assert-Insight240 (Format-Insight242 $nav242) 'Replay Insight 1 of 3*Click for next insight*100 RBI*'
Assert-Insight240 (Format-Insight242 $nav242 1) '*2 of 3*ties*35*'
Assert-Insight240 (Format-Insight242 $nav242 1) '*3 of 3*188 RBI*145 (1985)*'
Assert-Insight240 (Format-Insight242 $nav242 1) '*1 of 3*'
Assert-Insight240 (Format-Insight242 $nav242 -1) '*3 of 3*188 RBI*'
Assert-Insight240 (Format-Insight242 $nav242 -1) '*2 of 3*ties*35*'
$changed242=@(@{Topic='record|HR';Text='Updated record'},$marksTest242[0])
$refresh242=New-InsightState242 'A' $changed242 $nav242 'test'
Assert-Insight240 (Format-Insight242 $refresh242) '*1 of 2*Updated record'
$reset242=New-InsightState242 'B' $marksTest242 $nav242 'test'
Assert-Insight240 (Format-Insight242 $reset242) '*1 of 3*100 RBI*'
$single242=New-InsightState242 'A' @($changed242[0],$changed242[0]) $null 'test'
Assert-Insight240 (Format-Insight242 $single242 1) 'Updated record'
if (New-InsightState242 'A' @() $nav242 'test') { throw 'Stale replay insight' }
$extraTest242=@{}
$paceTest242=Get-ReplayNarrative batting @{G=86;BA='.402'} $b240 $r240 86 162 $true 2 347 677 1986 $extraTest242
Assert-Insight240 $paceTest242 '*158 RBI*'
Assert-Insight240 $extraTest242.Rate '*50 points above*'
Write-Output '14 replay insight navigation checks passed.'

foreach ($fn250 in 'Get-BatMetrics250','Get-BatLayout250') {
    $node250=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn250},$false)
    if (!$node250) { throw "Missing $fn250" }
    . ([scriptblock]::Create($node250.Extent.Text))
}
function Measure-TestBat250($line250) {
    $src250=@{}
    for ($i250=0;$i250 -lt $cols241.Count;$i250++) { $src250[$cols241[$i250]]=$line250[$i250] }
    Get-BatMetrics250 $src250
}
$matLine250=($mat241 | Where-Object { $_[0] -eq '1986' } | Select-Object -First 1)
$bat250=Measure-TestBat250 $matLine250
$want250=@{PA='742'; ISO='.222'; BABIP='.333'; 'BB%'='7.1%'; 'K%'='4.7%'; 'BB/K'='1.51'; XBH='86'; 'AB/HR'='21.8'; 'XBH%'='36.1%'; RC='154.7'; SecA='.300'; PowerSpd='0.0'; TA='.969'}
foreach ($k250 in $want250.Keys) {
    if ([string]$bat250[$k250] -ne $want250[$k250]) { throw "Mattingly $k250 expected $($want250[$k250]), found $($bat250[$k250])" }
}
if ($bat250.ContainsKey('SB%')) { throw 'Steal rate without attempts' }
$kingLine250=($king241 | Where-Object { $_[0] -eq '1977' -and $_[2] -eq 'Total' } | Select-Object -First 1)
if ((Measure-TestBat250 $kingLine250).ISO -ne '.223') { throw 'Combined season ISO' }
$tot250=Get-BatMetrics250 @{AB=2223;H=737;'2B'=160;'3B'=11;HR=93}
if ($tot250.ISO -ne '.207') { throw 'Career ISO' }
$partial250=Get-BatMetrics250 @{AB=10;H=3;'2B'=1;'3B'=0;HR=0;SO=2;BB=1;SB=2;CS=1}
if ($partial250.BABIP -or $partial250.PA -or $partial250.'BB%' -or $partial250.'AB/HR' -or $partial250.ISO -ne '.100') { throw 'Incomplete historical line' }
if ($partial250.'SB%' -ne '66.7%') { throw 'Steal percentage' }
$live250=Get-BatMetrics250 @{AB=8;BB=1;SH=0;SF=0;HBP=0;PA=10;SO=0}
if ($live250.'BB%' -ne '10.0%' -or $live250.'K%' -ne '0.0%' -or $live250.'BB/K') { throw 'Live PA and zero strikeouts' }
$zero250=Get-BatMetrics250 @{AB=0;H=0;'2B'=0;'3B'=0;HR=0;SB=0;CS=0;BB=0;SO=0;SH=0;SF=0;HBP=0;GIDP=0}
if ($zero250.Count -ne 2 -or $zero250.PA -ne 0 -or $zero250.XBH -ne 0) { throw 'Zero denominator handling' }
$orig250=@('Season','Team','H','HR','BA','OPS','Awards')
foreach ($layout250 in 'All Stats','Standard') {
    if ((@(Get-BatLayout250 $layout250 $orig250 @() $false) -join '|') -ne ($orig250 -join '|')) { throw "Unexpected $layout250 layout change" }
}
if ((@(Get-BatLayout250 Custom $orig250 @('Team','ISO') $false) -join '|') -ne 'Team|ISO') { throw 'Custom batting layout' }
$compact250=@(Get-BatLayout250 Advanced $orig250 @() $false)
if ('ISO' -notin $compact250 -or 'BABIP' -notin $compact250 -or 'OPS' -notin $compact250 -or 'TA' -in $compact250) { throw 'Advanced batting preset' }
if ('PA' -in @(Get-BatLayout250 Advanced $orig250 @() $true)) { throw 'Team batting layout' }
Write-Output '25 advanced batting and layout checks passed.'

foreach ($fn251 in 'Get-PitchMetrics251','Get-PitchLayout251') {
    $node251=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn251},$false)
    if (!$node251) { throw "Missing $fn251" }
    . ([scriptblock]::Create($node251.Extent.Text))
}
function Measure-TestPitch251($row251) {
    $data251=@{}
    for ($i251=0;$i251 -lt $pitchCols241.Count;$i251++) { $data251[$pitchCols241[$i251]]=$row251[$i251] }
    Get-PitchMetrics251 $data251
}
$checks251=0
function Assert-Pitch251($values251,$key251,$expected251) {
    if ([string]$values251[$key251] -ne $expected251) {
        throw "Pitching $key251 expected '$expected251', found '$($values251[$key251])'"
    }
    $script:checks251++
}
$ace251=Measure-TestPitch251 ($clem241 | Where-Object { $_[0] -eq '1986' } | Select-Object -First 1)
$expectedAce251=@{'K-BB%'='17.2%';'HR%'='2.1%';'H%'='18.0%';'HBP%'='0.4%';'ERA-FIP'='-0.33';'IP/GS'='7.70';'CG%'='30.3%'}
foreach ($key251 in $expectedAce251.Keys) { Assert-Pitch251 $ace251 $key251 $expectedAce251[$key251] }
$mixed251=Measure-TestPitch251 ($clem241 | Where-Object { $_[0] -eq '1984' } | Select-Object -First 1)
Assert-Pitch251 $mixed251 'IP/GS' ''
Assert-Pitch251 $mixed251 'CG%' '25.0%'
$starts251=Measure-TestPitch251 ($clem241 | Where-Object { $_[0] -eq '1985' } | Select-Object -First 1)
Assert-Pitch251 $starts251 'IP/GS' '6.56'
$live251=Get-PitchMetrics251 @{G=2;GS=2;IP='13.2';BF=55;BB=2;SO=12;H=10;HR=0;HBP=0;CG=0;ERA='1.98'}
Assert-Pitch251 $live251 'IP/GS' '6.83'
Assert-Pitch251 $live251 'K-BB%' '18.2%'
Assert-Pitch251 $live251 'HR%' '0.0%'
Assert-Pitch251 $live251 'HBP%' '0.0%'
Assert-Pitch251 $live251 'ERA-FIP' ''
$partial251=Get-PitchMetrics251 @{G=10;GS=0;IP='11.0';BF=50;BB=6;SO=2;H=10}
Assert-Pitch251 $partial251 'K-BB%' '-8.0%'
Assert-Pitch251 $partial251 'IP/GS' ''
Assert-Pitch251 $partial251 'CG%' ''
Assert-Pitch251 $partial251 'HBP%' ''
Assert-Pitch251 $partial251 'HR%' ''
$empty251=Get-PitchMetrics251 @{G=0;GS=0;CG=0;BF=0;H=0;HR=0;HBP=0;SO=0;BB=0;ERA='-';FIP='-'}
if ($empty251.Count) { throw 'Zero denominator pitching rates' }
$checks251++
$original251=@('Season','W','L','ERA','FIP','SO','BB')
foreach ($preset251 in 'Standard','All Stats') {
    if ((@(Get-PitchLayout251 $preset251 $original251 @()) -join '|') -ne ($original251 -join '|')) { throw "Unexpected $preset251 change" }
    $checks251++
}
if ((@(Get-PitchLayout251 Custom $original251 @('Team','HBP%')) -join '|') -ne 'Team|HBP%') { throw 'Custom pitching layout' }
$checks251++
$view251=@(Get-PitchLayout251 Advanced $original251 @())
if ('K-BB%' -notin $view251 -or 'IP/GS' -notin $view251 -or 'ERA' -notin $view251 -or 'CG%' -in $view251) { throw 'Advanced pitching layout' }
$checks251++
Write-Output "$checks251 advanced pitching and layout checks passed."

foreach ($fn252 in 'Get-FieldMetrics252','Get-FieldLayout252') {
    $node252=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn252},$false)
    if (!$node252) { throw "Missing $fn252" }
    . ([scriptblock]::Create($node252.Extent.Text))
}
$db241=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/history.zip'))
try {
    $cols252=(Read-Test241 'field-columns') -split '[|]'
    $mat252=$testParser.DeserializeObject((Read-Test241 'field/mattido01'))
    $cut252=$testParser.DeserializeObject((Read-Test241 'cut/field/mattido01'))
    $king252=$testParser.DeserializeObject((Read-Test241 'field/kingmda01'))
    $carter252=$testParser.DeserializeObject((Read-Test241 'field/cartega01'))
} finally { $db241.Dispose() }
$checks252=0
function Assert-Field252($data252,$metric252,$expected252) {
    if ([string]$data252[$metric252] -ne $expected252) {
        throw "Fielding $metric252 expected '$expected252', found '$($data252[$metric252])'"
    }
    $script:checks252++
}
function Measure-Field252($lines252,$season252,$team252,$position252) {
    foreach ($r252 in $lines252) {
        if ($r252[0] -ne $season252 -or $r252[2] -ne $team252 -or $r252[4] -ne $position252) { continue }
        $data252=@{}
        for ($j252=0;$j252 -lt $r252.Count;$j252++) { $data252[$cols252[$j252]]=$r252[$j252] }
        if ($position252 -eq 'C') {
            $extras252=$testParser.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/field-extras.json')))
            foreach ($rec252 in $extras252['catchers']['cartega01']) {
                if ($rec252[0] -eq 1986 -and $rec252[1] -eq 'NYN') { $data252.PB=$rec252[2] }
            }
        }
        return Get-FieldMetrics252 $data252
    }
    throw "Missing fielding example $season252 $team252 $position252"
}
$first252=Measure-Field252 $mat252 '1986' NYA '1B'
Assert-Field252 $first252 'E/1K' '4.05'
Assert-Field252 $first252 'PO/9' '8.78'
Assert-Field252 $first252 'A/9' '0.64'
Assert-Field252 $first252 'DP/9' '0.84'
Assert-Field252 $first252 'SB/9' ''
$third252=Measure-Field252 $mat252 '1986' NYA '3B'
Assert-Field252 $third252 'A/9' '5.50'
Assert-Field252 $third252 'PO/9' '0.50'
$career252=Measure-Field252 $cut252['1986'] Career '' '1B'
Assert-Field252 $career252 'E/1K' '4.29'
Assert-Field252 $career252 'PO/9' '8.52'
$combined252=Measure-Field252 $king252 '1977' Total '1B'
Assert-Field252 $combined252 'E/1K' '13.25'
Assert-Field252 $combined252 'DP/9' '0.50'
$catch252=Measure-Field252 $carter252 '1986' NYN C
Assert-Field252 $catch252 'SB/9' '0.95'
Assert-Field252 $catch252 'Att/9' '1.33'
Assert-Field252 $catch252 'PB/9' '0.04'
$replay252=Get-FieldMetrics252 @{Pos='SS';PO=3;A=2;E=0;DP=1;SB=1;Inn='0.2'}
Assert-Field252 $replay252 'DP/9' '13.50'
Assert-Field252 $replay252 'E/1K' '0.00'
Assert-Field252 $replay252 'SB/9' ''
$partial252=Get-FieldMetrics252 @{Pos='C';PO=1;A=0;E=0}
Assert-Field252 $partial252 'PO/9' ''
Assert-Field252 $partial252 'E/1K' '0.00'
Assert-Field252 (Get-FieldMetrics252 @{Pos='C';Inn='9.0';SB=0}) 'Att/9' ''
$zero252=Get-FieldMetrics252 @{Inn='0.0';PO=0;A=0;E=0;DP=0}
if ($zero252.Count) { throw 'Fielding zero denominators' }
$checks252++
$orig252=@('Season','Team','Pos','G','PO','E','Fld%')
foreach ($preset252 in 'Standard','All Stats') {
    if ((@(Get-FieldLayout252 $preset252 $orig252 @()) -join '|') -ne ($orig252 -join '|')) { throw "Unexpected $preset252 change" }
    $checks252++
}
if ((@(Get-FieldLayout252 Custom $orig252 @('Team','Att/9')) -join '|') -ne 'Team|Att/9') { throw 'Custom fielding layout' }
$checks252++
$view252=@(Get-FieldLayout252 Advanced $orig252 @())
if ('E/1K' -notin $view252 -or 'PO/9' -notin $view252 -or 'Lg Fld%' -notin $view252 -or 'PB/9' -in $view252) { throw 'Advanced fielding layout' }
$checks252++
Write-Output "$checks252 advanced fielding and layout checks passed."

foreach ($fn253 in 'Get-Glossary253','Find-Columns253','Get-Chosen253','Get-StatSortValue','Update-Count253') {
    $node253=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn253},$false)
    if (!$node253) { throw "Missing $fn253" }
    . ([scriptblock]::Create($node253.Extent.Text))
}
foreach ($table253 in 'batTips250','pitchTips251','fieldTips252') {
    $node253=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.AssignmentStatementAst] -and $item.Left.Extent.Text -eq ('$script:'+$table253)},$false)
    if (!$node253) { throw "Missing definitions for $table253" }
    . ([scriptblock]::Create($node253.Extent.Text))
}
$checks253=0
function Assert-Guide253($pass253,$label253) {
    if (!$pass253) { throw "Column guide failed - $label253" }
    $script:checks253++
}
$b253=Get-Glossary253 batting
$p253=Get-Glossary253 pitching
$f253=Get-Glossary253 fielding
foreach ($map253 in @(@($b253,$script:batTips250),@($p253,$script:pitchTips251),@($f253,$script:fieldTips252))) {
    foreach ($key253 in $map253[1].Keys) {
        Assert-Guide253 ($map253[0][$key253] -and $map253[0][$key253] -eq $map253[1][$key253]) $key253
    }
}
Assert-Guide253 ($p253['K%'] -like '*batters faced*') 'Pitching denominator'
Assert-Guide253 ($b253['K%'] -like '*plate appearances*') 'Batting denominator'
Assert-Guide253 ($f253.SB -like '*catcher*') 'Catcher steals'
Assert-Guide253 ($b253.SB -eq 'Stolen bases.') 'Batting steals'
$names253=@('ISO','BABIP','BB%','HR')
Assert-Guide253 ((@(Find-Columns253 $names253 $b253 '  isolated  ') -join ',') -eq 'ISO') 'Definition search'
Assert-Guide253 ((@(Find-Columns253 $names253 $b253 'babip') -join ',') -eq 'BABIP') 'Abbreviation search'
Assert-Guide253 (@(Find-Columns253 $names253 $b253 '*').Count -eq 0) 'Literal query'
Assert-Guide253 (@(Find-Columns253 $names253 $b253 '').Count -eq 4) 'Clearing the search'
$flags253=@{ISO=$true;BABIP=$false;HR=$true}
Assert-Guide253 ((@(Get-Chosen253 $names253 $flags253) -join ',') -eq 'ISO,HR') 'Hidden selections'
$mock253=@{Flags=$flags253;Names=$names253;CountLabel=@{};Apply=@{}}
Update-Count253 $mock253
Assert-Guide253 ($mock253.Apply.Enabled -and $mock253.CountLabel.Text -eq '2 selected') 'Selection count'
$mock253.Flags=@{}
Update-Count253 $mock253
Assert-Guide253 (!$mock253.Apply.Enabled) 'Empty selection'
Assert-Guide253 ((Get-StatSortValue '-8.0%' 'K-BB%') -eq -8) 'Negative percentages'
Assert-Guide253 ((Get-StatSortValue '.222' ISO) -eq 0.222) 'Decimal rates'
Assert-Guide253 ($null -eq (Get-StatSortValue '' 'IP/GS')) 'Missing rates'
Write-Output "$checks253 column guide and validation checks passed."

foreach ($fn254 in 'Get-TeamNote254','Get-PlayerNote254','Get-OpponentNote254','Add-ContextTip254') {
    $node254=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn254},$false)
    if (!$node254) { throw "Missing $fn254" }
    . ([scriptblock]::Create($node254.Extent.Text))
}
$parser254=[Web.Script.Serialization.JavaScriptSerializer]::new()
$parser254.MaxJsonLength=100000000
$clubs254=$parser254.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/team-context.json')))
$players254=$parser254.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/player-links.json')))
$checks254=0
function Assert-Context254($ok254,$label254) {
    if (!$ok254) { throw "Historical context failed - $label254" }
    $script:checks254++
}
Assert-Context254 ($clubs254.Count -eq 3614) 'Team season count'
Assert-Context254 ($players254.Count -eq 24270) 'Player count'
$keys254=@{}
$stints254=0
foreach ($record254 in $players254.Values) {
    if ($record254[2]) {
        if ($keys254.ContainsKey($record254[2])) { throw 'Duplicate Chadwick ID' }
        $keys254[$record254[2]]=$true
    }
    $stints254+=$record254[5].Count
}
Assert-Context254 ($keys254.Count -eq 23394) 'Unique cross-provider matches'
Assert-Context254 ($stints254 -eq 38268) 'Pitching coverage'
$montreal254=Get-TeamNote254 $clubs254['1986|MON']
Assert-Context254 ($montreal254 -like '*Montreal Expos*Stade Olympique*78-83*637 scored*688 allowed*') 'Expos team history'
Assert-Context254 ((Get-TeamNote254 $clubs254['1986|NYA']) -like '*Batting*99*Pitching*98*') 'Yankees park factors'
Assert-Context254 ((Get-TeamNote254 $clubs254['1891|CBG']) -notlike '*park factors*') 'Missing factors'
Assert-Context254 (!(Get-TeamNote254 $null)) 'Unknown club'
Assert-Context254 ($players254['griffke01'][3] -eq '115136' -and $players254['griffke02'][3] -eq '115135') 'Griffey identities'
Assert-Context254 ((Get-PlayerNote254 mattido01 $players254['mattido01']) -like '*mattd001*118443*') 'Mattingly identifiers'
Assert-Context254 ((Get-PlayerNote254 acea01 $players254['acea01']) -notlike '*Chadwick*') 'Unlinked player'
$clemens254=Get-OpponentNote254 $players254['clemero02'][5]['1986|BOS']
Assert-Context254 ($clemens254 -like '*Sacrifice hits*4*Sacrifice flies*6*double plays*14*') 'Clemens opponents'
Assert-Context254 ((Get-OpponentNote254 @{SH=0}) -like '*Sacrifice hits*0') 'Recorded zero'
Assert-Context254 ((Get-OpponentNote254 @{SH=0}) -notlike '*Sacrifice flies*') 'Missing counts'
$mock254=@{ToolTipText='World Series Winner'}
Add-ContextTip254 $mock254 $montreal254
Assert-Context254 ($mock254.ToolTipText -like 'World Series Winner*Montreal Expos*') 'Existing notes'
Write-Output "$checks254 historical context and identifier checks passed."

$fn260=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Add-League260'},$false)
. ([scriptblock]::Create($fn260.Extent.Text))
$rates260=$parser254.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/league-rates.json')))
$count260=0
function Confirm-Rate260($ok260,$label260) {
    if (!$ok260) { throw "League comparison failed - $label260" }
    $script:count260++
}
$sample260=@{}
foreach ($name260 in 'Lg','BA','OBP','SLG','OPS','HR','BB','SO','ERA','WHIP','H9','HR9','BB9','SO9') {
    $sample260[$name260]=@{Value='1';ToolTipText=''}
}
$sample260.BA.Value='.352'
$sample260.BA.ToolTipText='Rank #2'
$sample260.HR.Value=31
$sample260.ERA.Value='2.48'
$line260=@('1986',25,'NYA','AL',162,677,117,238,53,2,31,113,0,0,53,35,'.352','.394','.573','.967',388,17,1,1,10)
Add-League260 $sample260 $line260 batting $rates260
foreach ($pair260 in @{BA='Rank #2*League .262 (.090 above)';OBP='League .330';SLG='League .408';OPS='League .737';HR='Player 4.18*League 2.64';BB='League 8.83';SO='League 15.04';Lg='4.61 runs'}.GetEnumerator()) {
    Confirm-Rate260 ($sample260[$pair260.Key].ToolTipText -like "*$($pair260.Value)*") $pair260.Key
}
Add-League260 $sample260 $line260 pitching $rates260
foreach ($pair260 in @{ERA='4.18 (1.70 below)';WHIP='1.381';H9='9.0';HR9='1.0';BB9='3.4';SO9='5.8'}.GetEnumerator()) {
    Confirm-Rate260 ($sample260[$pair260.Key].ToolTipText -like "*League $($pair260.Value)*") $pair260.Key
}
foreach ($lg260 in 'AL','NL') {
    $sample260.BA.ToolTipText=''
    Add-League260 $sample260 @('1977',28,'club',$lg260) batting $rates260
    Confirm-Rate260 ($sample260.BA.ToolTipText -like "1977 $lg260*") $lg260
}
$sample260.BA.ToolTipText=''
Add-League260 $sample260 @('1977',28,'Total','AL') batting $rates260
Confirm-Rate260 (!$sample260.BA.ToolTipText) 'Combined total'
$sample260.OBP.ToolTipText=''
$sample260.HR.ToolTipText=''
Add-League260 $sample260 @('1908',28,'DET','AL') batting $rates260
Confirm-Rate260 (!$sample260.OBP.ToolTipText -and !$sample260.HR.ToolTipText -and $sample260.BA.ToolTipText) 'Incomplete denominators'
Write-Output "$count260 historical league comparison checks passed."

$fn261=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Get-Park261'},$false)
. ([scriptblock]::Create($fn261.Extent.Text))
$count261=0
function Confirm-Park261($ok261,$label261) {
    if (!$ok261) { throw "Park adjustment failed - $label261" }
    $script:count261++
}
$al261=$rates260['1986|AL']
$ny261=$clubs254['1986|NYA']
$bos261=$clubs254['1986|BOS']
$bat261=Get-Park261 $line260 batting $ny261 $al261
Confirm-Park261 ($bat261 -like '*OPS+  161 *') 'Mattingly'
$arm261=@('1986',23,'BOS','AL',24,4,'.857','2.48',33,33,0,10,1,0,'254.0',179,77,70)
$pit261=Get-Park261 $arm261 pitching $bos261 $al261
Confirm-Park261 ($pit261 -like '*ERA+  168 *') 'Clemens plus'
Confirm-Park261 ($pit261 -like '*ERA−  59 *') 'Clemens minus'
Confirm-Park261 (!(Get-Park261 $line260 batting @{lgID='AL'} $al261)) 'Missing factor'
Confirm-Park261 (!(Get-Park261 $line260 batting $ny261 @{})) 'Missing league'
Confirm-Park261 (!(Get-Park261 $line260 batting @{lgID='NL';BPF=100} $al261)) 'League mismatch'
Confirm-Park261 (!(Get-Park261 $line260 fielding $ny261 $al261)) 'Fielding'
$arm261[14]='0.2'
$arm261[17]=1
Confirm-Park261 ((Get-Park261 $arm261 pitching $bos261 @{ERA=4.5}) -like '*ERA−  300 *') 'Two outs'
$arm261[17]=0
$zero261=Get-Park261 $arm261 pitching $bos261 $al261
Confirm-Park261 ($zero261 -like '*ERA−  0 *' -and $zero261 -notlike '*ERA+*') 'Scoreless'
$arm261[14]='0.0'
Confirm-Park261 (!(Get-Park261 $arm261 pitching $bos261 $al261)) 'Zero outs'
$copy261=$line260.Clone()
$copy261[2]='Total'
Confirm-Park261 (!(Get-Park261 $copy261 batting $ny261 $al261)) 'Combined'
$copy261[2]='NYA'
$copy261[24]=$null
Confirm-Park261 (!(Get-Park261 $copy261 batting $ny261 $al261)) 'Missing sacrifices'
Write-Output "$count261 park adjustment checks passed."

$node262=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Set-Index262'},$false)
. ([scriptblock]::Create($node262.Extent.Text))
if ('OPS+' -notin $compact250 -or 'ERA+' -notin $view251) { throw 'Advanced adjusted columns' }
if ('OPS+' -in @(Get-BatLayout250 Advanced @() @() $true) -or 'ERA+' -in @(Get-PitchLayout251 Advanced @() @() $true)) { throw 'Team summary columns' }
if ('OPS+' -notin @(Find-Columns253 $b253.Keys $b253 'OPS+') -or 'ERA+' -notin @(Find-Columns253 $p253.Keys $p253 'ERA+')) { throw 'Adjusted column search' }
$source262=@{}
$target262=@{}
$source262.ToolTipText=Get-Park261 $line260 batting $ny261 $al261 $source262
Set-Index262 $target262 $source262
if ($target262.Value -ne 161 -or $target262.ToolTipText -ne $bat261) { throw 'OPS+ value and tooltip' }
$arm261[14]='254.0'
$arm261[17]=70
$source262=@{}
$source262.ToolTipText=Get-Park261 $arm261 pitching $bos261 $al261 $source262
Set-Index262 $target262 $source262
if ($target262.Value -ne 168 -or $target262.ToolTipText -ne $pit261) { throw 'ERA+ value and tooltip' }
Set-Index262 $target262 @{}
if ($null -ne $target262.Value) { throw 'Unavailable estimate' }
Set-Index262 $target262 @{Tag=0}
if ($target262.Value -isnot [int] -or $target262.Value -ne 0) { throw 'Valid zero' }
if ((Get-StatSortValue '-12' 'OPS+') -ne -12) { throw 'Index sorting' }
Write-Output '8 adjusted column checks passed.'

$node263=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Get-Weighted263'},$false)
. ([scriptblock]::Create($node263.Extent.Text))
$all263=$parser254.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/weighted-rates.json')))
$al263=$all263['1986|AL']
$sample263=@('1986',25,'NYA','AL',162,677,117,238,53,2,31,113,0,0,53,35,'.352','.394','.573','.967',388,17,1,1,10,11)
$actual263=Get-Weighted263 $sample263 $al263 99
if ($all263.Count -ne 142) { throw 'Weighted league coverage' }
foreach ($pair263 in @{wOBA='.414';wRAA='50.8';wRC='140.1';'wRC+'='158'}.GetEnumerator()) {
    if ($actual263[$pair263.Key] -ne $pair263.Value) { throw "Weighted batting failed for $($pair263.Key)" }
}
if ('wOBA' -notin $compact250 -or 'wRC+' -in $compact250) { throw 'Advanced weighted layout' }
if ('wRC+' -notin @(Find-Columns253 $b253.Keys $b253 'wRC+')) { throw 'Weighted search' }
if ((Get-Weighted263 $sample263 $al263 $null).ContainsKey('wRC+')) { throw 'Missing park' }
if (Get-Weighted263 $sample263 $null 99) { throw 'Missing league' }
$sample263[25]=$null
if (Get-Weighted263 $sample263 $al263 99) { throw 'Missing intentional walks' }
$sample263[25]=54
if (Get-Weighted263 $sample263 $al263 99) { throw 'Invalid walks' }
$sample263[25]=11
$sample263[2]='Total'
if (Get-Weighted263 $sample263 $al263 99) { throw 'Combined total' }
Write-Output '12 weighted batting checks passed.'

foreach ($fn264 in 'Read-Peer264','Add-Peer264') {
    $node264=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn264},$false)
    if (!$node264) { throw "Missing $fn264" }
    . ([scriptblock]::Create($node264.Extent.Text))
}
$count264=0
function Check-Peer264($ok264,$what264) {
    if (!$ok264) { throw "Percentile check failed - $what264" }
    $script:count264++
}
$book264=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/percentiles.zip'))
try {
    $bat264=Read-Peer264 $book264 batting $parser254
    $pitch264=Read-Peer264 $book264 pitching $parser254
    $don264=Read-Peer264 $book264 mattido01 $parser254
    $roger264=Read-Peer264 $book264 pitch/clemero02 $parser254
    $rick264=Read-Peer264 $book264 henderi01 $parser254
    $gary264=Read-Peer264 $book264 alexaga01 $parser254
    Check-Peer264 ($bat264.Count -eq 142 -and $pitch264.Count -eq 142) 'Coverage'
    Check-Peer264 ($bat264['2020|NL'] -eq 186 -and $pitch264['2020|AL'] -eq 60) 'Short season'
    Check-Peer264 ($rick264['1986|AL']['SB'] -eq 100) 'Henderson steals'
    Check-Peer264 ($don264['1986|AL']['HR'] -eq 92) 'Mattingly homers'
    Check-Peer264 ($roger264['1986|AL']['SO'] -eq 98) 'Clemens strikeouts'
    $mock264=@{}
    foreach ($k264 in 'Lg','BA','HR','ERA','IP','SB') { $mock264[$k264]=@{Value=1;ToolTipText=''} }
    $mock264.BA.ToolTipText='Prior rank'
    Add-Peer264 $mock264 $don264 $bat264 '1986|AL' batting
    Check-Peer264 ($mock264.BA.ToolTipText -like 'Prior rank*99th percentile among 78 qualified hitters*') 'Preserve rank'
    Check-Peer264 ($mock264.HR.ToolTipText -like '*92nd percentile*') 'Ordinal'
    Check-Peer264 ($mock264.Lg.ToolTipText -like '*502 estimated PA*') 'Playing time'
    Add-Peer264 $mock264 $roger264 $pitch264 '1986|AL' pitching
    Check-Peer264 ($mock264.ERA.ToolTipText -like '*100th percentile among 45 qualified pitchers*Lower ERA ranks higher*') 'ERA direction'
    Check-Peer264 ($mock264.IP.ToolTipText -like '*91st percentile*') 'Innings'
    Add-Peer264 $mock264 $gary264 $bat264 '1978|AL' batting
    Check-Peer264 ($mock264.BA.ToolTipText -like '*0th percentile*All stints*') 'Same league split'
    $mock264.BA.ToolTipText=''
    Add-Peer264 $mock264 $don264 $bat264 '1982|AL' batting
    Check-Peer264 (!$mock264.BA.ToolTipText -and $mock264.Lg.ToolTipText -like '*Below minimum*') 'Below cutoff'
    $mock264.Lg.ToolTipText=''
    Add-Peer264 $mock264 $null $bat264 '1908|AL' batting
    Check-Peer264 (!$mock264.Lg.ToolTipText) 'Outside coverage'
} finally { $book264.Dispose() }
Write-Output "$count264 percentile checks passed."

$node270=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Read-Static270'},$false)
if (!$node270) { throw 'Missing static reader' }
. ([scriptblock]::Create($node270.Extent.Text))
$script:static270=@{Player=$null;Records=@{}}
$profiles270=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/profiles.zip'))
$history270=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/history.zip'))
$peer270=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/percentiles.zip'))
try {
    if ($profiles270.Entries.Count -ne 24270) { throw 'Profile count' }
    $a270=Read-Static270 mattido01 profile $profiles270 mattido01 $parser254
    if ($a270.Length -ne 4 -or $a270[1] -ne 'mattido01') { throw 'Profile format' }
    if (!$a270[3]['careerContext']['1986'] -or $a270[3]['origins'][0] -ne '1982') { throw 'Biography context' }
    if (!$a270[3]['color']) { throw 'Biography facts' }
    $b270=Read-Static270 mattido01 profile $profiles270 mattido01 $parser254
    if (![object]::ReferenceEquals($a270,$b270)) { throw 'Profile reuse' }
    $c270=Read-Static270 mattido01 history $history270 'cut/mattido01' $parser254
    if ($c270['1986'][0][7] -ne 737 -or $c270['1982'][0][7] -ne 2) { throw 'Career limit results' }
    $d270=Read-Static270 mattido01 percentiles $peer270 mattido01 $parser254
    if ($d270['1986|AL']['BA'] -ne 99) { throw 'Separate archive keys' }
    $missing270=Read-Static270 mattido01 percentiles $peer270 'pitch/mattido01' $parser254
    if ($null -ne $missing270 -or $script:static270.Records.Count -ne 4) { throw 'No qualifying pitching season' }
    $e270=Read-Static270 clemero02 profile $profiles270 clemero02 $parser254
    if ($script:static270.Records.Count -ne 1 -or $e270[1] -ne 'clemero02') { throw 'Player change' }
    $f270=Read-Static270 mattido01 profile $profiles270 mattido01 $parser254
    if ([object]::ReferenceEquals($a270,$f270) -or $f270[1] -ne 'mattido01') { throw 'Profile reload' }
} finally { $profiles270.Dispose(); $history270.Dispose(); $peer270.Dispose() }
Write-Output '10 profile loading and cache checks passed.'

$node271=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq 'Get-TextPixels271'},$false)
if (!$node271) { throw 'Missing display sizing function' }
. ([scriptblock]::Create($node271.Extent.Text))
$count271=0
foreach ($kind271 in 'Menu','Chooser','Names','Bio','Appearance') {
    $compact271=Get-TextPixels271 1024 700 192 $kind271
    $normal271=Get-TextPixels271 1920 1040 96 $kind271
    $large271=Get-TextPixels271 3840 2080 192 $kind271
    if ($compact271 -lt 14 -or $compact271 -gt 32) { throw "Small screen bounds - $kind271" }
    if ($normal271 -lt 17) { throw "Normal font size - $kind271" }
    if ($large271 -le $normal271) { throw "Large screen scaling - $kind271" }
    $count271+=3
}
if ((Get-TextPixels271 1920 1040 144 Names) -le (Get-TextPixels271 1920 1040 96 Names)) { throw 'Nickname DPI response' }
if ((Get-TextPixels271 1920 1040 96 Menu) -lt 29) { throw 'Menu readability' }
$count271+=2
Write-Output "$count271 display sizing checks passed."

foreach ($fn272 in 'Get-KnownSF272','Set-Rates272') {
    $node272=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn272},$false)
    if (!$node272) { throw "Missing $fn272" }
    . ([scriptblock]::Create($node272.Extent.Text))
}
$count272=0
function Confirm-Rate272($ok272,$label272) {
    if (!$ok272) { throw "Historical rate check failed - $label272" }
    $script:count272++
}
$book272=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/history.zip'))
try {
    $ted272=Read-Static270 willite01 audit $book272 willite01 $parser254
    $known272=Get-KnownSF272 $ted272 9999
    Confirm-Rate272 ($known272.Career -eq 20) 'Known sacrifice flies'
    Confirm-Rate272 ((Get-KnownSF272 $ted272 1953).Career -eq 0) 'Historical cutoff'
    $mock272=@{}
    foreach ($k272 in 'H','HR','BA','TB','SLG','OBP','OPS','ERA','WHIP','H9','HR9','BB9','SO9') {
        $mock272[$k272]=@{Value=$null;ToolTipText=''}
    }
    Set-Rates272 $mock272 $ted272[-1] batting $known272
    Confirm-Rate272 ($mock272.OBP.Value -eq '.482*') 'Career OBP'
    Confirm-Rate272 ($mock272.OPS.Value -eq '1.116*') 'Unrounded OPS components'
    Confirm-Rate272 ($mock272.OPS.ToolTipText -like '*20 recorded SF*') 'Estimate disclosure'
    $one272=$ted272[-1].Clone()
    $one272[0]='1950'
    $one272[2]='A'
    $one272[24]=2
    $two272=$one272.Clone()
    $two272[2]='B'
    $two272[24]=$null
    $tot272=$one272.Clone()
    $tot272[2]='Total'
    $group272=Get-KnownSF272 @($one272,$two272,$tot272) 1950
    Confirm-Rate272 ($group272.Career -eq 2 -and $group272['1950'] -eq 2) 'Split de-duplication'
    $tot272[24]=$null
    $mock272.OBP.ToolTipText=''
    Set-Rates272 $mock272 $tot272 batting $group272
    Confirm-Rate272 ($mock272.OBP.ToolTipText -like '*2 recorded SF*') 'Season total'
    $mock272.OBP.Value=$null
    $two272[22]=$null
    Set-Rates272 $mock272 $two272 batting $group272
    Confirm-Rate272 ($null -eq $mock272.OBP.Value) 'Unknown HBP'
    $bad272=Read-Static270 tayloci99 audit $book272 tayloci99 $parser254
    Set-Rates272 $mock272 $bad272[2] batting @{}
    Confirm-Rate272 ($mock272.H.ToolTipText -like '*source conflict*' -and $bad272[2][7] -eq 0) 'Conflicting counts'
    $one272[14]='0.0'
    Set-Rates272 $mock272 $one272 pitching @{}
    Confirm-Rate272 ($mock272.ERA.ToolTipText -like '*No outs*' -and $null -eq $mock272.ERA.Value) 'Zero outs'
    $mock272.OBP.Value='.394'
    Set-Rates272 $mock272 $line260 batting @{}
    Confirm-Rate272 ($mock272.OBP.Value -eq '.394') 'Preserve reported rate'
} finally { $book272.Dispose() }
Write-Output "$count272 historical rate and exception checks passed."

foreach ($fn274 in 'Get-Key274','Get-PathLabel274') {
    $node274=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn274},$false)
    if (!$node274) { throw "Missing $fn274" }
    . ([scriptblock]::Create($node274.Extent.Text))
}
$count274=0
foreach ($pair274 in @{Oemcomma='Settings';Oemplus='Larger';Add='Larger';OemMinus='Smaller';Subtract='Smaller';D0='Reset';NumPad0='Reset'}.GetEnumerator()) {
    if ((Get-Key274 $pair274.Key $true $false $false) -ne $pair274.Value) { throw "Shortcut failed - $($pair274.Key)" }
    $count274++
}
if ((Get-Key274 F1 $false $false $false) -ne 'Help') { throw 'Keyboard help' }
if ((Get-Key274 V $true $true $false) -ne 'Views') { throw 'View shortcut' }
if ((Get-Key274 Oemplus $true $true $false) -ne 'Larger') { throw 'Shifted plus' }
if (Get-Key274 V $true $false $false) { throw 'Paste shortcut intercepted' }
if (Get-Key274 OemMinus $true $false $true) { throw 'Alt shortcut intercepted' }
$count274+=5
foreach ($old274 in 'F4','F6','F7','Escape') {
    if (Get-Key274 $old274 $false $false $false) { throw "Existing key intercepted - $old274" }
    $count274++
}
if ((Get-PathLabel274 'A&B') -notlike '*A&&B') { throw 'Menu path escaping' }
if ((Get-PathLabel274 ('x'*90+'baseball')) -notlike '*…*baseball') { throw 'Long path display' }
if ((Get-PathLabel274 '') -notlike '*None selected') { throw 'Missing APC folder label' }
$count274+=3
Write-Output "$count274 settings and shortcut checks passed."

$launch275=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Launch.ps1'))
$guide275=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Read Me.txt'))
foreach ($n275 in 'Check Installation.cmd','Check Installation.vbs','Start.cmd','Start Career Card.vbs','Release Notes.txt') {
    if (!$guide275.Contains($n275) -or !$files.ContainsKey($n275)) { throw "Setup guide link failed - $n275" }
}
if ($files.ContainsKey('nickname-overrides.csv')) { throw 'Custom nicknames must remain editable' }
foreach ($n275 in 'history.zip','profiles.zip','percentiles.zip','weighted-rates.json','Card.ps1','CardHeading.ps1') {
    if (!$launch275.Contains("'$n275'")) { throw "Missing startup check - $n275" }
}
Write-Output '12 installation and guide checks passed.'

# Integrated regression cases from the packaged historical files.
foreach ($fn276 in 'Get-DisplayRows','Get-Senior276','Convert-NameKey','Test-SeasonLine273') {
    $node276=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn276},$false)
    if (!$node276) { throw "Missing $fn276" }
    . ([scriptblock]::Create($node276.Extent.Text))
}
$count276=0
function Assert-Regression276($ok276,$label276) {
    if (!$ok276) { throw "Regression failed - $label276" }
    $script:count276++
}
function Get-Rows276($key276,$yr276) {
    $stream276=[IO.StreamReader]::new($history276.GetEntry($key276).Open())
    try {
        foreach ($r276 in $parser254.DeserializeObject($stream276.ReadToEnd())) {
            if ($r276[0] -eq $yr276) { ,$r276 }
        }
    } finally { $stream276.Dispose() }
}
$history276=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/history.zip'))
try {
    $reader276=[IO.StreamReader]::new($history276.GetEntry('index').Open())
    try { $index276=$parser254.DeserializeObject($reader276.ReadToEnd()) } finally { $reader276.Dispose() }
    $sr276=@(Get-Senior276 'Ken Griffey Sr.' 1991 $index276)
    Assert-Regression276 ($sr276.Count -eq 1 -and $sr276[0][0] -eq 'griffke01') '1991 Griffey Sr.'
    Assert-Regression276 (!(Get-Senior276 'Ken Griffey Jr.' 1991 $index276)) 'Preserve Jr.'
    Assert-Regression276 (!(Get-Senior276 'Ken Griffey' 1991 $index276)) 'Unqualified name'
    Assert-Regression276 (!(Get-Senior276 'Ken Griffey Sr.' 1977 $index276)) 'No paired index'
    $dad276=@(Get-Rows276 griffke01 1991)
    $son276=@(Get-Rows276 griffke02 1991)
    Assert-Regression276 (Test-SeasonLine273 $dad276[0] 1991 @(4,5,7,10) '30|85|24|1') 'Senior historical line'
    Assert-Regression276 (!(Test-SeasonLine273 $son276[0] 1991 @(4,5,7,10) '30|85|24|1')) 'Junior must not match Senior stats'
    Assert-Regression276 ($index276['1977|gregluzinski'][0][0] -eq 'luzingr01') '1977 player index'
    $index276=$null
    foreach ($case276 in @(@('kingmda01',1977,4,439,97),@('mayca01',1977,2,199,47),@('alomaro01',2004,2,171,45))) {
        $key276=$case276[0]
        $stints276=@(Get-Rows276 $key276 $case276[1])
        $sorted276=@(Get-DisplayRows $stints276 $false)
        Assert-Regression276 ($sorted276.Count -eq ($case276[2]+1) -and $sorted276[-1][2] -eq 'Total') "$key276 total placement"
        foreach ($j276 in 5,7) {
            $sum276=0
            foreach ($r276 in $sorted276) { if ($r276[2] -ne 'Total') { $sum276+=$r276[$j276] } }
            $expected276=if ($j276 -eq 5) { $case276[3] } else { $case276[4] }
            Assert-Regression276 ($sum276 -eq $expected276 -and $sorted276[-1][$j276] -eq $sum276) "$key276 split column $j276"
        }
    }
    $diaz276=@(Get-Rows276 'pitch/diazed04' 2018)
    Assert-Regression276 ($diaz276[0][2] -eq 'SEA' -and $diaz276[0][13] -eq 57) 'Diaz Seattle saves'
    $field276=@(Get-Rows276 'field/mattido01' 1986)
    Assert-Regression276 ($field276.Count -eq 2 -and $field276[0][4] -eq '1B' -and $field276[1][4] -eq '3B') 'Mattingly positions'
    $cut276=Read-Static270 ryanno01 history $history276 'cut/pitch/ryanno01' $parser254
    Assert-Regression276 ($cut276['1986'][0][21] -eq 4277 -and $cut276['1986'][0][14] -eq '4114.1') 'Ryan career cutoff'
    Assert-Regression276 ((Get-ProjectedCount IP @{G=10;IP='40.2'} 81 162) -eq '81.1') 'Projected partial innings'
    Assert-Regression276 ((Get-ProjectedCount HR @{G=40;HR=7} 81 162) -eq 14) 'Full schedule'
    Assert-Regression276 ((Get-ProjectedCount SO @{G=10;SO=41} 30 60) -eq 82) 'Short schedule'
    Assert-Regression276 ((Get-ProjectedCount H @{G=10;H=0} 30 60) -eq 0) 'Recorded zero'
    Assert-Regression276 ((Get-ProjectedCount H @{G=10} 30 60) -eq '—') 'Missing count'
    Assert-Regression276 ((Get-ProjectedCount H @{G=10;H=7} 30 0) -eq '—') 'Unknown schedule'
} finally { $history276.Dispose() }
Write-Output "$count276 integrated regression checks passed."

. (Join-Path $PSScriptRoot 'Games.ps1')
$path280=Join-Path $PSScriptRoot '../Data/game-logs.zip'
$m280=@(Get-Games280 $path280 1986 'mattd001')
$c280=@(Get-Games280 $path280 1986 'clemr001')
if ($m280.Count -ne 162) { throw 'Mattingly starts' }
if (@($m280 | Where-Object { $_.Date -like '1986-05-11 #*' }).Count -ne 2) { throw 'Doubleheader' }
if ($c280.Count -ne 33) { throw 'Clemens starts' }
if (@($c280 | Where-Object { $_.Role -eq 'SP, W' }).Count -ne 24) { throw 'Pitcher wins' }
if (@($c280 | Where-Object { $_.Role -eq 'SP, L' }).Count -ne 4) { throw 'Pitcher losses' }
if ($c280[0].Score -ne 'W 7-2' -or $c280[0].Opponent -ne '@ CHA') { throw 'Road score' }
if ($c280[1].Score -ne 'W 6-2' -or $c280[1].Opponent -ne 'vs KCA') { throw 'Home score' }
if (@(Get-Games280 $path280 2026 'clemr001').Count) { throw 'Season outside coverage' }
Write-Output '8 historical game log checks passed.'

if ((Get-TextPixels271 1920 1040 96 ViewOptions) -ne 18) { throw 'View Options at normal scale' }
if ((Get-TextPixels271 3840 2080 192 ViewOptions) -ne 27) { throw 'View Options at double scale' }
if ((Get-TextPixels271 1024 700 192 ViewOptions) -ne 16) { throw 'View Options on compact screens' }
Write-Output '3 View Options scaling checks passed.'

$path282=Join-Path $PSScriptRoot '../Data/player-games.zip'
$w282=@(Read-Batting282 $path282 1991 'cromw101')
$m282=@(Read-Batting282 $path282 1986 'mattd001')
$k282=@(Read-Batting282 $path282 1977 'kingd001')
if ($w282.Count -ne 69 -or $w282[0].Count -ne 24) { throw 'Cromartie game rows' }
if ($w282[0][3] -ne 'L 8-9' -or $w282[0][5] -ne '1B') { throw 'Cromartie opening appearance' }
if (@($w282 | Where-Object { $_[5] -eq 'PH' }).Count -ne 41) { throw 'Cromartie pinch hitting' }
if ($m282.Count -ne 162) { throw 'Mattingly game rows' }
if (@($m282 | Where-Object { $_[0] -like '1986-05-11 #*' }).Count -ne 2) { throw 'Batting doubleheader' }
if (@($k282 | ForEach-Object { $_[1] } | Sort-Object -Unique).Count -ne 4) { throw 'Kingman team changes' }
if (@(Read-Batting282 $path282 1880 'mattd001').Count) { throw 'Unavailable batting season' }
foreach ($test282 in @(@{Rows=$m282;Expected=@(677,238,31,113)},@{Rows=$w282;Expected=@(131,41,1,20)},@{Rows=$k282;Expected=@(439,97,26,78)})) {
    $i282=0
    foreach ($col282 in 7,9,12,13) {
        $sum282=0
        foreach ($line282 in $test282.Rows) { $sum282+=[int]$line282[$col282] }
        if ($sum282 -ne $test282.Expected[$i282]) { throw "Batting game totals column $col282" }
        $i282++
    }
}
Write-Output '19 batting game log checks passed.'

try {
    $firstLog282=Get-BattingBlock282 $path282 1986 mattd001
    $againLog282=Get-BattingBlock282 $path282 1986 mattd001
    if (![object]::ReferenceEquals($firstLog282,$againLog282)) { throw 'Game log cache reuse' }
    foreach ($testYear282 in 1983,1984,1985,1987) {
        $otherLog282=Get-BattingBlock282 $path282 $testYear282 mattd001
    }
    if ($script:logCache282.Blocks.Count -ne 4 -or $script:logCache282.Blocks.ContainsKey('1986/mattd001')) { throw 'Game log cache size' }
    $reload282=Get-BattingBlock282 $path282 1986 mattd001
    if ($reload282.Rows.Count -ne 162 -or [object]::ReferenceEquals($reload282,$firstLog282)) { throw 'Game log reload' }
} finally { Close-BattingCache282 }
if ($script:logCache282) { throw 'Game log cleanup' }
Write-Output '4 batting game log cache checks passed.'

try {
    $c283=(Get-BattingBlock282 $path282 'pitch/1986' 'clemr001').Rows
    $d283=(Get-BattingBlock282 $path282 'pitch/1986' 'righd001').Rows
    $e283=(Get-BattingBlock282 $path282 'pitch/1991' 'ecked001').Rows
    if ($c283.Count -ne 33 -or $c283[0].Count -ne 23) { throw 'Clemens log shape' }
    if ($c283[0][6] -ne '26' -or $c283[0][3] -ne 'W 7-2') { throw 'Clemens road start' }
    if (@($c283 | Where-Object { $_[0] -eq '1986-04-29' -and $_[11] -eq '20' -and $_[20] -eq '1' }).Count -ne 1) { throw 'Clemens 20 strikeouts' }
    if ($d283.Count -ne 74 -or $d283[0][4] -ne 'RP') { throw 'Righetti relief' }
    if (@($d283 | Where-Object { $_[5] -eq 'SV' }).Count -ne 46) { throw 'Righetti saves' }
    if (@($d283 | Where-Object { $_[5] -eq 'ND' }).Count -ne 12) { throw 'Righetti non-decisions' }
    if ($e283.Count -ne 67 -or @($e283 | Where-Object { $_[5] -eq 'SV' }).Count -ne 43) { throw 'Eckersley saves' }
    foreach ($case283 in @(@{Rows=$c283;Expect=@(762,179,77,70,67,238)},@{Rows=$d283;Expect=@(320,88,31,29,35,83)})) {
        for ($i283=0;$i283 -lt 6;$i283++) {
            $sum283=0
            foreach ($row283 in $case283.Rows) { $sum283+=[int]$row283[6+$i283] }
            if ($sum283 -ne $case283.Expect[$i283]) { throw "Pitching total $i283" }
        }
    }
    $b283=(Get-BattingBlock282 $path282 1986 mattd001).Rows
    if ($b283.Count -ne 162 -or $b283[0].Count -ne 24) { throw 'Batting and pitching cache separation' }
} finally { Close-BattingCache282 }
Write-Output '20 pitching game log checks passed.'

$source284=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Card.ps1'))
$code284=[regex]::Match($source284,'(?s)// Begin running lines 284.*?// End running lines 284')
if (!$code284.Success) { throw 'Running lines calculation missing' }
if (!('Running284' -as [type])) { Add-Type -TypeDefinition ("using System;" + [Environment]::NewLine + $code284.Value) }
function Test-Line284($line284,$start284,$expect284) {
    for ($n284=0;$n284 -lt $expect284.Count;$n284++) {
        if ([string]$line284[$start284+$n284] -ne [string]$expect284[$n284]) {
            throw "Running line mismatch at offset $n284 in $($line284[0])"
        }
    }
}
try {
    $m284=(Get-BattingBlock282 $path282 1986 mattd001).Rows
    $b284=[Running284]::Lines([string[][]]$m284,$false)
    Test-Line284 $b284[0] 24 @('.250','.250','.250','.500')
    Test-Line284 $b284[-1] 24 @('.352','.394','.573','.967',238,31,113,117,0)
    $k284=(Get-BattingBlock282 $path282 1977 kingd001).Rows
    $traded284=[Running284]::Lines([string[][]]$k284,$false)
    Test-Line284 $traded284[-2] 28 @(97,26,78,47,5)
    $c284=(Get-BattingBlock282 $path282 'pitch/1986' clemr001).Rows
    $p284=[Running284]::Lines([string[][]]$c284,$true)
    Test-Line284 $p284[0] 23 @('1-0','1.04','1.269','8.2',2,0)
    Test-Line284 $p284[3] 23 @('4-0','1.62','0.960','33.1',39,0)
    Test-Line284 $p284[-1] 23 @('24-4','2.48','0.969','254.0',238,0,'8.4','2.4')
    if ($c284[0][6] -ne '26') { throw 'Pitcher cache mutated' }
    $r284=(Get-BattingBlock282 $path282 'pitch/1986' righd001).Rows
    $relief284=[Running284]::Lines([string[][]]$r284,$true)
    Test-Line284 $relief284[-1] 26 @('106.2',83,46)
    $zero284=[string[][]]::new(1)
    $zero284[0]=$c284[0].Clone()
    $zero284[0][6]='0'
    $zeroLine284=[Running284]::Lines($zero284,$true)
    Test-Line284 $zeroLine284[0] 24 @('','','0.0')
    $zero284[0]=$m284[0].Clone()
    $zero284[0][20]=''
    $missing284=[Running284]::Lines($zero284,$false)
    Test-Line284 $missing284[0] 24 @('.250','','.250','')
} finally { Close-BattingCache282 }
Write-Output 'Running batting and pitching checks passed.'

# Exercise the same indexed selections and aggregate calculations used by Splits.
function Test-Selection285($games285,$pitch285,$fields285,$values285,$last285,$dateA285,$dateB285,$count285,$column285,$expected285) {
    $hits285=[Splits285]::Select([string[][]]$games285,$dateA285,$dateB285,[string[]]$fields285,[string[]]$values285,$last285)
    if ($hits285.Length -ne $count285) { throw "Split count for $values285 ($dateA285 through $dateB285)" }
    if ($count285) {
        $sum285=[Splits285]::Total([string[][]]$games285,$hits285,$pitch285)
        if ([string]$sum285[$column285] -ne [string]$expected285) { throw "Split total for $values285, column $column285" }
    }
}
try {
    $mat285=(Get-BattingBlock282 $path282 1986 mattd001).Rows
    $cle285=(Get-BattingBlock282 $path282 'pitch/1986' clemr001).Rows
    $rig285=(Get-BattingBlock282 $path282 'pitch/1986' righd001).Rows
    $kin285=(Get-BattingBlock282 $path282 1977 kingd001).Rows
    Test-Selection285 $mat285 $false Month '1986-04' 0 '1986-01-01' '1986-12-31' 20 24 '.268'
    Test-Selection285 $mat285 $false 'Home / away' Home 0 '1986-01-01' '1986-12-31' 80 9 107
    Test-Selection285 $mat285 $false @('Opponent','Home / away') @('KCA','Home') 0 '1986-01-01' '1986-12-31' 6 7 23
    Test-Selection285 $mat285 $false Half First 0 '1986-01-01' '1986-12-31' 89 9 130
    Test-Selection285 $mat285 $false Half Second 0 '1986-01-01' '1986-12-31' 73 9 108
    Test-Selection285 $mat285 $false Month '' 7 '1986-01-01' '1986-12-31' 7 12 2
    Test-Selection285 $mat285 $false Month '' 0 '1986-05-11' '1986-05-11' 2 9 3
    Test-Selection285 $mat285 $false Month '' 0 '1986-06-01' '1986-05-01' 0 9 0
    Test-Selection285 $cle285 $true Role Start 0 '1986-04-01' '1986-04-30' 4 24 '1.62'
    Test-Selection285 $cle285 $true Role Relief 0 '1986-01-01' '1986-12-31' 0 6 0
    Test-Selection285 $rig285 $true Role Relief 0 '1986-01-01' '1986-12-31' 74 6 '106.2'
    Test-Selection285 $kin285 $false Club NYA 0 '1977-01-01' '1977-12-31' 8 0 'Log total'
    if ([Splits285]::Cut('2020') -ne '2020-07-01') { throw 'Calendar half fallback' }
} finally { Close-BattingCache282 }
Write-Output '13 game log split checks passed.'

try {
    $mat286=(Get-BattingBlock282 $path282 1986 mattd001).Rows
    $run286=[Highlights286]::Longest([string[][]]$mat286,'Hitting')
    if ($run286[0] -ne 24 -or $mat286[$run286[1]][0] -ne '1986-08-30 #2' -or $mat286[$run286[2]][0] -ne '1986-09-26') { throw 'Mattingly doubleheader streak' }
    if (([Highlights286]::Longest([string[][]]$mat286,'On base'))[0] -ne 33) { throw 'Mattingly on base' }
    $puck286=(Get-BattingBlock282 $path282 1986 puckk001).Rows
    $cycle286=@($puck286 | Where-Object { $_[0] -eq '1986-08-01' })
    if ([Highlights286]::Feat([string[]]$cycle286[0],$false) -notlike '*Cycle*') { throw 'Puckett cycle' }
    $cle286=(Get-BattingBlock282 $path282 'pitch/1986' clemr001).Rows
    if (([Highlights286]::Longest([string[][]]$cle286,'Winning decisions'))[0] -ne 14) { throw 'Clemens winning decisions' }
    if ([Highlights286]::Score([string[]]$cle286[3]) -ne 97) { throw 'Clemens Game Score' }
    $ry286=(Get-BattingBlock282 $path282 'pitch/1991' ryann001).Rows
    $no286=@($ry286 | Where-Object { $_[0] -eq '1991-05-01' })
    if ([Highlights286]::Feat([string[]]$no286[0],$true) -notlike 'No-hitter*') { throw 'Ryan no-hitter' }
    $w286=(Get-BattingBlock282 $path282 'pitch/1998' welld001).Rows
    $perf286=@($w286 | Where-Object { $_[0] -eq '1998-05-17' })
    if ([Highlights286]::Feat([string[]]$perf286[0],$true) -notlike 'Perfect game*') { throw 'Wells perfect game' }
    $fake286=$perf286[0].Clone()
    $fake286[6]='24'
    if ([Highlights286]::Feat([string[]]$fake286,$true) -match 'Perfect game|No-hitter') { throw 'Short start' }
    $fake286[4]='RP'
    if ($null -ne [Highlights286]::Score([string[]]$fake286)) { throw 'Reliever Game Score' }
    if (([Highlights286]::Build([string[][]]$mat286,$false)).Length -lt 3) { throw 'Season highlights' }
} finally { Close-BattingCache282 }
Write-Output '10 historical highlight and streak checks passed.'

try {
    $normal287=Get-BattingBlock282 $path282 1986 mattd001
    if (!$normal287.Reliable -or $normal287.Note -ne '6 season totals match') { throw 'Season match label' }
    $index287=$script:logCache282.IndexMap
    $difference287=Get-BattingBlock282 $path282 'pitch/1986' frazg001
    if ($difference287.Note -notlike '*(ER)*' -or $difference287.Rows.Count -ne 50) { throw 'Earned run discrepancy' }
    if (![object]::ReferenceEquals($index287,$script:logCache282.IndexMap)) { throw 'Shared year index' }
    $gap287=Get-BattingBlock282 $path282 1981 sofir101
    if ($gap287.Reliable -or $gap287.Rows.Count -ne 42 -or $gap287.Note -notlike '*41 games*') { throw 'Game count difference' }
    $same287=Get-BattingBlock282 $path282 'pitch/2019' diekj001
    if ($same287.Reliable -or $same287.Note -notlike '*Same-day*') { throw 'Same day warning' }
    $missing287=Get-BattingBlock282 $path282 1986 notaplayer
    if ($missing287.Rows.Count -or $missing287.Reliable) { throw 'Missing player index' }
    $after287=Get-BattingBlock282 $path282 1986 mattd001
    if ($after287.Rows.Count -ne 162) { throw 'Year switch' }
    $all287=[Running284]::Lines([string[][]]$after287.Rows,$false)
    $part287=[Splits285]::Total([string[][]]$after287.Rows,[int[]](0..19),$false)
    if ($part287[24] -ne $all287[19][24] -or $part287[9] -ne 22) { throw 'Selected batting totals' }
    $pitch287=(Get-BattingBlock282 $path282 'pitch/1986' clemr001).Rows
    $pTotal287=[Splits285]::Total([string[][]]$pitch287,[int[]](0..3),$true)
    if ($pTotal287[6] -ne '33.1' -or $pTotal287[24] -ne '1.62' -or $pTotal287[23] -ne '4-0') { throw 'Selected pitching totals' }
} finally { Close-BattingCache282 }
Write-Output '9 coverage, index and split checks passed.'

try {
    $bat290=(Get-BattingBlock282 $path282 1986 mattd001).Rows
    $pit290=(Get-BattingBlock282 $path282 'pitch/1986' clemr001).Rows
    if ((Get-TeamCut290 $bat290 1986 NYA 86 162) -ne 86) { throw 'NYA schedule including doubleheaders' }
    if ((Get-TeamCut290 $pit290 1986 BOS 86 161) -ne 18) { throw 'BOS pitching appearances' }
    if ($null -ne (Get-TeamCut290 $pit290 1986 BOS 86 162)) { throw 'Schedule mismatch' }
    if ($null -ne (Get-TeamCut290 $bat290 1986 BOS 86 161)) { throw 'Wrong club' }
    $b290=Get-ProgressTotals290 $bat290 86 $false
    if ($b290.H -ne 123 -or $b290.HR -ne 14 -or $b290.RBI -ne 59 -or $b290.BA -ne '.335') { throw 'Mattingly through 86' }
    $p290=Get-ProgressTotals290 $pit290 18 $true
    if ($p290.IP -ne '145.0' -or $p290.SO -ne 146 -or $p290.ERA -ne '2.48') { throw 'Clemens through 86' }
    if ($null -ne (Get-ProgressTotals290 $bat290 163 $false)) { throw 'Excess appearances' }
    if ((Get-Gap290 IP '10.0' '9.2') -ne '+0.1') { throw 'Innings arithmetic' }
    if ((Get-Gap290 BA '.363' '.335') -ne '+0.028') { throw 'Rate difference' }
    if ((Get-Gap290 H $null 0) -ne '-') { throw 'Missing statistic' }
} finally { Close-BattingCache282 }
Write-Output '10 replay progress checks passed.'

$case291=@{Saved=@{AB=347;HR=18;RBI=84;SO=22};Season=@{AB=677;HR=31;RBI=113;SO=35;H=238};Pitch=$false;Played=86;Length=162}
$b291=Get-Pace291 $case291
if ($b291.Rows.Count -ne 3) { throw 'Omit missing values' }
if ($b291.Rows[0].Cells[1] -ne '31.12' -or $b291.Rows[0].Cells[2] -ne '27.47') { throw 'HR rates' }
if ($b291.Rows[1].Cells[3] -ne 164 -or $b291.Rows[1].Cells[5] -ne '+51') { throw 'Equal AB RBI' }
if ($b291.Rows[2].Impact -ge 0) { throw 'Batter strikeout direction' }
if ($b291.Text -notlike '*Projected 654 AB*') { throw 'Projected AB' }
$case291.Saved.AB=0
if ($null -ne (Get-Pace291 $case291)) { throw 'Zero AB' }
$case291=@{Saved=@{IP='3.1';SO=5;BB=0};Season=@{IP='10.0';SO=9;BB=2};Pitch=$true;Played=1;Length=2}
$p291=Get-Pace291 $case291
if ($p291.Rows[0].Cells[1] -ne '13.50' -or $p291.Rows[0].Cells[3] -ne 15) { throw 'Outs conversion' }
if ($p291.Rows[1].Impact -ne 2) { throw 'Pitcher walks direction' }
if ($p291.Text -notlike '*Small sample*Projected 6.2 IP*') { throw 'Projected innings' }
$case291.Length=0
if ((Get-Pace291 $case291).Text -notlike '*unavailable*') { throw 'Unknown schedule' }
$case291.Season.IP='0.0'
if ($null -ne (Get-Pace291 $case291)) { throw 'Zero historical innings' }
Write-Output '11 pace and workload checks passed.'

foreach ($fn2911 in 'Find-ReplayLines','Get-ReplayStats','Get-OtherStints2911') {
    $node2911=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn2911},$false)
    . ([scriptblock]::Create($node2911.Extent.Text))
}
$script:mode='pitching'
$script:replayBytes=[byte[]]::new(3600)
$fixture2911=@(@('1986',26,'Total','',7,15,'','',33),@('1986',26,'CLE','AL',3,6,'','',12),@('1986',26,'MIN','AL',4,9,'','',21))
foreach ($i2911 in 1,2,3) {
    $at2911=1200*($i2911-1)
    $r2911=$fixture2911[(2-($i2911%2))]
    $script:replayBytes[$at2911+524]=$r2911[4]
    $script:replayBytes[$at2911+525]=$r2911[5]
    $script:replayBytes[$at2911+516]=$r2911[8]
    $script:replayBytes[$at2911+542]=$i2911
}
$pair2911=@('1','2')
$other2911=Get-OtherStints2911 $pair2911 $fixture2911 2 MIN
if ($other2911.Count -ne 1 -or $other2911.CLE.G -ne 1) { throw 'Missing prior CLE replay' }
if ((Get-OtherStints2911 $pair2911 $fixture2911 1 CLE).MIN.G -ne 2) { throw 'Reverse club lookup' }
if ((Get-OtherStints2911 @(1,2,3) $fixture2911 2 MIN).Count) { throw 'Duplicate CLE card' }
if ((Get-OtherStints2911 $pair2911 $fixture2911 2 CLE).Count) { throw 'Wrong active card' }
$script:replayBytes[542]=0
if ((Get-OtherStints2911 $pair2911 $fixture2911 2 MIN).Count) { throw 'Unplayed prior card' }
$script:mode='batting'
$script:replayBytes[932]=80
$script:replayBytes[937]=21
$script:replayBytes[272]=17
$script:replayBytes[2132]=99
$script:replayBytes[2137]=30
$bat2911=@(@('1986',26,'CLE','AL',20,80,0,21),@('1986',26,'MIN','AL',25,99,0,30))
if ((Get-OtherStints2911 $pair2911 $bat2911 2 MIN).CLE.G -ne 17) { throw 'Prior batting stint' }
Write-Output '6 traded player replay checks passed.'

foreach ($fn2912 in 'Merge-Replay2912','Test-Complete2912') {
    $node2912=$cardTree.Find({param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn2912},$false)
    . ([scriptblock]::Create($node2912.Extent.Text))
}
$clubs2912=@{
 CLE=@{G=12;W=6;L=4;IP='77.2';ER=41;H=75;BB=35;SO=18;HR=9;OppAB=299}
 MIN=@{G=1;W=1;L=0;IP='11.1';ER=5;H=12;BB=7;SO=3;HR=3;BF=52;HBP=0;Against='.267'}
}
if (!(Test-Complete2912 $clubs2912 $fixture2911 1986)) { throw 'Verified split' }
if (Test-Complete2912 @{MIN=1;BOS=1} $fixture2911 1986) { throw 'Unmatched split' }
$sum2912=Merge-Replay2912 $clubs2912.Values pitching
if ($sum2912.IP -ne '89.0' -or $sum2912.W -ne 7 -or $sum2912.L -ne 4 -or $sum2912.SO -ne 21) { throw 'Heaton combined counts' }
if ($sum2912.ERA -ne '4.65' -or $sum2912.WHIP -ne '1.449' -or $sum2912.Against -ne '.253') { throw 'Heaton combined rates' }
if ((Get-ProjectedCount SO $sum2912 85 162) -ne '40') { throw 'Use one team schedule' }
$clubs2912.MIN.Against=$null
if ((Merge-Replay2912 $clubs2912.Values pitching).Against) { throw 'Unknown opposing AB' }
$bats2912=@(@{AB=10;H=4;HR=1;BB=0;HBP=0;SF=0;'2B'=0;'3B'=0},@{AB=30;H=6;HR=0;BB=2;HBP=0;SF=0;'2B'=1;'3B'=0})
$batSum2912=Merge-Replay2912 $bats2912 batting
if ($batSum2912.BA -ne '.250' -or $batSum2912.OPS -ne '.636') { throw 'Weighted batting rates' }
Write-Output '7 combined replay checks passed.'

try {
    $m292=Get-BattingBlock282 $path282 1986 mattd001
    $h292=Get-BattingBlock282 $path282 'pitch/1986' heatn001
    $c292=Get-BattingBlock282 $path282 'pitch/1986' clemr001
    if ((Get-Timing292 $m292 9 238)[100] -ne '1986-06-24  (#71)') { throw 'Mattingly hits' }
    if ((Get-Timing292 $m292 12 31)[10] -ne '1986-06-09  (#56)') { throw 'Mattingly homers' }
    if ((Get-Timing292 $c292 11 238)[100] -ne '1986-06-11  (#12)') { throw 'Clemens strikeouts' }
    if ((Get-Timing292 $h292 11 90)[20] -ne '1986-05-27  (#9)') { throw 'Heaton strikeouts' }
    if ($null -ne (Get-Timing292 $h292 11 91)) { throw 'Mismatch timing' }
    if ($null -ne (Get-Timing292 @{Reliable=$false} 11 90)) { throw 'Unreliable order' }
    $ctx292=@{Pitch=$true;Year=1986;Columns=@('Season','Age','Team','W');Saved=@{W=7};Actual=@{W=7}
        Rows=@(@('1984',24,'Total',12),@('1984',24,'A',8),@('1984',24,'B',4),@('1985',25,'C',32),@('1987',27,'D',99))}
    $goals292=@(Get-Targets292 $ctx292 $h292)
    if ($goals292[0].Status -ne 'Reached' -or $goals292[1].Status -ne '3 to go') { throw 'Season target' }
    if ($goals292[2].Goal -ne 33) { throw 'Prior record cutoff' }
    if ($goals292[3].Count -ne 51 -or $goals292[3].Goal -ne 50) { throw 'Career duplicate' }
    $ctx292.Saved.W=32
    if (@(Get-Targets292 $ctx292 $h292)[2].Status -ne 'Tied best') { throw 'Tie' }
    $ctx292.Saved.W=33
    if (@(Get-Targets292 $ctx292 $h292)[2].Status -ne 'New best') { throw 'Record' }
} finally { Close-BattingCache282 }
Write-Output '11 replay milestone and historical timing checks passed.'

try {
    $m293=(Get-BattingBlock282 $path282 1986 mattd001).Rows
    $h293=(Get-BattingBlock282 $path282 'pitch/1986' heatn001).Rows
    $a293=@(Get-Rolling293 $m293 $false 7)
    if ($a293.Count -ne 156 -or $a293[-1].Values.OPS -ne '1.096') { throw 'Mattingly rolling OPS' }
    if ($a293[30].Values.OPS -ne '1.448' -and $a293[30].Values.OPS -ne '1.449') { throw 'Hot stretch' }
    if (@(Get-Rolling293 $m293 $false 15).Count -ne 148) { throw '15 appearances' }
    if (@(Get-Rolling293 $h293 $true 30).Count -ne 4) { throw '30 appearances' }
    if (@(Get-Rolling293 $h293 $true 7)[10].Values.ERA -ne '2.25') { throw 'Heaton best ERA' }
    if (@(Get-Rolling293 $h293 $true 34).Count) { throw 'Incomplete window' }
} finally { Close-BattingCache282 }
$dir293=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
try {
    $test293=@{Pitch=$true;Saved=@{G=3;IP='9.2';H=7;R=4;ER=3;BB=2;SO=8;HR=1}}
    $points293=Save-Point293 $test293 'sample' $dir293
    $test293.Saved=@{G=10;IP='30.0';H=28;R=11;ER=9;BB=8;SO=27;HR=3}
    $points293=Save-Point293 $test293 'sample' $dir293
    $delta293=Get-Delta293 $points293['10'] $points293['3'] $true
    if ($delta293.IP -ne '20.1' -or $delta293.SO -ne 19 -or $delta293.ERA -ne '2.66') { throw 'Saved pitching difference' }
    if (Get-Delta293 $points293['10'] $points293['2'] $true) { throw 'Missing snapshot' }
    if ((Save-Point293 $test293 'other' $dir293).ContainsKey('3')) { throw 'Replay isolation' }
    $test293.Saved.G=4
    if ((Save-Point293 $test293 'sample' $dir293).ContainsKey('10')) { throw 'Reset detection' }
    $testBat293=@{G=7;AB=20;R=3;H=8;'2B'=2;'3B'=0;HR=1;RBI=3;BB=0;SO=3;SB=1;CS=0;HBP=0;SF=0}
    $zero293=@{}
    foreach ($field293 in $testBat293.Keys) { $zero293[$field293]=0 }
    if ((Get-Delta293 $testBat293 $zero293 $false).OPS -ne '1.050') { throw 'Saved batting OPS' }
} finally { if ([IO.Directory]::Exists($dir293)) { [IO.Directory]::Delete($dir293,$true) } }
Write-Output '11 performance trend checks passed.'

try {
    $case294=@{Name='Neal Heaton';Pitch=$true;Year=1986;Retro='heatn001';Saved=@{G=13;W=7;SO=21;SV=0};Actual=@{G=33;W=7;SO=90;SV=1}}
    $block294=Get-BattingBlock282 $path282 'pitch/1986' heatn001
    $lines294=@(Read-Stories294 $case294 $null)
    if ($lines294.Count -ne 2 -or $lines294[0].Text -notlike '*13 appearances*7 wins*with 3 in 1986*') { throw 'Combined Heaton comparison' }
    if ($lines294[1].Text -notlike '*5 wins*1986-08-27*#26*') { throw 'Heaton historical timing' }
    $case294.Actual.W=8
    if (@(Get-ReplayStories294 $case294 $block294 $null).Count -ne 1) { throw 'Mismatched decisions' }
    $case294.Saved.G=34
    if (@(Get-ReplayStories294 $case294 $block294 $null).Count) { throw 'Past historical season' }
    $case294=@{Name='Don Mattingly';Pitch=$false;Year=1986;Retro='mattd001';Saved=@{G=86;RBI=84;H=126;HR=18};Actual=@{G=162;RBI=113;H=238;HR=31}}
    $lines294=@(Read-Stories294 $case294 $null)
    if ($lines294[0].Text -notlike '*84 RBI*with 59*') { throw 'Mattingly RBI comparison' }
    if ($lines294[1].Text -notlike '*75 RBI*1986-08-01 #2*#104*') { throw 'Doubleheader timing' }
    if (@(Get-ReplayStories294 $case294 @{Reliable=$false} $null).Count) { throw 'Uncertain order' }
    $case294.Saved.G=14
    $double294=@{}
    foreach ($key294 in $testBat293.Keys) { $double294[$key294]=2*$testBat293[$key294] }
    $pts294=@{'0'=$zero293;'7'=$testBat293;'14'=$double294}
    $form294=@(Get-ReplayStories294 $case294 $null $pts294)
    if ($form294[0].Text -notlike '*8 for 20*1.050*previous 7*1.050*') { throw 'Consecutive windows' }
    $pts294.Remove('7')
    if (@(Get-ReplayStories294 $case294 $null $pts294).Count) { throw 'Missing endpoint' }
    $nav294=New-InsightState242 'stories' $lines294 $null 'test'
    if ((Format-Insight242 $nav294 1) -notlike '*75 RBI*') { throw 'Story navigation' }
} finally { Close-BattingCache282 }
Write-Output '10 dynamic replay narrative checks passed.'

# Synthetic two-club ledger with one scheduled game and an inactive roster.
$p295=[byte[]]::new(3600)
$t295=[byte[]]::new(3000)
$d295=[byte[]]::new(15000)
$s295=[byte[]]::new(200)
$s295[0]=1; $s295[1]=2; $s295[5]=4; $s295[6]=3
foreach ($n295 in 0,1,2) {
    $t295[1000*$n295+101]=$n295+1
    $i295=1200*$n295
    $p295[$i295+49]=194; $p295[$i295+50]=7
    if ($n295 -eq 2) { continue }
    $p295[$i295+272]=1; $p295[$i295+81]=4; $p295[$i295+86]=1
    $p295[$i295+542]=1; $p295[$i295+543]=1; $p295[$i295+561]=27
    $p295[$i295+368]=1
    $p295[$i295+726]=1; $d295[5000*$n295+4317]=27
}
$p295[550]=1; $p295[1751]=1; $p295[274]=1; $p295[1754]=1
$a295=Measure-League295 $p295 $t295 $d295 $s295
if (!$a295.Balanced -or $a295.Active -ne 2 -or $a295.Used -ne 2) { throw 'Scheduled ledger' }
if ($a295.FieldOuts -ne 54) { throw 'Defensive offsets' }
if ((Measure-League295 $p295 $t295 $null $null).Valid) { throw 'Missing schedule' }
$s295[1]=1
if ((Measure-League295 $p295 $t295 $null $s295).Valid) { throw 'Self matchup' }
$s295[1]=2
$p295[1249]=195
if ((Measure-League295 $p295 $t295 $null $s295).Years -ne 2) { throw 'Mixed years' }
$p295[1742]=2
if ((Measure-League295 $p295 $t295 $null $s295).MixedRoles -ne 1) { throw 'Pitching roles' }
$p295[1742]=1; $p295[1754]=2
if ((Measure-League295 $p295 $t295 $null $s295).Delta[0] -ne -1) { throw 'Runs mismatch' }
$p295[1754]=1; $t295[103]=1
if ((Measure-League295 $p295 $t295 $null $s295).Duplicates -ne 1) { throw 'Repeated roster slot' }
$t295[103]=2
if ((Measure-League295 $p295 $t295 $null $s295).Shared -ne 1) { throw 'Shared roster record' }
$t295[103]=4
if ((Measure-League295 $p295 $t295 $null $s295).Bad -ne 1) { throw 'Invalid roster reference' }
$t295[103]=0; $p295[2672]=1
if ((Measure-League295 $p295 $t295 $null $s295).Outside -ne 1) { throw 'Unscheduled player' }
$reject295=$false
try { Measure-League295 ([byte[]]::new(1199)) $t295 $null $null } catch { $reject295=$true }
if (!$reject295) { throw 'Truncated file' }
Write-Output '12 replay league diagnostic checks passed.'

$p295[2672]=0
$fullBlock=Measure-League295 $p295 $t295 ([byte[]]($d295[0..9334])) $s295
if ($fullBlock.FieldOuts -ne 54 -or $fullBlock.MissingBlocks -ne 0) { throw 'Short file with complete position arrays' }
$shortBlock=Measure-League295 $p295 $t295 ([byte[]]($d295[0..9333])) $s295
if ($shortBlock.FieldOuts -ne 27 -or $shortBlock.MissingBlocks -ne 1) { throw 'Partial position array' }
$p295[746]=86; $d295[4321]=78; $d295[4322]=8
$positions=Measure-League295 $p295 $t295 $d295 $s295
if ($positions.PositionTotals[2] -ne 2126 -or $positions.PositionTotals[0] -ne 54) { throw 'Separate pitcher and first base outs' }
Write-Output '3 fielding coverage checks passed.'

if ($shortBlock.Coverage -ne 'Incomplete') { throw 'Missing fielding coverage' }
if ($positions.Uniform -ne 1) { throw 'Uneven position coverage' }
$p295[754]=7; $d295[4229]=5
foreach ($i296 in 0,1) {
    foreach ($j296 in 1..8) {
        $p295[1200*$i296+726+10*$j296]=1
        $d295[5000*$i296+4317+2*$j296]=27
        $d295[5000*$i296+4318+2*$j296]=0
    }
}
$a296=Measure-League295 $p295 $t295 $d295 $s295
if ($a296.Coverage -ne 'Outs reconcile' -or $a296.PitchMatch -ne 2) { throw 'Complete fielding coverage' }
if ($a296.Great -ne 7 -or $a296.Poor -ne 5) { throw 'First base play counters' }
foreach ($j296 in 1..8) { $d295[4317+2*$j296]=26; $d295[9317+2*$j296]=28 }
$a296=Measure-League295 $p295 $t295 $d295 $s295
if ($a296.Gap -ne 0 -or $a296.Largest -ne 1 -or $a296.Coverage -ne 'Review required') { throw 'Offsetting club differences' }
if (!$a296.Balanced -or $a296.PitchMatch -ne 0) { throw 'Separate pitching and fielding status' }
Write-Output '6 club defense and play counter checks passed.'

$base2100=@{Balanced=$true;Years=1;Starts=2186;Wins=1093;Losses=1093;AB=74973;H=19450;BB=7997;HBP=432;SF=621;SH=844;TB=29718;Runs=10158;ER=9155;Outs=58699}
$env2100=Get-Environment2100 $base2100
if (!$env2100.Ready -or $env2100.PA -ne 84867) { throw 'Replay PA' }
if ([math]::Abs($env2100.RPW-9.970265325) -gt 0.000001) { throw 'Runs per win' }
if ([math]::Abs($env2100.OBP-0.331802) -gt 0.000001 -or [math]::Abs($env2100.SLG-0.396383) -gt 0.000001) { throw 'Batting environment' }
if ([math]::Abs($env2100.ERA-4.211060) -gt 0.000001 -or [math]::Abs($env2100.WHIP-1.402767) -gt 0.000001) { throw 'Pitching environment' }
if ([math]::Abs($env2100.Pool-450.316) -gt 0.000001 -or [math]::Abs($env2100.Position-256.68012) -gt 0.000001) { throw 'Replacement allocation' }
if ([math]::Abs(($env2100.PositionRate*84867/600+$env2100.PitchRate*58699/27)/$env2100.RPW-450.316) -gt 0.000001) { throw 'Replacement conservation' }
if ([math]::Abs((Get-RunContext2100 5 1.1 0.9)-4.95) -gt 0.000001) { throw 'League and park multipliers' }
foreach ($key2100 in 'Balanced','Years','Wins','Outs','AB','Runs') {
    $bad2100=$base2100.Clone()
    $bad2100[$key2100]=0
    if ($key2100 -eq 'Years') { $bad2100.Years=2 }
    if ((Get-Environment2100 $bad2100).Ready) { throw "Expected withheld model for $key2100" }
}
if (!$a295.Environment.Ready -or $a295.Environment.PA -ne 8) { throw 'Roster to model integration' }
Write-Output '14 replay WAR foundation checks passed.'

$test2101=@{G=86;AB=351;H=127;'2B'=27;'3B'=0;HR=19;BB=36;HBP=0;SF=6;SH=0;SB=0;CS=0;GIDP=9;R=0;RBI=0;IBB=0;SO=0}
$model2101=$env2100.Clone()
$model2101.BatPerPA=16279.01/84867
$model2101.StealPerPA=9.0/84867
$one2101=Measure-Offense2101 $test2101 $model2101
if ($one2101.PA -ne 393) { throw 'Offensive PA' }
if ([math]::Abs($one2101.Bat-29.245564) -gt 0.00001) { throw 'Batting runs' }
if ([math]::Abs($one2101.Steal+0.041677) -gt 0.00001) { throw 'Steal runs' }
if ([math]::Abs($one2101.Credit-11.850936) -gt 0.00001) { throw 'Replacement runs' }
if ([math]::Abs($one2101.Wins-4.117726) -gt 0.00001) { throw 'Offensive wins' }
$other2101=$test2101.Clone()
$other2101.GIDP=0
if ((Measure-Offense2101 $other2101 $model2101).Wins -ne $one2101.Wins) { throw 'GIDP exclusion' }
$other2101.SB=15; $other2101.CS=5
$two2101=Measure-Offense2101 $other2101 $model2101
if ([math]::Abs($two2101.Steal-$one2101.Steal-1) -gt 0.00001) { throw 'Stealing weights' }
$joined2101=Merge-Replay2912 @($test2101,$other2101) batting
if ([math]::Abs((Measure-Offense2101 $joined2101 $model2101).Wins-$one2101.Wins-$two2101.Wins) -gt 0.00001) { throw 'Combined offense' }
if (Measure-Offense2101 $test2101 @{Ready=$false}) { throw 'Disabled model' }
$other2101.H=1
if (Measure-Offense2101 $other2101 $model2101) { throw 'Invalid singles' }
$other2101.Remove('CS')
if (Get-Events2101 $other2101) { throw 'Incomplete line' }
if ([math]::Abs($a295.Environment.BatPerPA-0.1375) -gt 0.00001) { throw 'League event baseline' }
Write-Output '12 offensive replay WAR checks passed.'

$pm2102=$env2100.Clone()
$pm2102.PitchContext=New-PitchContext2102 58699 10158 30313 5015 12041 2164
$starter2102=@{G=17;GS=17;IP='134.2';R=33}
$closer2102=@{G=25;GS=0;IP='23.1';R=0}
$ace2102=Measure-Pitch2102 @($starter2102) $pm2102
$save2102=Measure-Pitch2102 @($closer2102) $pm2102
if ($ace2102.Outs -ne 404 -or $save2102.Outs -ne 70) { throw 'Pitching outs' }
if ([math]::Abs($ace2102.Wins-4.870549) -gt 0.00001) { throw 'Clemens estimate' }
if ([math]::Abs($save2102.Wins-1.517644) -gt 0.00001) { throw 'Righetti estimate' }
$heaton2102=Measure-Pitch2102 @(@{G=12;GS=12;IP='77.2';R=47},@{G=2;GS=2;IP='12.1';R=8}) $pm2102
if ($heaton2102.Outs -ne 270 -or [math]::Abs($heaton2102.Wins+0.049310) -gt 0.00001) { throw 'Combined Heaton estimate' }
$combined2102=Measure-Pitch2102 @($starter2102,$closer2102) $pm2102
if ([math]::Abs($combined2102.Wins-$ace2102.Wins-$save2102.Wins) -gt 0.000001) { throw 'Role change across stints' }
$mix2102=Measure-Pitch2102 @(@{G=3;GS=2;IP='10.0';R=4}) $pm2102
if (!$mix2102.Mixed -or $mix2102.Role -ne 0) { throw 'Mixed role neutrality' }
if ((New-PitchContext2102 700 80 299 30 401 50).Adjusted) { throw 'Small sample' }
if (Measure-Pitch2102 @(@{G=1;GS=0;IP='1.3';R=0}) $pm2102) { throw 'Invalid innings' }
if (Measure-Pitch2102 @(@{G=1;GS=2;IP='1.0';R=0}) $pm2102) { throw 'Invalid starts' }
if ((Measure-Pitch2102 @(@{G=1;GS=0;IP='0.0';R=2}) $pm2102).Net -ne -2) { throw 'Zero outs' }
if (Measure-Pitch2102 @($starter2102) @{Ready=$false}) { throw 'Unavailable league' }
if (!$a295.Environment.PitchContext -or $a295.Environment.PitchContext.Outs -ne 54) { throw 'Pitch ledger integration' }
$pc2102=$pm2102.PitchContext
if ([math]::Abs($pc2102.Starter*30313+$pc2102.Relief*12041) -gt 0.000001) { throw 'Role balance' }
Write-Output '13 pitching WAR checks passed.'

$dm2103=@{Ready=$true;RPW=9.970265325;FieldRows=@{};Positions=@{}}
$dm2103.Positions[2]=@{Outs=58358;Ch=21357;E=179;Net=-30}
$dm2103.Positions[5]=@{Outs=58358;Ch=10621;E=386;Net=136}
$dm2103.FieldRows[1]=@{2=@{Outs=2126;Ch=799;E=5;Net=2}}
$dm2103.FieldRows[2]=@{5=@{Outs=2081;Ch=377;E=8;Net=32}}
$first2103=Measure-Defense2103 @(1) $dm2103
$short2103=Measure-Defense2103 @(2) $dm2103
if (!$first2103 -or $first2103.Summary -ne '1B 708.2 IP') { throw 'Fielding innings' }
if ([math]::Abs($first2103.Errors-1.187676) -gt 0.00001) { throw 'Errors per chance' }
if ([math]::Abs($first2103.Plays-1.082518) -gt 0.00001) { throw 'Net plays per out' }
if ([math]::Abs($first2103.Position+5.832647) -gt 0.00001) { throw 'First base adjustment' }
if ([math]::Abs($first2103.Wins+0.357308) -gt 0.00001) { throw 'First base value' }
if ([math]::Abs($short2103.Wins-1.735128) -gt 0.00001) { throw 'Shortstop value' }
$pair2103=Measure-Defense2103 @(1,2) $dm2103
if ([math]::Abs($pair2103.Wins-$first2103.Wins-$short2103.Wins) -gt 0.000001) { throw 'Combined defense' }
if (Measure-Defense2103 @(1,1) $dm2103) { throw 'Duplicate card' }
if (Measure-Defense2103 @(1,3) $dm2103) { throw 'Missing card' }
if (Measure-Defense2103 @(1) $a295.Environment) { throw 'Pitcher only' }
if (Measure-Defense2103 @(1) $shortBlock.Environment) { throw 'Incomplete data' }
$dm2103.Positions[2].Ch=0
if (Measure-Defense2103 @(1) $dm2103) { throw 'Zero chances' }
Write-Output '12 defensive WAR checks passed.'

$dm2103.Positions[2].Ch=21357
$model2101.FieldRows=$dm2103.FieldRows
$model2101.Positions=$dm2103.Positions
$bat2104=Get-Values2104 batting $test2101 $null @(1) $model2101
if ((Format-Wins2104 $bat2104.bWAR) -ne '3.8') { throw 'Mattingly combined WAR' }
if ((Format-Wins2104 $bat2104.dWAR) -ne '-0.4') { throw 'Mattingly defense' }
if ([math]::Abs($bat2104.bWAR-$one2101.Wins-$first2103.Wins) -gt 0.00001) { throw 'Premature rounding' }
if ((Get-Values2104 batting $test2101 $null @(3) $model2101).Count) { throw 'Missing fielding coverage' }
if ((Get-Values2104 batting $test2101 $null @(1,1) $model2101).Count) { throw 'Repeated card' }
$dm2103.FieldRows[3]=@{2=$dm2103.FieldRows[1][2];5=$dm2103.FieldRows[2][5]}
$field2104=Get-Values2104 fielding $null $null @(3) $dm2103
if ($field2104.Primary -ne '1B') { throw 'Primary position' }
if ([math]::Abs($field2104.dWAR-$pair2103.Wins) -gt 0.00001) { throw 'Multiple positions' }
$p2104=Get-Values2104 pitching $null @($starter2102,$closer2102) @() $pm2102
if ($p2104.bWAR -ne $combined2102.Wins -or $p2104.ContainsKey('dWAR')) { throw 'Pitching roles' }
if ((Format-Wins2104 $heaton2102.Wins) -ne '0.0') { throw 'Negative zero' }
if ((Format-Wins2104 $ace2102.Wins) -ne '4.9') { throw 'Starter grid' }
if ((Format-Wins2104 $save2102.Wins) -ne '1.5') { throw 'Reliever grid' }
if ((Get-Values2104 pitching $null @($starter2102) @() @{Ready=$false}).Count) { throw 'Unavailable model' }
Write-Output '12 replay WAR grid checks passed.'

& {
    $previous21041=$script:timer
    try {
        $form=@{IsDisposed=$false;Disposing=$false}
        $script:timer=[pscustomobject]@{Enabled=$true}
        $script:timer | Add-Member ScriptMethod Stop { $this.Enabled=$false }
        $script:timer | Add-Member ScriptMethod Start { $this.Enabled=$true }
        function Show-WarDetails21041 {
            if ($script:timer.Enabled) { throw 'Unexpected refresh during WAR dialog' }
            if ($fail21041) { throw 'Simulated close failure' }
        }
        $fail21041=$false
        Show-War2102
        if (!$script:timer.Enabled) { throw 'Timer failed to resume' }
        $script:timer.Enabled=$false
        Show-War2102
        if ($script:timer.Enabled) { throw 'Disabled timer restarted' }
        $script:timer.Enabled=$true
        $fail21041=$true
        try { Show-War2102; throw 'Missing simulated failure' }
        catch { if ($_.Exception.Message -ne 'Simulated close failure') { throw } }
        if (!$script:timer.Enabled) { throw 'Timer lost after failure' }
    } finally { $script:timer=$previous21041 }
}
if ((Get-Command Show-WarDetails21041).Definition.Contains('$summary=')) { throw 'Card summary shadowed' }
Write-Output '4 replay WAR dialog checks passed.'

if ((Get-Balance2105 Test @(1.2,-1.2) 0 0) -notlike '*Balanced') { throw 'Zero balance' }
if ((Get-Balance2105 Test @(1.2,-1.199) 0 0) -notlike '*Review') { throw 'Hidden rounding drift' }
if ((Get-Balance2105 Test @(1) 1 1) -notlike '*unavailable*') { throw 'Incomplete pool' }
if ((Get-Calibration2105 @() @{Ready=$false}) -notlike 'Unavailable*') { throw 'Invalid league' }
$cal2105=(Get-Calibration2105 @(@{Bat=$test2101;Pitch=@{}}) $model2101) -join ' '
if ($cal2105 -notlike '*Offense | 1 cards*Review*') { throw 'Partial offense sample' }
$pit2105=(Get-Calibration2105 @(@{Bat=@{};Pitch=$starter2102}) $pm2102) -join ' '
if ($pit2105 -notlike '*Pitching | 1 cards*Role runs*') { throw 'Pitching sample' }
Write-Output '6 replay WAR calibration checks passed.'

$cols2106='Season','Age','Team','bWAR'
$rows2106=@(@('1984',20,'AAA','7.0'),@('1984',20,'BBB','-2.0'),@('1984',20,'Total','5.0'),@('1987',23,'AAA','9.0'))
$x2106=Get-Pace2106 3 81 162 $true 1986 '4.0' $rows2106 $cols2106
if (!$x2106.Best -or $x2106.Peak -ne 5 -or $x2106.Wins -ne 6 -or $x2106.Actual -ne 4) { throw 'WAR pace prior totals' }
if (Get-Pace2106 2 31 162 $true 1986 '' @() $cols2106) { throw 'Early WAR pace' }
if (Get-Pace2106 2 82 162 $false 1986 '' @() $cols2106) { throw 'Unknown schedule' }
if (Get-Pace2106 $null 82 162 $true 1986 '' @() $cols2106) { throw 'Missing WAR' }
if ((Get-Pace2106 -1 154 154 $true 1986 '' @() $cols2106).Label -ne 'Final') { throw 'Completed season' }
if ((Get-Pace2106 2 32 160 $true 1986 '' $rows2106 $cols2106).Best) { throw 'Early career claim' }
if ((Get-Pace2106 2.5 81 162 $true 1986 '' $rows2106 $cols2106).Best) { throw 'Tied peak' }
if ((Get-Pace2106 0 81 162 $true 1986 '' @() $cols2106).Text -notlike '*0.0*') { throw 'Zero pace' }
if ((Format-Wins2104 (Get-Pace2106 2.261026 83 161 $true 1986 '5.6' @() $cols2106).Wins) -ne '4.4') { throw 'Smith WAR pace' }
Write-Output '9 replay WAR projection checks passed.'

$demo2107=@(
    @{Group='trade';Name='Player A';Club=1;Code='CLE';League=2;Id=1;Arm=@{Wins=1.25;Outs=233}}
    @{Group='trade';Name='Player A';Club=2;Code='MIN';League=2;Id=2;Arm=@{Wins=-0.25;Outs=37}}
    @{Group='third';Name='Player A';Club=3;Code='BOS';League=2;Id=3;Arm=@{Wins=1.001;Outs=22}}
    @{Group='fourth';Name='Player B';Club=4;Code='STL';League=1;Id=4;Off=@{Wins=0.53;PA=326};Def=@{Wins=1.74}}
    @{Group='fifth';Name='Player C';Club=4;Code='STL';League=1;Id=5;Off=@{Wins=4;PA=400}}
)
$ranks2107=@(Get-Ranks2107 $demo2107 1 -1 0)
if ($ranks2107.Count -ne 2 -or $ranks2107[0].Id -ne 3) { throw ("Raw rank or duplicate identity. Expected 3=1.001 then 1=1. Received $($ranks2107.Count) rows: "+(@(foreach ($item21071 in $ranks2107) { "$($item21071.Id)=$($item21071.Score)" }) -join ', ')) }
if ($ranks2107[1].Score -ne 1 -or $ranks2107[1].Outs -ne 270) { throw 'Combined pitching rank' }
if ((Get-Ranks2107 $demo2107 1 2 1).Score -ne 1.25) { throw 'Team stint' }
if (@(Get-Ranks2107 $demo2107 1 1 0).Count) { throw 'League filter' }
if (@(Get-Ranks2107 $demo2107 0 -1 0).Count -ne 1) { throw 'Missing defense' }
if ((Get-Ranks2107 $demo2107 2 1 0).Score -ne 1.74) { throw 'Defense rank' }
if (@(Get-Ranks2107 $demo2107 3 -1 0)[0].Player -ne 'Player B') { throw 'MVP ranking' }
if (@(Get-Ranks2107 $demo2107 4 -1 0)[0].Id -ne 3) { throw 'Cy Young ranking' }
$many2107=@(foreach ($n2107 in 1..12) { @{Group="c$n2107";Name="P$n2107";Club=1;Code='CLE';League=2;Id=$n2107;Arm=@{Wins=$n2107;Outs=15}} })
if (@(Get-Ranks2107 $many2107 4 -1 0).Count -ne 10) { throw 'Shortlist length' }
if (@(Get-Ranks2107 $demo2107 '1' '-1' '0').Count -ne 2) { throw 'Text filter conversion' }
if ((Get-Ranks2107 $demo2107 1 -1 2).Score -ne -0.25) { throw 'Negative team value' }
if ($ranks2107[1].Clubs -ne 'CLE + MIN') { throw 'Trade labels' }
Write-Output '12 replay leaderboard checks passed.'

foreach ($sample21073 in @(@(1024,700,19,16),@(1366,728,24,21),@(2048,1140,29,23),@(4096,2280,55,43))) {
    $size21073=Get-LeaderLayout21073 @sample21073
    if ($size21073.Width -ge $sample21073[0] -or $size21073.Height -ge $sample21073[1]) { throw 'Leaderboard window bounds' }
    if ($size21073.Row -lt ($sample21073[2]+12) -or $size21073.Header -le $size21073.Row) { throw 'Leaderboard line spacing' }
}
Write-Output '4 leaderboard sizing scenarios passed.'

$arms2108=@(Get-Ranks2107 $demo2107 5 -1 0)
if ($arms2108.Count -ne 2 -or $arms2108[0].Score -ne 4) { throw 'Offense-only eligibility' }
$fixture2108=@{Ready=$true;RPW=10.0;Positions=@{};FieldRows=@{}}
$fixture2108.Positions[5]=@{Ch=100;E=2;Net=0;Outs=540}
$clubs2108=@{}; $owners2108=@{}
foreach ($i2108 in 1,2) {
    $owners2108[$i2108]=$i2108
    $clubs2108[$i2108]=[int[]]::new(10)
    $clubs2108[$i2108][9]=270
    $clubs2108[$i2108][1]=270
    $fixture2108.FieldRows[$i2108]=@{5=@{Ch=50;E=(2*$i2108-2);Net=0;Outs=270}}
}
$pm2108=@{Ready=$true;RPW=10.0;PitchRate=0.9;PitchContext=(New-PitchContext2102 540 90 0 0 0 0)}
$pm2108.Support2108=Get-Support2108 $fixture2108 $owners2108 $clubs2108
$line2108=@{G=2;GS=2;IP='9.0';R=4;Record2108=1}
$other2108=$line2108.Clone()
$other2108.Record2108=2
$a2108=Measure-Pitch2102 @($line2108) $pm2108
$b2108=Measure-Pitch2102 @($other2108) $pm2108
if (!$a2108.AdjustedDefense -or [math]::Abs($a2108.Support+0.07) -gt 0.000001) { throw 'Positive defensive support' }
if ([math]::Abs($b2108.Support-0.07) -gt 0.000001) { throw 'Negative defensive support' }
$pair2108=Measure-Pitch2102 @($line2108,$other2108) $pm2108
if ([math]::Abs($pair2108.Wins-$a2108.Wins-$b2108.Wins) -gt 0.000001 -or $pair2108.Support -ne 0) { throw 'Team changes' }
$other2108.Record2108=9
if ((Measure-Pitch2102 @($line2108,$other2108) $pm2108).AdjustedDefense) { throw 'Unknown club' }
$clubs2108[1][1]=200
if (Get-Support2108 $fixture2108 $owners2108 $clubs2108) { throw 'Club innings gap' }
Write-Output '6 defensive support and offense leaderboard checks passed.'

$pool2109=@{Position=2;Pitching=1;Pool=3}
if ((Get-PoolCheck2109 @(1,1) @(1) @(0) $pool2109 0) -notlike '*Balanced') { throw 'Pool balance' }
if ((Get-PoolCheck2109 @(2.1) @(0.9) @(0) $pool2109 0) -notlike '*Review') { throw 'Offsetting drift' }
if ((Get-PoolCheck2109 @(2) @(1) @() $pool2109 0) -notlike '*unavailable*') { throw 'Missing fielders' }
foreach ($sample2109 in @(@('Pitching',60),@('Offensive',100),@('Defensive',300))) {
    if ((Get-Sample2109 $sample2109[0] ($sample2109[1]-1)) -notlike 'Small*') { throw 'Early sample' }
    if ((Get-Sample2109 $sample2109[0] $sample2109[1]) -like 'Small*') { throw 'Threshold sample' }
}
$trade2109=@(foreach ($i2109 in 1..3) {
    @{Group='trade';Id=$i2109;Name='Test';Club=$i2109;League=$i2109;Code="T$i2109";Off=@{Wins=0.5;PA=32};Def=@{Wins=-0.25}}
})
$total2109=Get-Ranks2107 $trade2109 0 -1 0
if ($total2109.Score -ne 0.75 -or $total2109.PA -ne 96) { throw 'Three team WAR' }
if ((Get-Ranks2107 $trade2109 0 2 0).Score -ne 0.25) { throw 'League stint WAR' }
if ((Measure-Defense2103 @(1,2) $fixture2108).FieldOuts -ne 540) { throw 'Field workload' }
Write-Output '12 WAR pool, workload and trade checks passed.'
