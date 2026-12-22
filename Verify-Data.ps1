$ErrorActionPreference='Stop'
$files=@{
    'season-stories.zip'='5365e9b05cb458217a0d63528b0b8ec7a605ead0eb595b955f293091e3273a84'
    'Check Installation.cmd'='9a4a2a3dfe53839412c4ef50652f95045a8d91548c3aa039dd31d11737d2e6e2'
    'Test-Stability.ps1'='2ffb8c042a0e90acf9aba94f1b0ccbe683b81b4476f03187e0d3d5caae1f6e03'
    'team-themes.json'='3548321809c693646919f8450204474f9511d4316089e0ddd6bd0a9bb7fd1735'
    'Test-DataFolder.ps1'='b504d802d9b1fac3dbc83ea38dc30bafe64a32a7ed3c6e075653109a75db16fe'
    'DataFolder.ps1'='dea39d5713df55b962e415a6ea4438f5e891cdb2fedf731e42a1890a250a6765'
    'Trophies.png'='ef7b3bee825911a853b397cd380489ee7eb600240c734c03c6d3809acf93809d'
    'league-titles.json'='b2b41fecc0f50d7800345ad50578add1810eb63785b9357de27f9bac9cc5f320'
    'field-extras.json'='401c40b74de86e8bc4e2115fe21041934733587f9574f2c12fa76572c0205308'
    'world-series.json'='78bd69b374cb9059ae681a5336ceedd1aa2fec9fc10e8023866de6c6ac5e4afa'
    'season-highlights.zip'='e818490abc053dcd03506e4214234dadbc69e23f882897d1ba062c85c2b4d489'
    'uniforms.json'='db3b57b127d232ed0273c0af8b1c07864b459647e69ba7e497e2f70b40a0756b'
    'profiles.zip'='cff4c5d30f453d7c9040b3115a89df7671797bb7504c26e1ee3fee90efe27c3e'
    'league-ranks.zip'='7c9f06627406fcd0e721906f98e7cfd5fad8a90c080ab43ea11c056601da6b36'
    'Launch.ps1'='219adb9f42ac29853f05a3e0932533278abd2390f1ef469aa83128ccad57eef9'
    'teams.json'='11d3a3cf91ba8093dc23a73a57ae0ce22c36d6a7c51a2e0e921fc3f7091ea3a5'
    'Retrosheet-credit.txt'='e6e640f9c819fed4e6603d134a9c82ee14421768d5dd86606c71602a71bf9146'
    'history.zip'='f4372cae7c10b00a6d5c1e40237b094dcb0c849ccc815afd085f42460d45f686'
    'Start.cmd'='669a801b69305cf758560ea5bc74cd0e37d93e4f060135672da66c702102e66a'
    'CardHeading.ps1'='1b1d72f8e42dc36dbb2aa48ec1bcd130517fd2dc71f2b6aba74bccea089f7954'
    'Card.ps1'='a37f7bbeef4f2523e6f5f1429991e147c1c43e771769944b95e441a54afcc7f9'
    'milestones.zip'='91a102c7c52d6fa149ade766d5cca4d13c31ff2233eb5eb2f3453fca0d6fd62b'
    'honors.zip'='5d8610af5cedad2d0e3a6bf0e16443e1a4d1ae177e0e950f16dc5c3eed5a1479'
    'AwardIcons.png'='02f5dd5688aee46b78fd1753cc30c1b1b2e7138c892cc516f7edaa9d99dc9a77'
    'WindowOnly.ps1'='6bf43f4e0026b8633b3e815e3bb1875cb29bccf5fdcbee5ddc6ad2786f320fbd'
    'Start Career Card.vbs'='50a8b04c596d34de932775cb559fb3e123ea5e3c4e2b9389567a191b119d0aab'
    'Uniform-sources.txt'='2150dcf68c9c21b0fe3899fb93207296c7b3d45b21e276d27dcdf116ef3b860a'
    'transactions.zip'='1da3e59e8cac5c2f73305c9cd10eb3b9c599a0065c4c7f9be2b6840c92acd2f8'
    'bio-extras.json'='5a554982d8901a364cffc4be57155bd3a3300493e9eee7a381001a52a41e74f6'
    'Coverage.csv'='bb9f105d56bef9f1e2e973141439159779adcea28dbc48faabbaa148cb6d3c1f'
    'bio-notes.zip'='9d5ba0365de752d3e462104dacf4f3e85278c0ce40faae80978d77b6036f6ea9'
    'rank-summaries.zip'='a4dc3e46f7bdc07840438490ca610d2d6d6ae88d408b868fd6b8e241e525cca7'
    'career-teams.zip'='d752de13b3fa852be8955d59064681553551a2993d38511ed743901d53ef7ef2'
    'award-voting.zip'='f7c04cce1089514a07e3280c47a6965656c262c1f6782ce56744231d5cf5521d'
    'championship-clubs.json'='ad776ae6fc0517c532732b7035f3854a95a451c8e9d0636e35013ae507b08dc1'
    'historical-aliases.json'='1d898ac39e6813ef32f76c673519db1d3a94f127c0289ba96f5b9a43e3ab094b'
    'postseason.zip'='479291d30b388c05ffde5156146e2cd1b8bb1a040e6ff7034e336d05f09ccb93'
    'two-way-seasons.json'='db7b99cee7917edf82c9d51918737136ff393545a0b29e4ce534575eaf3feb9c'
    'WAR-audit.txt'='ac826490ea8339256b1eac109fe5ca04478f3f2b08e5a82b2379847b87c61ad0'
    'WAR-review.csv'='801b42b951b040ee9f85ed074ab483d4efe0759b977ef04745e3af91f717822e'
    'nicknames.json'='4d16fc33cddba05a50d4fe654b830323a94b220b4cfb99525b1d3480b6bec615'
    'Nickname-sources.txt'='bc4281d0fd50fcb1240256968fe03b646db15306475dbe23a39a2202d7b848d2'
    'Championship-evidence.csv'='d2b5582fed2d57b5785b9515622d6f435ec7544698af30f0e6f8ed701eab96d1'
    'WAR-coverage.csv'='2f8e2d788b2e57402287f3848778f2e835c961e7bbb4907849aec6d3377670a5'
    'war-hints.json'='10f4464b43fd0cc70a2a0b66ce4e4f7ce199e789bd2d433d99bce337f65a765c'
    'Association-review.csv'='7a5da14648577bd68e163750b16c117689b858908a6e9d813689177e74633e1f'
}
$failed=0
foreach ($n in $files.Keys) {
    try {
        $path=Join-Path $PSScriptRoot $n
        if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $files[$n]) {
            throw 'Checksum differs'
        }
    } catch {
        Write-Warning ("{0} - {1}" -f $n,$_.Exception.Message)
        $failed++
    }
}
if ($failed) { throw "$failed files failed. Extract a fresh copy of 2.2.1 into a separate folder." }
Write-Output "APCB Historical Player Career Helper 2.2.1 - all $($files.Count) checked files match."


# Parse the packaged PowerShell files without starting the helper.
foreach ($psFile in Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File) {
    $tokens=$null
    $errors=$null
    $tree=[System.Management.Automation.Language.Parser]::ParseFile($psFile.FullName,[ref]$tokens,[ref]$errors)
    if ($errors.Count) { throw "$($psFile.Name) failed parsing. $($errors[0].Message)" }
    if ($psFile.Name -eq 'Card.ps1') { $cardTree=$tree }
}
Add-Type -AssemblyName System.IO.Compression.FileSystem,System.Web.Extensions
foreach ($fn in 'Format-Date210','Join-Names210','Format-Move210') {
    $node=$cardTree.Find({ param($item) $item -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn },$false)
    if (!$node) { throw "Missing $fn" }
    . ([scriptblock]::Create($node.Extent.Text))
}
$archive=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot 'transactions.zip'))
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
$storyTest=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot 'season-stories.zip'))
try {
    $testParser=[Web.Script.Serialization.JavaScriptSerializer]::new()
    $testLines=@(Get-SeasonStory220 $storyTest $testParser 'mattido01' 1986)
    if ($testLines.Count -ne 3 -or $testLines[0] -notlike '*656*') { throw 'Mattingly story failed' }
    if (@(Get-SeasonStory220 $storyTest $testParser 'mattido01' 1981).Count) { throw 'Pre-debut story shown' }
    $testLines=@(Get-SeasonStory220 $storyTest $testParser 'pitch/clemero02' 1986)
    if ($testLines[0] -notlike '*won 24, eight more*') { throw 'Clemens story failed' }
    $testLines=@(Get-SeasonStory220 $storyTest $testParser 'kingmda01' 1977)
    if ($testLines[1] -notlike '*97 hits*NYN*SDN*CAL*NYA*') { throw 'Split-season story failed' }
    if (@(Get-SeasonStory220 $storyTest $testParser 'missing-player' 1986).Count) { throw 'Story fallback failed' }
    Write-Output '5 historical story checks passed.'
} finally { $storyTest.Dispose() }
