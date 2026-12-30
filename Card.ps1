$ErrorActionPreference = 'Stop'
$script:loadClock=[Diagnostics.Stopwatch]::StartNew()
$script:loadMarks=@{}
try {
    $log123=Join-Path $env:LOCALAPPDATA 'APC Career Card'
    [void][IO.Directory]::CreateDirectory($log123)
    $intro123=''
    if ($env:APCBStart123 -match '^\d+$' -and $env:APCBCheck123 -match '^\d+$') {
        $elapsed123=[long](([DateTime]::UtcNow.Ticks-[long]$env:APCBStart123)/10000)
        $intro123="Launcher checks $env:APCBCheck123 ms`r`nLauncher to Card.ps1 $elapsed123 ms`r`n"
    }
    [IO.File]::WriteAllText((Join-Path $log123 'performance.txt'),$intro123)
} catch {}
Add-Type -AssemblyName System.IO.Compression,System.Windows.Forms,System.Drawing,UIAutomationClient,System.IO.Compression.FileSystem,System.Web.Extensions
. (Join-Path $PSScriptRoot 'DataFolder.ps1')
. (Join-Path $PSScriptRoot 'Games.ps1')
$script:apcPref = Join-Path $env:LOCALAPPDATA 'APC Career Card\apc-folder.txt'
$script:apcRoot = ''
$script:nextFolderCheck = [DateTime]::MinValue
$script:folderPrompted = $false
$history = Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/history.zip')
function Read-Entry($name) {
    $reader = [IO.StreamReader]::new($history.GetEntry($name).Open())
    try { $reader.ReadToEnd() } finally { $reader.Dispose() }
}
$startup125=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/startup.zip')
function Read-Startup125($name) {
    $reader = [IO.StreamReader]::new($startup125.GetEntry($name).Open())
    try { $reader.ReadToEnd() } finally { $reader.Dispose() }
}
$json = [Web.Script.Serialization.JavaScriptSerializer]::new()
$json.MaxJsonLength = 100000000
$inputs124=@{
    links=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/player-links.json'))
    numbers=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/uniforms.json'))
    names=(Read-Startup125 'index')
    bio=(Read-Startup125 'bios')
}
$task124=$null
try {
    $parser124=[Web.Script.Serialization.JavaScriptSerializer]::new()
    $parser124.MaxJsonLength=100000000
    $task124=Start-Lookups124 $parser124 $inputs124 $history
} catch { Write-Verbose 'Using sequential loading' }
Write-LoadTime 'Lookup data read'
$script:weights263=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/weighted-rates.json')))
$script:rates260=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/league-rates.json')))
$script:teamContext254=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/team-context.json')))

$script:warHints196=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/war-hints.json')))
$script:nickDb=@{}
try {
    $data14=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/nicknames.json')))
    if ($data14 -is [Collections.IDictionary]) { $script:nickDb=$data14 }
} catch { Write-Warning 'Nickname data unavailable' }
$script:nickOverrides=@{}
try {
    foreach ($override14 in (Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'nickname-overrides.csv') -Encoding UTF8 -ErrorAction Stop)) {
        $pid14=([string]$override14.PlayerID).Trim()
        $list14=([string]$override14.Nicknames).Trim()
        if ($pid14 -and $list14) {
            $script:nickOverrides[$pid14]=@($list14 -split '\|' | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -ne '-' })
        }
    }
} catch { Write-Warning 'Nickname overrides unavailable' }

$seriesWinners = $json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/world-series.json')))
$teamNames = $json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/teams.json')))

$script:sharedNames195=$json.DeserializeObject((Read-Startup125 'shared-names'))
$script:givenNameGroups=@('bob bobby rob robbie robert','bill billy will willie william','jim jimmy james','tom tommy thomas','joe joey joseph','mike mikey michael','rick ricky dick rich richie richard','dan danny daniel','ed eddie edward','steve steven stephen','tony anthony','chuck charlie charles','frank frankie francis','dave davy david','al alex alexander','ben benny benjamin','sam sammy samuel','ken kenny kenneth','don donnie donald','ron ronnie ronald','ted teddy theodore','andy andrew','jack john johnny')
$script:themePath19=Join-Path $env:LOCALAPPDATA 'APC Career Card\appearance.txt'
$script:eras192=@{}
try {
    $script:eras192=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/team-themes.json')))
} catch { $script:eras192=@{} }
$script:era192=$null
function Find-ClubEra192([string]$code192,[int]$year192,[string]$city192) {
    if (!$code192 -or !$city192 -or !$script:eras192) { return }
    $key192=Get-TeamCode $code192
    if ($code192 -eq 'LA') { $key192='LAN' }
    foreach ($entry192 in $script:eras192[$key192]) {
        if ($entry192 -and $year192 -ge $entry192.start -and $year192 -le $entry192.end -and
            ($city192 -replace '\s*\([AN]\)$','') -eq $entry192.city -and
            $entry192.primary -match '^[0-9a-f]{6}$' -and $entry192.accent -match '^[0-9a-f]{6}$') { return $entry192 }
    }
}
$script:themeKeys193=@('TeamLight','TeamDark','Classic','Dark')
$script:appearance191='TeamLight' 
try {
    $pref191=[IO.File]::ReadAllText($script:themePath19).Trim()
    if ($pref191 -in $script:themeKeys193) { $script:appearance191=($script:themeKeys193 -eq $pref191)[0] }
} catch {}
$script:dark19=$script:appearance191 -in 'Dark','TeamDark'
function Mix-Club191([Drawing.Color]$base191,[Drawing.Color]$tint191,[double]$amount191) {
    $remain191=1.0-$amount191
    [Drawing.Color]::FromArgb([int]($base191.R*$remain191+$tint191.R*$amount191),[int]($base191.G*$remain191+$tint191.G*$amount191),[int]($base191.B*$remain191+$tint191.B*$amount191))
}
function Get-ClubInk191([Drawing.Color]$color191) {
    $sum191=0.0
    $weight191=@(0.2126,0.7152,0.0722)
    $channel191=@($color191.R,$color191.G,$color191.B)
    for ($j191=0;$j191 -lt 3;$j191++) {
        $v191=$channel191[$j191]/255.0
        if ($v191 -le 0.04045) { $v191/=12.92 }
        else { $v191=[Math]::Pow(($v191+0.055)/1.055,2.4) }
        $sum191+=$weight191[$j191]*$v191
    }
    if ($sum191 -gt 0.179) { return [Drawing.Color]::Black }
    return [Drawing.Color]::White
}
function Get-ClubPalette191([bool]$night193) {
    $primary191=$status.BackColor
    $accent191=if ($live.Tag -is [Drawing.Color]) { $live.Tag } else { [Drawing.Color]::FromArgb(118,149,175) }
    if ($script:era192) {
        $primary191=[Drawing.ColorTranslator]::FromHtml('#'+$script:era192.primary)
        $accent191=[Drawing.ColorTranslator]::FromHtml('#'+$script:era192.accent)
    }
    $white191=[Drawing.Color]::White
    $ink191=Get-ClubInk191 $primary191
    $deep191=Mix-Club191 $primary191 ([Drawing.Color]::FromArgb(12,21,34)) 0.68
    $trim191=Mix-Club191 $accent191 $deep191 0.28
    if ($night193) {
        $base193=[Drawing.Color]::FromArgb(19,26,36)
        $paper193=[Drawing.Color]::FromArgb(240,245,252)
        $tint193=Mix-Club191 $base193 $primary191 0.15
        $edge193=Mix-Club191 $base193 $accent191 0.14
        $total193=Mix-Club191 $tint193 $accent191 0.09
        $soft193=Mix-Club191 $paper193 $accent191 0.10
        return @{
            Active=$primary191
            Columns=$primary191
            ClubInk=$ink191
            Accent=$accent191
            AccentInk=(Get-ClubInk191 $accent191)
            Identity=$tint193
            IdentityInk=$paper193
            Stripe=(Mix-Club191 ([Drawing.Color]::FromArgb(30,39,51)) $primary191 0.07)
            Line=(Mix-Club191 ([Drawing.Color]::FromArgb(54,68,83)) $accent191 0.10)
            Border=(Mix-Club191 ([Drawing.Color]::FromArgb(83,100,119)) $accent191 0.18)
            Career=$total193
            TotalInk=$paper193
            Highlight=$edge193
            Gold=$soft193
            History=$tint193
            HistoryInk=$paper193
            SeasonHonors=$edge193
            Mint=$soft193
            Honors=(Mix-Club191 $base193 $accent191 0.06)
            Numbers=$tint193
            NumberInk=$paper193
            Tools=$tint193
            ToolBar=$tint193
            ToolInk=$soft193
            Hover=$edge193
            Pressed=$total193
            Inactive=$paper193
            Focus=$total193
            Info=$tint193
            Projected=$tint193
        }
    }
    @{
        Active=$primary191
        Columns=$primary191
        ClubInk=$ink191
        Accent=$accent191
        AccentInk=(Get-ClubInk191 $accent191)
        Identity=(Mix-Club191 $white191 $primary191 0.13)
        IdentityInk=$deep191
        Stripe=(Mix-Club191 $white191 $deep191 0.045)
        Line=(Mix-Club191 $white191 $deep191 0.19)
        Border=(Mix-Club191 $white191 $deep191 0.42)
        Career=(Mix-Club191 $white191 $deep191 0.21)
        TotalInk=$deep191
        Highlight=(Mix-Club191 $white191 $trim191 0.15)
        Gold=$deep191
        History=(Mix-Club191 $white191 $primary191 0.11)
        HistoryInk=$deep191
        SeasonHonors=(Mix-Club191 $white191 $trim191 0.19)
        Mint=$deep191
        Honors=(Mix-Club191 $white191 $trim191 0.09)
        Numbers=(Mix-Club191 $white191 $deep191 0.06)
        NumberInk=$deep191
        Tools=(Mix-Club191 $white191 $deep191 0.07)
        ToolBar=(Mix-Club191 $white191 $deep191 0.08)
        ToolInk=$deep191
        Hover=(Mix-Club191 $white191 $trim191 0.17)
        Pressed=(Mix-Club191 $white191 $deep191 0.18)
        Inactive=$deep191
        Focus=(Mix-Club191 $white191 $trim191 0.24)
        Info=(Mix-Club191 $white191 $deep191 0.10)
        Projected=(Mix-Club191 $white191 $primary191 0.08)
    }
}
function Sync-Club191 {
    if ($script:appearance191 -notin 'TeamLight','TeamDark') { return }
    $club191=Get-ClubPalette191 $script:dark19
    foreach ($property191 in $club191.Keys) { $script:theme19[$property191]=$club191[$property191] }
    Set-CardColors19
}
function Set-Palette19([bool]$night19) {
    $script:dark19=$night19
    $script:theme19=if ($night19) {
        @{
            Canvas=[Drawing.ColorTranslator]::FromHtml('#141B24')
            Line=[Drawing.ColorTranslator]::FromHtml('#344354')
            Columns=[Drawing.ColorTranslator]::FromHtml('#293A4D')
            Stripe=[Drawing.ColorTranslator]::FromHtml('#1C2734')
            Honors=[Drawing.ColorTranslator]::FromHtml('#203632')
            SeasonHonors=[Drawing.ColorTranslator]::FromHtml('#203632')
            Tools=[Drawing.ColorTranslator]::FromHtml('#222F40')
            ToolBar=[Drawing.ColorTranslator]::FromHtml('#222F40')
            Numbers=[Drawing.ColorTranslator]::FromHtml('#222F40')
            Border=[Drawing.ColorTranslator]::FromHtml('#526679')
            Current=[Drawing.ColorTranslator]::FromHtml('#204972')
            Replay=[Drawing.ColorTranslator]::FromHtml('#164436')
            Marked=[Drawing.ColorTranslator]::FromHtml('#724D10')
            Text=[Drawing.ColorTranslator]::FromHtml('#EAF0F8')
            Story=[Drawing.ColorTranslator]::FromHtml('#EAF0F8')
            Info=[Drawing.ColorTranslator]::FromHtml('#20394F')
            BlueInk=[Drawing.ColorTranslator]::FromHtml('#CDE6FF')
            NumberInk=[Drawing.ColorTranslator]::FromHtml('#CDE6FF')
            Highlight=[Drawing.ColorTranslator]::FromHtml('#3B3321')
            HighlightInk=[Drawing.ColorTranslator]::FromHtml('#FFF1CB')
            History=[Drawing.ColorTranslator]::FromHtml('#203753')
            HistoryInk=[Drawing.ColorTranslator]::FromHtml('#D7EAFF')
            ToolInk=[Drawing.ColorTranslator]::FromHtml('#D4E9FF')
            Focus=[Drawing.ColorTranslator]::FromHtml('#395977')
            Identity=[Drawing.ColorTranslator]::FromHtml('#22354A')
            IdentityInk=[Drawing.ColorTranslator]::FromHtml('#E6F1FF')
            Gold=[Drawing.ColorTranslator]::FromHtml('#FFD783')
            Mint=[Drawing.ColorTranslator]::FromHtml('#B5F5D8')
            Rank=[Drawing.ColorTranslator]::FromHtml('#F7E7C5')
            Active=[Drawing.ColorTranslator]::FromHtml('#21669D')
            Inactive=[Drawing.ColorTranslator]::FromHtml('#DCE8F5')
            Hover=[Drawing.ColorTranslator]::FromHtml('#31465D')
            Pressed=[Drawing.ColorTranslator]::FromHtml('#3C536D')
            Subtotal=[Drawing.ColorTranslator]::FromHtml('#26384B')
            Career=[Drawing.ColorTranslator]::FromHtml('#24504D')
            SplitYear=[Drawing.ColorTranslator]::FromHtml('#56417B')
            Split=[Drawing.ColorTranslator]::FromHtml('#403355')
            TotalInk=[Drawing.ColorTranslator]::FromHtml('#F1FFFB')
        }
    } else {
        @{
            Canvas=[Drawing.Color]::White
            Line=[Drawing.Color]::Gainsboro
            Columns=[Drawing.Color]::FromArgb(232,239,242)
            Stripe=[Drawing.Color]::FromArgb(247,249,250)
            Honors=[Drawing.Color]::FromArgb(237,244,240)
            SeasonHonors=[Drawing.Color]::FromArgb(224,239,231)
            Tools=[Drawing.Color]::FromArgb(239,243,247)
            ToolBar=[Drawing.Color]::FromArgb(236,242,248)
            Numbers=[Drawing.Color]::FromArgb(247,249,252)
            Border=[Drawing.Color]::FromArgb(168,187,191)
            Current=[Drawing.Color]::FromArgb(207,230,251)
            Replay=[Drawing.Color]::FromArgb(223,243,231)
            Marked=[Drawing.Color]::FromArgb(255,226,158)
            Text=[Drawing.Color]::FromArgb(28,37,33)
            Story=[Drawing.Color]::FromArgb(36,45,55)
            Info=[Drawing.ColorTranslator]::FromHtml('#E6F2FC')
            BlueInk=[Drawing.ColorTranslator]::FromHtml('#143650')
            NumberInk=[Drawing.Color]::FromArgb(20,54,80)
            Highlight=[Drawing.Color]::FromArgb(248,244,226)
            HighlightInk=[Drawing.Color]::FromArgb(35,45,52)
            History=[Drawing.Color]::FromArgb(233,241,248)
            HistoryInk=[Drawing.Color]::FromArgb(23,54,85)
            ToolInk=[Drawing.Color]::FromArgb(22,54,91)
            Focus=[Drawing.Color]::FromArgb(196,222,245)
            Identity=[Drawing.Color]::FromArgb(233,241,250)
            IdentityInk=[Drawing.Color]::FromArgb(16,44,79)
            Gold=[Drawing.Color]::FromArgb(107,72,12)
            Mint=[Drawing.Color]::FromArgb(16,67,54)
            Rank=[Drawing.Color]::FromArgb(55,51,39)
            Active=[Drawing.Color]::FromArgb(22,54,91)
            Inactive=[Drawing.Color]::FromArgb(28,48,68)
            Hover=[Drawing.Color]::FromArgb(225,235,245)
            Pressed=[Drawing.Color]::FromArgb(206,222,238)
            Subtotal=[Drawing.Color]::FromArgb(237,242,247)
            Career=[Drawing.Color]::FromArgb(222,235,231)
            SplitYear=[Drawing.Color]::FromArgb(210,197,236)
            Split=[Drawing.Color]::FromArgb(236,229,247)
            TotalInk=[Drawing.Color]::FromArgb(17,48,48)
        }
    }
}
$script:replayMap19=@{
    '#FFFFFF'='#223041'
    '#184C41'='#165248'
    '#EDF4FA'='#243E58'
    '#FCF6E8'='#403522'
    '#F1F2F3'='#293441'
    '#334155'='#C5D7EA'
    '#193D59'='#D1E9FF'
    '#534427'='#FFE4AA'
    '#394551'='#E2E9F2'
    '#EFF1F4'='#2E3946'
    '#E8F1F9'='#233F5A'
    '#E3F3EC'='#204638'
    '#FFF0CC'='#564421'
    '#DDECFB'='#204972'
    '#DAF1E5'='#164436'
    '#A4E0BE'='#175C42'
    '#CDEEDB'='#164832'
    '#E4F4EB'='#1F382F'
    '#07472F'='#C1FADD'
    '#FFB9B4'='#73303D'
    '#FFDBD6'='#562C35'
    '#FBEAE7'='#402930'
    '#7D201F'='#FFD7D4'
}
function Get-ReplayColor19([string]$hex19) {
    if ($script:appearance191 -in 'TeamLight','TeamDark' -and $script:theme19.ContainsKey('ClubInk')) {
        if ($hex19 -eq '#184C41') { return $script:theme19.Active }
        if ($hex19 -eq '#EDF4FA') { return $script:theme19.Projected }
    }
    if ($script:dark19 -and $script:replayMap19.ContainsKey($hex19)) { $hex19=$script:replayMap19[$hex19] }
    [Drawing.ColorTranslator]::FromHtml($hex19)
}
Set-Palette19 $script:dark19
function Get-TextPixels271([int]$w271,[int]$h271,[double]$dpi271,[string]$kind271) {
    # Use the DPI exposed to this process, including virtualized displays.
    $scale271=[Math]::Max(1.0,[Math]::Min(4.0,($dpi271/96.0)))
    $target271=[Math]::Max(17.0*$scale271,($h271/71.0))
    $cap271=[Math]::Min(($w271/34.0),(($h271-64)/29.0))
    switch ($kind271) {
        'ViewOptions' {
            # Match table scale on high-density displays and leave room for all options.
            $target271=[Math]::Max(18.0,[Math]::Min($target271,($h271/76.0)))
            $cap271=[Math]::Min(($w271/32.0),($h271/42.0))
        }
        'Menu' {
            $target271=[Math]::Max($target271,1.45*[Math]::Max(20.0,[Math]::Round($h271/95.0)))
            $cap271=[Math]::Min(($w271/24.0),($h271/23.0))
        }
        'Chooser' {
            $target271=[Math]::Max($target271,1.45*[Math]::Max(20.0,[Math]::Round($h271/95.0)))
            $cap271=[Math]::Min(($w271/29.0),($h271/25.0))
        }
        'Bio' {
            $target271=[Math]::Max(20.0,$target271)
            $cap271=[Math]::Min(($w271/32.0),($h271/21.5))
        }
        'Names' { $cap271=[Math]::Min(($w271/36.0),(($h271-64)/23.0)) }
    }
    return [int][Math]::Max(14.0,[Math]::Floor([Math]::Min($target271,$cap271)))
}
$script:fonts271=@{}
function Get-DialogFont271($kind271) {
    $area271=[Windows.Forms.Screen]::FromControl($form).WorkingArea
    $graphics271=$form.CreateGraphics()
    try { $dpi271=$graphics271.DpiY } finally { $graphics271.Dispose() }
    $px271=Get-TextPixels271 $area271.Width $area271.Height $dpi271 $kind271
    if (!$script:fonts271.ContainsKey($px271)) {
        $script:fonts271[$px271]=[Drawing.Font]::new('Segoe UI',[single]$px271,'Regular','Pixel')
    }
    return $script:fonts271[$px271]
}
function Set-Popup271($popup271,$kind281='Menu') {
    $font271=Get-DialogFont271 $kind281
    $gap271=[int][Math]::Round($font271.Size*0.23)
    $pad271=[Windows.Forms.Padding]::new($gap271,$gap271,(2*$gap271),$gap271)
    $popup271.SuspendLayout()
    try {
        $popup271.Font=$font271
        foreach ($option271 in $popup271.Items) {
            if ($option271 -is [Windows.Forms.ToolStripMenuItem]) {
                $option271.Font=$font271
                $option271.Padding=$pad271
            }
        }
    } finally { $popup271.ResumeLayout($true) }
}

$form = New-Object Windows.Forms.Form
$form.AutoScaleMode = 'None'
$form.Text = 'APCB Historical Player Career Helper 2.10.12.6'
$screen = [Windows.Forms.Screen]::FromPoint([Windows.Forms.Cursor]::Position).WorkingArea
$form.StartPosition = 'Manual'
$form.Width = [int]($screen.Width * 0.88)
$form.Height = [int]($screen.Height * 0.82)
$form.Left = $screen.Left + [int](($screen.Width - $form.Width) / 2)
$form.Top = $screen.Top + [int](($screen.Height - $form.Height) / 2)
$fontPixels = [single][Math]::Max(20, [Math]::Round($screen.Height / 95))
$tableFont = [Drawing.Font]::new('Arial', $fontPixels, [Drawing.FontStyle]::Regular, [Drawing.GraphicsUnit]::Pixel)
$headingFont = [Drawing.Font]::new('Arial', [single]($fontPixels * 1.0), [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)
$status = New-Object Windows.Forms.Label
$status.Dock = 'Top'
$status.Font = [Drawing.Font]::new('Arial', [single]($fontPixels * 1.55), [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)
$status.Height = $status.Font.Height + 18
$status.TextAlign = 'MiddleLeft'
$status.Text = 'Open a player card in APC'
try {
    [void][Reflection.Assembly]::Load([IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'CareerUI.dll')))
} catch { Write-LoadTime 'Display compilation fallback' }
Write-LoadTime 'Display types loaded'
if (!('CareerNavigation' -as [type])) {
Add-Type -ReferencedAssemblies System.Windows.Forms,System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Windows.Forms;
// Paint column edges without mutating theme or variance backgrounds.
// Fit the opaque artwork inside the original slot. Cache only the current image.
public sealed class HeaderAward217 : PictureBox {
    private System.Drawing.Image last217;
    private Rectangle source217;
    protected override void OnPaint(PaintEventArgs e) {
        Bitmap b=Image as Bitmap;
        if(b==null || Width<10 || Height<10){base.OnPaint(e);return;}
        if(last217!=b){
            int l=b.Width,r=-1,t=b.Height,bt=-1;
            for(int y=0;y<b.Height;y++)for(int x=0;x<b.Width;x++){
                if(b.GetPixel(x,y).A<32)continue;
                l=Math.Min(l,x);r=Math.Max(r,x);t=Math.Min(t,y);bt=Math.Max(bt,y);
            }
            source217=r<0?new Rectangle(0,0,b.Width,b.Height):Rectangle.FromLTRB(l,t,r+1,bt+1);
            last217=b;
        }
        Rectangle s=source217;
        int side=Math.Min(Width,Height);
        double scale=Math.Min((side-2.0)/Math.Max(s.Width,s.Height),1.19*side/Math.Max(b.Width,b.Height));
        int w=Math.Max(1,(int)Math.Round(s.Width*scale)),h=Math.Max(1,(int)Math.Round(s.Height*scale));
        Rectangle dest=new Rectangle((Width-w)/2,(Height-h)/2,w,h);
        Graphics g=e.Graphics;
        var state=g.Save();
        try{
            g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode=System.Drawing.Drawing2D.PixelOffsetMode.Half;
            Color bg=Parent==null?BackColor:Parent.BackColor;
            if(bg.R*3+bg.G*6+bg.B<1300){
                using(var ia=new System.Drawing.Imaging.ImageAttributes()){
                    var cm=new System.Drawing.Imaging.ColorMatrix();
                    cm.Matrix40=cm.Matrix41=cm.Matrix42=1f;
                    cm.Matrix33=0.62f;
                    ia.SetColorMatrix(cm);
                    for(int i=0;i<4;i++){
                        Rectangle edge=dest;
                        edge.Offset(i==0?-1:i==1?1:0,i==2?-1:i==3?1:0);
                        g.DrawImage(b,edge,s.X,s.Y,s.Width,s.Height,GraphicsUnit.Pixel,ia);
                    }
                }
            }
            g.DrawImage(b,dest,s,GraphicsUnit.Pixel);
        }finally{g.Restore(state);}
    }
}
public sealed class InfoSurface202 : Panel {
    public InfoSurface202(){DoubleBuffered=true; ResizeRedraw=true;}
    protected override void OnPaintBackground(PaintEventArgs e){
        int w=Width-1,h=Height-1;
        if(w<18 || h<18 || Parent==null){base.OnPaintBackground(e);return;}
        Graphics g=e.Graphics;
        var state=g.Save();
        try{
            using(var b=new SolidBrush(Parent.BackColor)) g.FillRectangle(b,ClientRectangle);
            g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            using(var p=new System.Drawing.Drawing2D.GraphicsPath()){
                const int d=16;
                p.AddArc(0,0,d,d,180,90); p.AddArc(w-d,0,d,d,270,90);
                p.AddArc(w-d,h-d,d,d,0,90); p.AddArc(0,h-d,d,d,90,90);
                p.CloseFigure();
                using(var b=new SolidBrush(BackColor)) g.FillPath(b,p);
                using(var edge=new Pen(Color.FromArgb(38,ForeColor))) g.DrawPath(edge,p);
            }
        }finally{g.Restore(state);}
    }
}
public sealed class InfoTitle202 : Label {
    public Color Accent217 {get;set;}
    protected override void OnPaint(PaintEventArgs e){
        base.OnPaint(e);
        if(Width<32 || Height<12)return;
        int inset=Padding.Left/2;
        using(var brush=new SolidBrush(Accent217.IsEmpty?ForeColor:Accent217))
            e.Graphics.FillRectangle(brush,inset,3,Math.Max(3,Font.Height/5),Height-12);
        using(var line=new Pen(Color.FromArgb(53,ForeColor)))
            e.Graphics.DrawLine(line,inset,Height-5,Width-inset,Height-5);
    }
}
public sealed class InfoMetric202 : Label {
    public bool Divider {get;set;}
    protected override void OnPaint(PaintEventArgs e){
        base.OnPaint(e);
        if(Divider && Height>0)
            using(var pen=new Pen(Color.FromArgb(44,ForeColor)))
                e.Graphics.DrawLine(pen,0,0,0,Height-1);
    }
}
public sealed class ClubBanner20 : Panel {
    public Color Paper {get;set;}
    public ClubBanner20() { DoubleBuffered=true; ResizeRedraw=true; Paper=SystemColors.Window; }
    protected override void OnPaintBackground(PaintEventArgs e) {
        Graphics g=e.Graphics;
        int w=ClientSize.Width-1,h=ClientSize.Height-1;
        if(w<16 || h<16){base.OnPaintBackground(e);return;}
        int d=Math.Min(Math.Min(w,h),Math.Max(12,Padding.Top*4));
        var state=g.Save();
        try {
            g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            using(var paper=new SolidBrush(Paper)) g.FillRectangle(paper,ClientRectangle);
            using(var path=new System.Drawing.Drawing2D.GraphicsPath()){
                path.AddArc(0,0,d,d,180,90);
                path.AddArc(w-d,0,d,d,270,90);
                path.AddArc(w-d,h-d,d,d,0,90);
                path.AddArc(0,h-d,d,d,90,90);
                path.CloseFigure();
                using(var fill=new SolidBrush(BackColor)) g.FillPath(fill,path);
                g.SetClip(path,System.Drawing.Drawing2D.CombineMode.Intersect);
                int step=Math.Max(9,h/7);
                using(var pen=new Pen(Color.FromArgb(18,ForeColor),Math.Max(1f,h/75f)))
                    for(int x=w*2/3;x<w;x+=step) g.DrawLine(pen,x,h,x+h/2,0);
                using(var trim=new Pen(Color.FromArgb(55,ForeColor),Math.Max(2f,h/32f)))
                    g.DrawLine(trim,0,h,w,h);
            }
        } finally {g.Restore(state);}
    }
    public static void Ring(Graphics g,Rectangle bounds,Color color){
        int pad=Math.Max(1,bounds.Height/24);
        bounds.Inflate(pad,pad);
        using(var p=new Pen(Color.FromArgb(150,color),Math.Max(1f,bounds.Height/50f))) g.DrawEllipse(p,bounds);
    }
}
public static class Navigation219 {
    public static void Tab(Button b){
        b.Paint+=delegate(object sender, PaintEventArgs e){
            if(b.Parent==null || b.Width<16 || b.Height<12)return;
            int w=b.Width,h=b.Height,d=Math.Min(16,h/2);
            var state=e.Graphics.Save();
            try {
                e.Graphics.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
                using(var path=new System.Drawing.Drawing2D.GraphicsPath()){
                    path.AddRectangle(new Rectangle(-1,-1,w+2,h+2));
                    path.StartFigure();
                    path.AddArc(0,0,d,d,180,90);
                    path.AddArc(w-d,0,d,d,270,90);
                    path.AddArc(w-d,h-d,d,d,0,90);
                    path.AddArc(0,h-d,d,d,90,90);
                    path.CloseFigure();
                    using(var bg=new SolidBrush(b.Parent.BackColor))e.Graphics.FillPath(bg,path);
                }
                if(b.BackColor.ToArgb()!=b.Parent.BackColor.ToArgb()){
                    using(var bar=new SolidBrush(Color.FromArgb(175,b.ForeColor)))
                        e.Graphics.FillRectangle(bar,w/4,h-3,w/2,2);
                }
            } finally {e.Graphics.Restore(state);}
        };
    }
    public static void Divider(Button b){
        b.Paint+=delegate(object sender, PaintEventArgs e){
            using(var pen=new Pen(Color.FromArgb(62,b.ForeColor)))
                e.Graphics.DrawLine(pen,0,b.Height/5,0,b.Height*4/5);
        };
    }
}
public sealed class CardNavigation17 : FlowLayoutPanel {
    public Control FirstTool {get;set;}
    protected override void OnLayout(LayoutEventArgs e) {
        base.OnLayout(e);
        if (FirstTool == null || FirstTool.Parent != this || !FirstTool.Visible) return;
        int start = Controls.GetChildIndex(FirstTool);
        int right = 0;
        // Preserve native wrapping on smaller windows.
        for (int i=0; i<Controls.Count; i++) {
            Control c=Controls[i];
            if (!c.Visible) continue;
            if (c.Bottom <= FirstTool.Top || c.Top >= FirstTool.Bottom) return;
            right=Math.Max(right,c.Right+c.Margin.Right);
        }
        int space=ClientSize.Width-Padding.Right-right;
        if (space<=0) return;
        for (int i=Controls.Count-1;i>=start;i--) {
            Control c=Controls[i];
            if (c.Visible) c.Left+=space;
        }
    }
}
public sealed class ReplayBoard204 : TableLayoutPanel {
    public bool Pitching { get; set; }
    public int Gutter { get; set; }
    public Font HeadingFont {get;set;}
    static readonly int[] bat={1,4,3,4,2,2}, pitch={1,2,3,3,2,4};
    static readonly string[] hitters={"BATTING","SLASH LINE","RUN PRODUCTION","HITS & AT-BATS","BB & K","STEALS"};
    static readonly string[] pitchers={"PITCHING","IP & ER","DECISIONS & SAVES","ERA, BB & K","BAA & WHIP","PER 9 INNINGS"};
    public ReplayBoard204(){DoubleBuffered=true; ResizeRedraw=true;}
    protected override void OnPaint(PaintEventArgs e){
        base.OnPaint(e);
        if(HeadingFont==null || Padding.Top<4 || !e.ClipRectangle.IntersectsWith(new Rectangle(0,0,Width,Padding.Top)))return;
        int[] widths=GetColumnWidths(), counts=Pitching?pitch:bat;
        string[] titles=Pitching?pitchers:hitters;
        if(widths.Length<(Pitching?15:16)) return;
        int x=0,c=0;
        for(int i=0;i<counts.Length;i++){
            int start=x+(i==0?0:Gutter);
            for(int j=0;j<counts[i];j++)x+=widths[c++];
            if(x<=start)continue;
            Rectangle box=new Rectangle(start,0,x-start,Padding.Top);
            using(var b=new SolidBrush(ForeColor))e.Graphics.FillRectangle(b,box);
            using(var b=new System.Drawing.Drawing2D.LinearGradientBrush(box,Color.FromArgb(i==0?16:32,Color.White),Color.FromArgb(5,Color.White),System.Drawing.Drawing2D.LinearGradientMode.Vertical))e.Graphics.FillRectangle(b,box);
            // Measure and draw with the same pixel font and graphics context.
            using(var fmt=new StringFormat(StringFormat.GenericTypographic)){
                fmt.FormatFlags |= StringFormatFlags.NoWrap;
                fmt.Alignment=StringAlignment.Center;
                fmt.LineAlignment=StringAlignment.Center;
                SizeF extent=e.Graphics.MeasureString(titles[i],HeadingFont,32767,fmt);
                float fit=Math.Min(1f,Math.Min((box.Width-6f)/Math.Max(1f,extent.Width),
                                               (box.Height-2f)/Math.Max(1f,extent.Height)));
                if(fit<=0)continue;
                using(var face=new Font(HeadingFont.FontFamily,Math.Max(1f,HeadingFont.Size*fit),
                                        HeadingFont.Style,GraphicsUnit.Pixel)){
                    e.Graphics.DrawString(titles[i],face,Brushes.White,new RectangleF(box.X,box.Y,box.Width,box.Height),fmt);
                }
            }
        }
    }
}
public sealed class ReplayCell15 : Label {
    bool traced;
    public bool VarianceRow {get;set;}
    public Color Neutral {get;set;}
    protected override void OnPaintBackground(PaintEventArgs e){
        if(!VarianceRow || Neutral.IsEmpty || BackColor.ToArgb()==Neutral.ToArgb() || Width<16 || Height<12){
            base.OnPaintBackground(e); return;
        }
        Graphics g=e.Graphics;
        var state=g.Save();
        try{
            using(var bg=new SolidBrush(Neutral))g.FillRectangle(bg,ClientRectangle);
            g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            int d=Math.Min(12,Height-4);
            using(var p=new System.Drawing.Drawing2D.GraphicsPath()){
                p.AddArc(3,2,d,d,180,90);p.AddArc(Width-3-d,2,d,d,270,90);
                p.AddArc(Width-3-d,Height-2-d,d,d,0,90);p.AddArc(3,Height-2-d,d,d,90,90);
                p.CloseFigure();
                using(var b=new SolidBrush(BackColor))g.FillPath(b,p);
                using(var pen=new Pen(Color.FromArgb(55,ForeColor)))g.DrawPath(pen,p);
            }
        } finally {g.Restore(state);}
    }
    public ReplayCell15() { DoubleBuffered = true; }
    void TraceColumn(bool active) {
        TableLayoutPanel panel = Parent as TableLayoutPanel;
        if (panel == null) return;
        int column = panel.GetColumn(this);
        if (column < 1) return;
        for (int i=0; i<panel.RowCount; i++) {
            ReplayCell15 cell = panel.GetControlFromPosition(column,i) as ReplayCell15;
            if (cell == null || cell.traced == active) continue;
            cell.traced = active;
            cell.Invalidate();
        }
    }
    protected override void OnMouseEnter(EventArgs e) { base.OnMouseEnter(e); TraceColumn(true); }
    protected override void OnMouseLeave(EventArgs e) { TraceColumn(false); base.OnMouseLeave(e); }
    protected override void OnVisibleChanged(EventArgs e) {
        if (!Visible) traced=false;
        base.OnVisibleChanged(e);
    }
    protected override void OnPaint(PaintEventArgs e) {
        base.OnPaint(e);
        if (!traced || Width<6 || Height<4) return;
        Color edge = BackColor.GetBrightness()<0.52f ? Color.FromArgb(255,209,91) : Color.FromArgb(26,89,145);
        using (SolidBrush brush = new SolidBrush(edge)) {
            e.Graphics.FillRectangle(brush,0,0,3,Height);
            e.Graphics.FillRectangle(brush,Width-3,0,3,Height);
            TableLayoutPanel panel = Parent as TableLayoutPanel;
            if (panel != null && panel.GetRow(this)==0) e.Graphics.FillRectangle(brush,0,0,Width,2);
            if (panel != null && panel.GetRow(this)==4) e.Graphics.FillRectangle(brush,0,Height-2,Width,2);
        }
    }
}
public sealed class AppearancePicker192 : ComboBox {
    public AppearancePicker192() {
        DropDownStyle=ComboBoxStyle.DropDownList;
        DrawMode=DrawMode.OwnerDrawFixed;
    }
    protected override void OnDrawItem(DrawItemEventArgs e) {
        if(e.Index<0 || e.Index>=Items.Count) return;
        e.DrawBackground();
        Rectangle r=e.Bounds; r.X+=7; r.Width=Math.Max(1,r.Width-12);
        TextRenderer.DrawText(e.Graphics,GetItemText(Items[e.Index]),Font,r,e.ForeColor,
            TextFormatFlags.VerticalCenter|TextFormatFlags.SingleLine|TextFormatFlags.NoPrefix|TextFormatFlags.EndEllipsis);
        e.DrawFocusRectangle();
    }
}
public static class ClubTrim192 {
    public static void Paint(Graphics g, int w, int h, Color main, Color accent, string style) {
        if(w<1 || h<12) return;
        int step=Math.Max(10,Math.Min(20,h/3));
        if(style=="pins") {
            using(Pen p=new Pen(Color.FromArgb(24,main))) {
                for(int x=step/2;x<w;x+=step) g.DrawLine(p,x,0,x,h-4);
            }
        }
        Color[] bands=style=="rainbow"?new Color[]{Color.FromArgb(255,196,30),Color.FromArgb(255,135,26),Color.FromArgb(225,56,30)}:
            style=="sun"?new Color[]{accent,Color.FromArgb(232,94,24),main}:new Color[]{main,accent};
        int thick=Math.Max(1,Math.Min(2,h/24));
        for(int i=0;i<bands.Length;i++)
            using(SolidBrush b=new SolidBrush(bands[i])) g.FillRectangle(b,0,h-(bands.Length-i)*thick,w,thick);
    }
}
public sealed class HonorChip203 : FlowLayoutPanel {
    public HonorChip203(){DoubleBuffered=true;ResizeRedraw=true;}
    protected override void OnPaintBackground(PaintEventArgs e){
        int w=Width-1,h=Height-1;
        if(Parent==null || w<16 || h<16){base.OnPaintBackground(e);return;}
        Graphics g=e.Graphics;
        var state=g.Save();
        try{
            using(var bg=new SolidBrush(Parent.BackColor))g.FillRectangle(bg,ClientRectangle);
            g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            using(var path=new System.Drawing.Drawing2D.GraphicsPath()){
                int d=Math.Min(20,h-1);
                path.AddArc(0,0,d,d,180,90);path.AddArc(w-d,0,d,d,270,90);
                path.AddArc(w-d,h-d,d,d,0,90);path.AddArc(0,h-d,d,d,90,90);
                path.CloseFigure();
                using(var fill=new SolidBrush(BackColor))g.FillPath(fill,path);
                using(var edge=new Pen(Color.FromArgb(40,ForeColor)))g.DrawPath(edge,path);
            }
        }finally{g.Restore(state);}
    }
}
public sealed class CareerNumberBadge : Control {
    readonly int side203;
    public string Years203 {get;set;}
    public int TileWidth203(bool expanded){
        return expanded ? (int)Math.Ceiling(side203*3.05) : side203;
    }
    readonly Color primary, trim;
    readonly string club, number;
    readonly bool stripes;
    public CareerNumberBadge(string team, string digits, string palette, bool pins, int size) {
        DoubleBuffered=true;
        club=team; number=digits; stripes=pins; side203=size; ResizeRedraw=true;
        primary=ColorTranslator.FromHtml("#"+palette.Substring(0,6));
        trim=ColorTranslator.FromHtml("#"+palette.Substring(6,6));
        Size=new Size(size,size+(int)(size*.34));
        Margin=new Padding(3,2,3,2);
        TabStop=false;
    }
    protected override void OnPaint(PaintEventArgs e) {
        var g=e.Graphics;
        g.SmoothingMode=System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
        g.TextRenderingHint=System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
        float d=side203;
        bool expanded=Width>side203 && !String.IsNullOrEmpty(Years203);
        if(expanded)g.TranslateTransform(0,(Height-d)/2f);
        using(var a=new SolidBrush(primary))
        using(var b=new SolidBrush(trim))
        using(var f=new StringFormat()) {
            g.FillEllipse(a,1,1,d-2,d-2);
            g.FillEllipse(b,d*.08f,d*.08f,d*.84f,d*.84f);
            g.FillEllipse(Brushes.White,d*.14f,d*.14f,d*.72f,d*.72f);
            if(stripes) {
                using(var p=new Pen(Color.FromArgb(85,primary),d*.014f)) {
                    for(int i=-2;i<=2;i++){
                        float x=i*.135f, y=(float)Math.Sqrt(.35*.35-x*x);
                        g.DrawLine(p,d*(.5f+x),d*(.5f-y),d*(.5f+x),d*(.5f+y));
                    }
                }
            }
            f.Alignment=StringAlignment.Center; f.LineAlignment=StringAlignment.Center;
            f.FormatFlags=StringFormatFlags.NoWrap;
            using(var n=new Font("Arial",d*(number.Length > 2 ? 0.31f : 0.46f),FontStyle.Bold,GraphicsUnit.Pixel))
            using(var c=new Font("Segoe UI",d*.28f,FontStyle.Bold,GraphicsUnit.Pixel)){
                g.DrawString(number,n,a,new RectangleF(0,0,d,d),f);
                using(var ink=new SolidBrush(ForeColor)){
                    if(expanded){
                        f.Alignment=StringAlignment.Near;
                        float x=d*1.12f;
                        using(var teamFont=new Font("Segoe UI",d*.35f,FontStyle.Bold,GraphicsUnit.Pixel))
                        using(var yearFont=new Font("Segoe UI",d*.30f,FontStyle.Regular,GraphicsUnit.Pixel)){
                            g.DrawString(club,teamFont,ink,new RectangleF(x,0,Width-x,d*.5f),f);
                            g.DrawString(Years203,yearFont,ink,new RectangleF(x,d*.5f,Width-x,d*.5f),f);
                        }
                    }else g.DrawString(club,c,ink,new RectangleF(0,d,d,d*.34f),f);
                }
            }
        }
    }
}
public sealed class CardHints : IDisposable {
    public readonly ToolTip Tips = new ToolTip();
    readonly ToolTip cells = new ToolTip();
    readonly Timer wait = new Timer();
    readonly DataGridView grid;
    readonly Font body, heading;
    readonly int pad;
    string pending;
    int row, col;
    const TextFormatFlags flags = TextFormatFlags.WordBreak | TextFormatFlags.NoPrefix | TextFormatFlags.NoPadding;
    public CardHints(DataGridView g, float pixels) {
        grid=g;
        body=new Font("Segoe UI",pixels*1.55f,FontStyle.Regular,GraphicsUnit.Pixel);
        heading=new Font("Segoe UI",pixels*1.72f,FontStyle.Bold,GraphicsUnit.Pixel);
        pad=(int)Math.Ceiling(pixels*.72);
        foreach(ToolTip t in new ToolTip[]{Tips,cells}) {
            t.OwnerDraw=true;
            t.InitialDelay=360; t.ReshowDelay=100; t.AutoPopDelay=15000;
            t.UseAnimation=false; t.UseFading=false;
            t.Popup+=Popup; t.Draw+=Draw;
        }
        grid.ShowCellToolTips=false;
        wait.Interval=400;
        wait.Tick+=ShowCell;
        grid.CellMouseEnter+=Enter;
        grid.CellMouseLeave+=delegate { Hide(); };
        grid.MouseLeave+=delegate { Hide(); };
        grid.Scroll+=delegate { Hide(); };
        grid.MouseDown+=delegate { Hide(); };
        grid.ColumnRemoved+=delegate { Hide(); };
    }
    Bitmap regularImage,cellImage;
    string GroupYears(string text) {
        int start=text.IndexOf('\n');
        if(start<0)return text;
        string years=text.Substring(start+1);
        if(!System.Text.RegularExpressions.Regex.IsMatch(years,@"^\d{4}(, \d{4})+$"))return text;
        string[] entries=years.Split(new string[]{", "},StringSplitOptions.None);
        var rows=new System.Collections.Generic.List<string>();
        for(int i=0;i<entries.Length;i+=4)
            rows.Add(String.Join(", ",entries,i,Math.Min(4,entries.Length-i)));
        return text.Substring(0,start+1)+String.Join("\n",rows.ToArray());
    }
    Bitmap Render(string text) {
        Rectangle area=Screen.FromPoint(Cursor.Position).WorkingArea;
        int width=Math.Max(100,Math.Min(area.Width*3/5,body.Height*23)-2*pad);
        string[] lines=GroupYears(text.Replace("\r","")).Split('\n');
        int y=pad,w=0;
        int[] heights=new int[lines.Length];
        using(Bitmap sample=new Bitmap(1,1))
        using(Graphics g=Graphics.FromImage(sample)){
            for(int i=0;i<lines.Length;i++){
                Font f=i==0 && lines.Length>1?heading:body;
                Size size=TextRenderer.MeasureText(g,lines[i],f,new Size(width,32000),flags);
                heights[i]=Math.Max(f.Height,size.Height)+3;
                w=Math.Max(w,size.Width);
                y+=heights[i];
            }
        }
        int gap=lines.Length>1?pad/2:0;
        Bitmap result=new Bitmap(w+2*pad+8,y+pad+gap);
        using(Graphics g=Graphics.FromImage(result)){
            g.Clear(Color.FromArgb(16,40,66));
            y=pad;
            for(int i=0;i<lines.Length;i++){
                if(i==1)y+=gap;
                Font f=i==0 && lines.Length>1?heading:body;
                TextRenderer.DrawText(g,lines[i],f,new Rectangle(pad,y,Math.Min(width,w+8),heights[i]),
                    i==0?Color.White:Color.FromArgb(220,235,248),flags);
                y+=heights[i];
            }
        }
        return result;
    }
    Size Fit(Bitmap image,Size bounds){
        double scale=Math.Min(1.0,Math.Min((double)bounds.Width/image.Width,(double)bounds.Height/image.Height));
        return new Size(Math.Max(1,(int)(image.Width*scale)),Math.Max(1,(int)(image.Height*scale)));
    }
    Size DisplaySize(Bitmap image){
        Size area=Screen.FromPoint(Cursor.Position).WorkingArea.Size;
        return Fit(image,new Size(area.Width-24,area.Height-48));
    }
    void Popup(object sender,PopupEventArgs e) {
        if(sender==cells){
            if(cellImage==null){e.Cancel=true;return;}
            e.ToolTipSize=DisplaySize(cellImage);
            return;
        }
        string label=Tips.GetToolTip(e.AssociatedControl);
        if(String.IsNullOrEmpty(label)){e.Cancel=true;return;}
        if(regularImage!=null)regularImage.Dispose();
        regularImage=Render(label);
        e.ToolTipSize=DisplaySize(regularImage);
    }
    void Draw(object sender,DrawToolTipEventArgs e){
        e.Graphics.Clear(Color.FromArgb(16,40,66));
        Bitmap image=sender==cells?cellImage:regularImage;
        if(image==null)return;
        Size size=Fit(image,e.Bounds.Size);
        if(size==image.Size)e.Graphics.DrawImageUnscaled(image,e.Bounds.Location);
        else e.Graphics.DrawImage(image,new Rectangle(e.Bounds.Location,size),0,0,image.Width,image.Height,GraphicsUnit.Pixel);
    }
    void Enter(object sender,DataGridViewCellEventArgs e){
        Hide();
        if(e.ColumnIndex<0)return;
        col=e.ColumnIndex;row=e.RowIndex;
        wait.Start();
    }
    void ShowCell(object sender,EventArgs e){
        wait.Stop();
        if(grid.IsDisposed || !grid.Visible || col>=grid.ColumnCount || row>=grid.RowCount)return;
        Point pt=grid.PointToClient(Cursor.Position);
        DataGridView.HitTestInfo hit=grid.HitTest(pt.X,pt.Y);
        if(hit.RowIndex!=row || hit.ColumnIndex!=col)return;
        DataGridViewCell cell=row<0?(DataGridViewCell)grid.Columns[col].HeaderCell:grid[col,row];
        string info=cell.ToolTipText;
        if(String.IsNullOrEmpty(info) && row>=0 && cell.PreferredSize.Width>grid.Columns[col].Width)
            info=Convert.ToString(cell.FormattedValue);
        if(String.IsNullOrWhiteSpace(info))return;
        pending=grid.Columns[col].HeaderText+"\n"+info;
        Rectangle area=Screen.FromPoint(Cursor.Position).WorkingArea;
        if(cellImage!=null)cellImage.Dispose();
        cellImage=Render(pending);
        Size size=DisplaySize(cellImage);
        Point pos=Cursor.Position;
        pos.X=Math.Max(area.Left,Math.Min(pos.X,area.Right-size.Width-8));
        pos.Y=pos.Y+size.Height+body.Height<area.Bottom?pos.Y+body.Height:Math.Max(area.Top,pos.Y-size.Height-10);
        cells.Show(pending,grid,grid.PointToClient(pos),15000);
    }
    void Hide(){ wait.Stop(); if(pending!=null && !grid.IsDisposed)cells.Hide(grid); pending=null; }
    public void Dispose(){wait.Dispose();cells.Dispose();Tips.Dispose();if(cellImage!=null)cellImage.Dispose();if(regularImage!=null)regularImage.Dispose();body.Dispose();heading.Dispose();}
}
public sealed class CareerNavigation : IMessageFilter {
    readonly DataGridView g;
    int horizontal, vertical;
    public CareerNavigation(DataGridView grid) { g=grid; }
    int Area() {
        return Math.Max(1,g.ClientSize.Width-2-SystemInformation.VerticalScrollBarWidth-
            g.Columns.GetColumnsWidth(DataGridViewElementStates.Visible|DataGridViewElementStates.Frozen));
    }
    public void Across(int pixels) {
        if (!g.Visible || g.ColumnCount==0) return;
        int max=Math.Max(0,g.Columns.GetColumnsWidth(DataGridViewElementStates.Visible)-g.ClientSize.Width+2+SystemInformation.VerticalScrollBarWidth);
        g.HorizontalScrollingOffset=Math.Max(0,Math.Min(max,g.HorizontalScrollingOffset+pixels));
    }
    public void Page(int direction) { Across(direction*Math.Max(1,Area()*85/100)); }
    public void DownTo(int index) {
        if (!g.Visible || g.RowCount==0 || g.ClientSize.Height<=g.ColumnHeadersHeight) return;
        int last=Math.Max(0,g.RowCount-Math.Max(1,g.DisplayedRowCount(false)));
        g.FirstDisplayedScrollingRowIndex=Math.Max(0,Math.Min(last,index));
    }
    public bool PreFilterMessage(ref Message m) {
        if (m.Msg!=0x20A && m.Msg!=0x20E && m.Msg!=0x100) return false;
        if (g.IsDisposed || !g.IsHandleCreated || !g.Visible || !g.Enabled || g.RowCount==0) return false;
        Form f=g.FindForm();
        if (f==null || !f.Enabled || f.WindowState==FormWindowState.Minimized) return false;
        try {
            int top=Math.Max(0,g.FirstDisplayedScrollingRowIndex);
            int page=Math.Max(1,((CareerViewGrid)g).PageRows()-1);
            if (m.Msg==0x100) {
                if (!f.ContainsFocus || Control.ModifierKeys!=Keys.None) return false;
                switch ((Keys)m.WParam.ToInt32()) {
                    case Keys.Home: DownTo(0);break;
                    case Keys.End: DownTo(g.RowCount);break;
                    case Keys.PageUp: DownTo(top-page);break;
                    case Keys.PageDown: DownTo(top+page);break;
                    default:return false;
                }
                return true;
            }
            if (!g.ClientRectangle.Contains(g.PointToClient(Cursor.Position))) return false;
            int delta=(short)(m.WParam.ToInt64()>>16);
            if (m.Msg==0x20E || (Control.ModifierKeys & Keys.Shift)!=0) {
                horizontal+=(m.Msg==0x20E?delta:-delta)*Math.Max(48,Area()/7);
                Across(horizontal/120); horizontal%=120;
            } else {
                int lines=SystemInformation.MouseWheelScrollLines;
                vertical-=delta*(lines<0?page:Math.Min(page,lines));
                if (vertical/120!=0) DownTo(top+vertical/120);
                vertical%=120;
            }
            return true;
        } catch (InvalidOperationException) { return false; }
          catch (ArgumentException) { return false; }
    }
}
// Begin running lines 284
public static class Running284 {
    private static string Rate(decimal? value, int digits, bool trim) {
        if (!value.HasValue) return null;
        string s = Math.Round(value.Value,digits,MidpointRounding.ToEven)
            .ToString("F"+digits,System.Globalization.CultureInfo.InvariantCulture);
        return trim && s.StartsWith("0.") ? s.Substring(1) : s;
    }
    public static string IP(int outs) {
        return (outs/3).ToString()+"."+(outs%3).ToString();
    }
    // Input is a single player's chronological season. Never modify cached strings.
    public static object[][] Lines(string[][] games, bool pitching) {
        return Calculate287(games,pitching,false);
    }
    public static object[][] Calculate287(string[][] games, bool pitching, bool totalsOnly) {
        int original=pitching ? 23 : 24;
        int width=original+(pitching ? 8 : 9);
        var result=new object[totalsOnly ? 1 : games.Length+1][];
        var total=new object[width];
        total[0]="Log total";
        int?[] n=new int?[original];
        for(int j=6;j<original-1;j++) n[j]=0;
        int w=0,l=0,sv=0;
        for(int i=0;i<games.Length;i++) {
            string[] data=games[i];
            bool emit=!totalsOnly || i==games.Length-1;
            for(int j=6;j<original-1;j++) {
                int val;
                if (Int32.TryParse(data[j],out val)) n[j]+=val;
                else n[j]=null;
                total[j]=n[j];
            }
            if (pitching) {
                foreach(string dec in data[5].Split('/')) {
                    if(dec=="W") w++;
                    if(dec=="L") l++;
                    if(dec=="SV") sv++;
                }
            }
            if(!emit) continue;
            int k=original;
            var row=new object[width];
            Array.Copy(data,row,original);
            if(pitching) {
                int outs;
                if(Int32.TryParse(data[6],out outs)) row[6]=IP(outs);
                decimal? divisor=n[6]>0 ? (decimal?)n[6] : null;
                total[4]=sv+" SV";
                total[5]=row[k++]=w+"-"+l;
                row[k++]=Rate(27m*n[9]/divisor,2,false);
                row[k++]=Rate(3m*(n[7]+n[10])/divisor,3,false);
                total[6]=row[k++]=n[6].HasValue ? IP(n[6].Value) : null;
                row[k++]=n[11];
                row[k++]=sv;
                row[k++]=Rate(27m*n[11]/divisor,1,false);
                row[k++]=Rate(27m*n[10]/divisor,1,false);
            } else {
                decimal? ab=n[7]>0 ? (decimal?)n[7] : null;
                int? denom=n[7]+n[14]+n[18]+n[20];
                decimal? obp=denom>0 ? (decimal?)(n[9]+n[14]+n[18])/denom : null;
                decimal? slg=(n[9]+n[10]+2*n[11]+3*n[12])/ab;
                row[k++]=Rate(n[9]/ab,3,true);
                row[k++]=Rate(obp,3,true);
                row[k++]=Rate(slg,3,true);
                row[k++]=Rate(obp+slg,3,true);
                row[k++]=n[9]; row[k++]=n[12]; row[k++]=n[13];
                row[k++]=n[8]; row[k++]=n[16];
            }
            if(!totalsOnly) result[i]=row;
            Array.Copy(row,original,total,original,width-original);
        }
        result[result.Length-1]=total;
        return result;
    }
}
public static class Splits285 {
    private const string Breaks="1933-07-06|1934-07-10|1935-07-08|1936-07-07|1937-07-07|1938-07-06|1939-07-11|1940-07-09|1941-07-08|1942-07-06|1943-07-13|1944-07-11|1946-07-09|1947-07-08|1948-07-13|1949-07-12|1950-07-11|1951-07-10|1952-07-08|1953-07-14|1954-07-13|1955-07-12|1956-07-10|1957-07-09|1958-07-08|1959-07-07|1960-07-11|1961-07-11|1962-07-10|1963-07-09|1964-07-07|1965-07-13|1966-07-12|1967-07-11|1968-07-09|1969-07-23|1970-07-14|1971-07-13|1972-07-25|1973-07-24|1974-07-23|1975-07-15|1976-07-13|1977-07-19|1978-07-11|1979-07-17|1980-07-08|1981-08-09|1982-07-13|1983-07-06|1984-07-10|1985-07-16|1986-07-15|1987-07-14|1988-07-12|1989-07-11|1990-07-10|1991-07-09|1992-07-14|1993-07-13|1994-07-12|1995-07-11|1996-07-09|1997-07-08|1998-07-07|1999-07-13|2000-07-11|2001-07-10|2002-07-09|2003-07-15|2004-07-13|2005-07-12|2006-07-11|2007-07-10|2008-07-15|2009-07-14|2010-07-13|2011-07-12|2012-07-10|2013-07-16|2014-07-15|2015-07-14|2016-07-12|2017-07-11|2018-07-17|2019-07-09|2021-07-13|2022-07-19|2023-07-11|2024-07-16|2025-07-15";
    public static string Cut(string year) {
        int i=Breaks.IndexOf(year+"-",StringComparison.Ordinal);
        return i<0 ? year+"-07-01" : Breaks.Substring(i,10);
    }
    public static bool HasBreak(string year) {
        return Breaks.Contains(year+"-");
    }
    public static string Key(string[] r,string by) {
        switch(by) {
            case "Month": return r[0].Substring(0,7);
            case "Home / away": return r[2].StartsWith("@ ") ? "Away" : "Home";
            case "Opponent": return r[2].Substring(r[2].IndexOf(' ')+1);
            case "Club": return r[1];
            case "Park": return r[r.Length-1]=="" ? "Unknown" : r[r.Length-1];
            case "Half": return String.CompareOrdinal(r[0].Substring(0,10),Cut(r[0].Substring(0,4)))<0 ? "First" : "Second";
            case "Role": return r[4]=="SP" ? "Start" : r[4]=="RP" ? "Relief" : "Unknown";
            default: return r[0];
        }
    }
    public static int[] Select(string[][] games,string from,string to,string[] fields,string[] filters,int recent) {
        var selected=new System.Collections.Generic.List<int>();
        for(int i=0;i<games.Length;i++) {
            string date=games[i][0].Substring(0,10);
            if(String.CompareOrdinal(date,from)<0 || String.CompareOrdinal(date,to)>0) continue;
            int j=0;
            for(;j<fields.Length;j++)
                if(filters[j]!="" && Key(games[i],fields[j])!=filters[j]) break;
            if(j==fields.Length) selected.Add(i);
        }
        if(recent>0 && selected.Count>recent) selected.RemoveRange(0,selected.Count-recent);
        return selected.ToArray();
    }
    public static object[] Total(string[][] games,int[] indexes,bool pitch) {
        if(indexes.Length==0) return null;
        string[][] subset=new string[indexes.Length][];
        for(int i=0;i<subset.Length;i++) subset[i]=games[indexes[i]];
        return Running284.Calculate287(subset,pitch,true)[0];
    }
}
public static class Highlights286 {
    static int N(string[] row,int j) {
        int v;
        return Int32.TryParse(row[j],out v) ? v : -1;
    }
    static string V(string[] r,int j) { return N(r,j)<0 ? "?" : r[j]; }
    // Original Bill James Game Score. IP in the archive is an out count.
    public static int? Score(string[] r) {
        if(r[4]!="SP") return null;
        for(int j=6;j<=11;j++) if(N(r,j)<0) return null;
        int outs=N(r,6);
        return 50+outs+2*Math.Max(0,outs/3-4)+N(r,11)-2*(N(r,7)+N(r,8)+N(r,9))-N(r,10);
    }
    // MLB regular-season perfect games in the archive's date range.
    const string PerfectDates="1904-05-05 1908-10-02 1922-04-30 1964-06-21 1965-09-09 1968-05-08 1981-05-15 1984-09-30 1988-09-16 1991-07-28 1994-07-28 1998-05-17 1999-07-18 2004-05-18 2009-07-23 2010-05-09 2010-05-29 2012-04-21 2012-06-13 2012-08-15 2023-06-28";
    public static string Feat(string[] r,bool pitch) {
        var tags=new System.Collections.Generic.List<string>();
        if(pitch) {
            bool cg=r[4]=="SP" && N(r,20)==1;
            if(cg && N(r,6)>=27 && N(r,7)==0) {
                bool perfect=N(r,6)==27 && N(r,13)==27 && N(r,8)==0 && N(r,10)==0 &&
                    N(r,15)==0 && PerfectDates.Contains(r[0].Substring(0,10));
                tags.Add(perfect ? "Perfect game" : "No-hitter");
            } else if(cg && N(r,8)==0) tags.Add("Shutout");
            if(N(r,11)>=10) tags.Add(r[11]+" SO");
            if(Score(r)>=80) tags.Add("Game Score 80+");
            if(r[4]=="RP" && N(r,11)>=5 && N(r,8)==0) tags.Add("Scoreless relief");
        } else {
            int h=N(r,9),d=N(r,10),t=N(r,11),hr=N(r,12);
            if(d>0 && t>0 && hr>0 && h>d+t+hr) tags.Add("Cycle");
            if(h>=4) tags.Add(h+" hits");
            if(hr>=2) tags.Add(hr+" HR");
            if(N(r,13)>=5) tags.Add(r[13]+" RBI");
            if(N(r,16)>=2) tags.Add(r[16]+" SB");
        }
        return String.Join(", ",tags.ToArray());
    }
    // 1 advances, 0 is neutral, -1 ends the run. Never bridge unknown outcomes.
    static int Step(string[] r,string kind) {
        if(kind=="Winning decisions") return r[5].Contains("W") ? 1 : r[5]=="L" || r[5]=="" ? -1 : 0;
        if(kind=="Scoreless outings") return N(r,8)==0 ? 1 : -1;
        if(N(r,9)>0) return 1;
        if(kind=="On base" && (N(r,14)>0 || N(r,18)>0)) return 1;
        if(N(r,6)==0) return 0;
        if(N(r,9)<0 || N(r,7)!=0 || N(r,20)>0) return -1;
        if(kind=="On base" && (N(r,14)!=0 || N(r,18)!=0)) return -1;
        if(N(r,20)==0 || (N(r,6)>0 && N(r,6)==N(r,14)+N(r,18)+N(r,19))) return 0;
        return -1;
    }
    public static int[] Longest(string[][] rows,string kind) {
        int first=0,len=0;
        int[] best={0,0,0};
        for(int i=0;i<rows.Length;i++) {
            int step=Step(rows[i],kind);
            if(step<0) len=0;
            if(step!=1) continue;
            if(len==0) first=i;
            if(++len>best[0]) { best[0]=len; best[1]=first; best[2]=i; }
        }
        return best;
    }
    static int? Bases(string[] r) {
        for(int j=9;j<=12;j++) if(N(r,j)<0) return null;
        return N(r,9)+N(r,10)+2*N(r,11)+3*N(r,12);
    }
    public static string[][] Build(string[][] rows,bool pitch) {
        var output=new System.Collections.Generic.List<string[]>();
        string[] kinds=pitch ? new string[]{"Winning decisions","Scoreless outings"} : new string[]{"Hitting","On base"};
        foreach(string kind in kinds) {
            int[] run=Longest(rows,kind);
            if(run[0]>=2) output.Add(new string[]{rows[run[1]][0],rows[run[2]][0],kind,"","",run[0]+(kind=="Winning decisions" ? " consecutive wins" : " games"),""});
        }
        int? best=null;
        foreach(string[] r in rows) {
            int? value=pitch ? Score(r) : Bases(r);
            if(value.HasValue && (!best.HasValue || value>best)) best=value;
        }
        for(int i=0;i<rows.Length;i++) {
            string[] r=rows[i];
            string tag=Feat(r,pitch);
            int? value=pitch ? Score(r) : Bases(r);
            if(value.HasValue && value==best && (pitch || value>0))
                tag=(pitch ? "Top start" : "Most total bases")+(tag.Length>0 ? ", "+tag : "");
            if(tag.Length==0) continue;
            string line=pitch ? (N(r,6)<0 ? "?" : Running284.IP(N(r,6)))+" IP, "+V(r,7)+" H, "+V(r,9)+" ER, "+V(r,10)+" BB, "+V(r,11)+" SO" :
                V(r,9)+" for "+V(r,7)+", "+V(r,8)+" R, "+V(r,12)+" HR, "+V(r,13)+" RBI, "+V(r,16)+" SB";
            output.Add(new string[]{r[0],r[0],tag,r[1]+"  "+r[2],r[3],line,value.ToString()});
        }
        return output.ToArray();
    }
}
// End running lines 284
public sealed class SplitWindow285 : Form {
    readonly string[][] games;
    readonly object[][] full;
    readonly bool pitch;
    readonly FlowLayoutPanel bar=new FlowLayoutPanel();
    readonly DataGridView table=new DataGridView();
    readonly Label status=new Label();
    readonly ComboBox group, recent;
    readonly DateTimePicker start,end;
    readonly string[] fields;
    readonly ComboBox[] filters;
    readonly int[] columns;
    readonly string[] headings;
    readonly string year;
    bool ready;
    ComboBox Pick(string name,string[] values) {
        ComboBox b=new ComboBox();
        b.DropDownStyle=ComboBoxStyle.DropDownList;
        b.AccessibleName=name;
        int width=0;
        foreach(string v in values) {
            b.Items.Add(v);
            width=Math.Max(width,TextRenderer.MeasureText(v,Font).Width);
        }
        b.Font=Font;
        b.Margin=new Padding(Math.Max(4,Font.Height/7));
        b.Width=width+SystemInformation.VerticalScrollBarWidth+Font.Height;
        b.DropDownWidth=b.Width+SystemInformation.VerticalScrollBarWidth;
        b.SelectedIndex=0;
        b.SelectedIndexChanged+=Changed;
        bar.Controls.Add(b);
        return b;
    }
    DateTimePicker Calendar(string name,DateTime initial) {
        DateTimePicker b=new DateTimePicker();
        b.AccessibleName=name;
        b.Format=DateTimePickerFormat.Custom;
        b.CustomFormat="yyyy-MM-dd";
        b.MinDate=new DateTime(initial.Year,1,1);
        b.MaxDate=new DateTime(initial.Year,12,31);
        b.Value=initial;
        b.Font=Font;
        b.Margin=new Padding(Math.Max(4,Font.Height/7));
        b.Width=TextRenderer.MeasureText("8888-88-88",Font).Width+2*Font.Height;
        b.ValueChanged+=Changed;
        bar.Controls.Add(b);
        return b;
    }
    void Caption(string s) {
        var label=new Label();
        label.AutoSize=true; label.Text=s; label.Margin=new Padding(8,Math.Max(7,Font.Height/3),2,0);
        bar.Controls.Add(label);
    }
    readonly bool reliable287;
    readonly string coverage287;
    string[][] highlights287;
    public SplitWindow285(string title,string[][] source,bool pitching,Font body,Font bold,Font controls,Color accent,Rectangle bounds,bool reliable,string coverage) {
        reliable287=reliable; coverage287=coverage;
        games=source; pitch=pitching; full=Running284.Lines(games,pitch);
        year=games[0][0].Substring(0,4);
        AutoScaleMode=AutoScaleMode.None; Font=controls;
        BackColor=Color.FromArgb(245,248,251); ForeColor=Color.FromArgb(23,43,62);
        Text=title+"  |  "+year+(pitch ? "  |  Pitching splits" : "  |  Batting splits");
        StartPosition=FormStartPosition.CenterParent;
        Size=new Size((int)(bounds.Width*.88),(int)(bounds.Height*.72));
        MinimumSize=new Size(Math.Min(Width,32*controls.Height),Math.Min(Height,17*controls.Height));
        KeyPreview=true;
        KeyDown+=delegate(object sender,KeyEventArgs e){ if(e.KeyCode==Keys.Escape) Close(); };
        bar.Dock=DockStyle.Top; bar.AutoSize=true; bar.WrapContents=true; bar.Padding=new Padding(5);
        bar.Font=controls;
        bar.Padding=new Padding(Math.Max(8,controls.Height/3));
        fields=pitch ? new string[]{"Month","Home / away","Opponent","Club","Park","Half","Role"} :
                       new string[]{"Month","Home / away","Opponent","Club","Park","Half"};
        var views=new System.Collections.Generic.List<string>(fields);
        views.Add("Games"); views.Add("Highlights");
        Caption("Group by"); group=Pick("Group by",views.ToArray());
        recent=Pick("Most recent matching appearances",new string[]{"All games","Last 7","Last 15","Last 30"});
        Caption("From"); start=Calendar("From",new DateTime(Int32.Parse(year),1,1));
        Caption("To"); end=Calendar("To",new DateTime(Int32.Parse(year),12,31));
        Button reset=new Button();
        reset.Text="Reset"; reset.AutoSize=true; reset.Click+=ResetFilters;
        bar.Controls.Add(reset);
        Button highlights=new Button();
        highlights.Text="Highlights"; highlights.AutoSize=true;
        highlights.Click+=delegate { group.SelectedItem="Highlights"; };
        bar.Controls.Add(highlights); bar.SetFlowBreak(highlights,true);
        table.CellDoubleClick+=OpenHighlight286;
        filters=new ComboBox[fields.Length];
        for(int j=0;j<fields.Length;j++) {
            var values=new System.Collections.Generic.List<string>();
            foreach(string[] r in games) {
                string key=Splits285.Key(r,fields[j]);
                if(!values.Contains(key)) values.Add(key);
            }
            values.Sort(StringComparer.Ordinal);
            values.Insert(0,"All "+(fields[j]=="Home / away" ? "venues" : fields[j]=="Half" ? "halves" : fields[j].ToLowerInvariant()+"s"));
            filters[j]=Pick(fields[j],values.ToArray());
        }
        columns=pitch ? new int[]{23,28,6,24,25,7,8,9,10,11,12,13,29,30,20,21} :
                        new int[]{6,7,8,9,10,11,12,13,14,15,16,17,24,25,26,27};
        headings=(pitch ? "W-L SV IP ERA WHIP H R ER BB SO HR BF K/9 BB/9 CG SHO" :
                          "PA AB R H 2B 3B HR RBI BB SO SB CS AVG OBP SLG OPS").Split(' ');
        table.Dock=DockStyle.Fill; table.ReadOnly=true; table.AllowUserToAddRows=false;
        table.AllowUserToDeleteRows=false; table.RowHeadersVisible=false;
        table.Font=body; table.DefaultCellStyle.Font=body; table.DefaultCellStyle.Alignment=DataGridViewContentAlignment.MiddleRight;
        table.EnableHeadersVisualStyles=false; table.ColumnHeadersDefaultCellStyle.Font=bold;
        table.ColumnHeadersDefaultCellStyle.WrapMode=DataGridViewTriState.False;
        table.ColumnHeadersHeightSizeMode=DataGridViewColumnHeadersHeightSizeMode.AutoSize;
        table.DefaultCellStyle.WrapMode=DataGridViewTriState.False;
        table.ColumnHeadersDefaultCellStyle.Alignment=DataGridViewContentAlignment.MiddleCenter;
        table.GridColor=Color.FromArgb(216,224,232);
        table.DefaultCellStyle.ForeColor=Color.FromArgb(16,32,48);
        table.DefaultCellStyle.SelectionBackColor=Color.FromArgb(201,226,250);
        table.DefaultCellStyle.SelectionForeColor=Color.FromArgb(10,33,56);
        int pad=Math.Max(4,controls.Height/6);
        table.DefaultCellStyle.Padding=new Padding(pad,pad, pad,pad);
        table.ColumnHeadersDefaultCellStyle.Padding=new Padding(pad,pad+1,pad,pad+1);
        table.RowTemplate.Height=Math.Max(body.Height,controls.Height)+pad*2+4;
        table.ScrollBars=ScrollBars.Both;
        table.AutoSizeColumnsMode=DataGridViewAutoSizeColumnsMode.None;
        table.AlternatingRowsDefaultCellStyle.BackColor=Color.AliceBlue;
        table.SelectionMode=DataGridViewSelectionMode.FullRowSelect;
        table.BackgroundColor=Color.White;
        table.ColumnHeadersDefaultCellStyle.BackColor=accent;
        table.ColumnHeadersDefaultCellStyle.ForeColor=accent.GetBrightness()<.55f ? Color.White : Color.Black;
        status.Dock=DockStyle.Top; status.Font=controls; status.UseMnemonic=false;
        status.BackColor=Color.FromArgb(229,239,249);
        status.Padding=new Padding(2*pad,pad,2*pad,pad);
        status.SizeChanged+=delegate { FitStatus(); };
        status.TextChanged+=delegate { FitStatus(); };
        Controls.Add(table); Controls.Add(status); Controls.Add(bar);
        ResizeEnd+=delegate { if(ready) FitGrid(); };
        Shown+=delegate {
            ready=true;
            RefreshRows();
            group.Focus();
            table.ClearSelection();
        };
    }
    void FitStatus() {
        int w=status.ClientSize.Width-status.Padding.Horizontal-8;
        if(w<40 || status.Text.Length==0) return;
        int h=TextRenderer.MeasureText(status.Text,status.Font,new Size(w,10000),
            TextFormatFlags.WordBreak | TextFormatFlags.NoPrefix).Height+status.Padding.Vertical+6;
        if(status.Height!=h) status.Height=h;
    }
    void FitGrid() {
        if(!table.IsHandleCreated || table.Columns.Count==0) return;
        if(table.Rows.Count>0) table.AutoResizeRows(DataGridViewAutoSizeRowsMode.AllCells);
        int width=SystemInformation.VerticalScrollBarWidth+4;
        int extra=Math.Max(6,Font.Height/4);
        foreach(DataGridViewColumn col in table.Columns) {
            int preferred=col.GetPreferredWidth(DataGridViewAutoSizeColumnMode.AllCells,true)+extra;
            int head=TextRenderer.MeasureText(col.HeaderText,table.ColumnHeadersDefaultCellStyle.Font).Width
                +table.ColumnHeadersDefaultCellStyle.Padding.Horizontal+extra;
            col.MinimumWidth=Math.Max(head,preferred);
            col.Width=col.MinimumWidth;
            width+=col.Width;
        }
        // Share spare space without squeezing measurements on a smaller monitor.
        int spare=table.ClientSize.Width-width;
        if(spare>0) {
            foreach(DataGridViewColumn col in table.Columns)
                col.Width+=spare/table.Columns.Count;
        }
        table.Columns[0].Frozen=true;
        table.ClearSelection();
    }
    string low286,high286;
    void OpenHighlight286(object sender,DataGridViewCellEventArgs e) {
        if(group.Text!="Highlights" || e.RowIndex<0) return;
        string[] hit=table.Rows[e.RowIndex].Tag as string[];
        if(hit==null) return;
        ready=false;
        foreach(ComboBox b in filters) b.SelectedIndex=0;
        recent.SelectedIndex=0;
        start.Value=DateTime.ParseExact(hit[0].Substring(0,10),"yyyy-MM-dd",System.Globalization.CultureInfo.InvariantCulture);
        end.Value=DateTime.ParseExact(hit[1].Substring(0,10),"yyyy-MM-dd",System.Globalization.CultureInfo.InvariantCulture);
        group.SelectedItem="Games";
        low286=hit[0]; high286=hit[1];
        ready=true;
        RefreshRows();
    }
    void ShowHighlights286() {
        Column("From"); Column("Through"); Column("Highlight"); Column("Matchup"); Column("Result");
        Column("Performance"); Column(pitch ? "Game Score" : "TB");
        foreach(int j in new int[]{0,1,2,3,4,5})
            table.Columns[j].DefaultCellStyle.Alignment=DataGridViewContentAlignment.MiddleLeft;
        table.Columns[6].ToolTipText=pitch ? "Original Bill James Game Score, starts only" : "Total bases";
        if(highlights287==null) highlights287=Highlights286.Build(games,pitch);
        foreach(string[] hit in highlights287) {
            if(!reliable287 && hit[0]!=hit[1]) continue;
            int i=table.Rows.Add(hit[0],hit[0]==hit[1] ? "" : hit[1],hit[2],hit[3],hit[4],hit[5],hit[6]);
            table.Rows[i].Tag=hit;
            table.Rows[i].Cells[2].Style.Font=table.ColumnHeadersDefaultCellStyle.Font;
            if(hit[0]!=hit[1]) table.Rows[i].DefaultCellStyle.BackColor=Color.FromArgb(211,226,240);
        }
        status.Text=coverage287+"   |   "+(table.Rows.Count==0 ? "No qualifying highlights." :
            "Double-click a row to open the games. Filters apply outside Highlights.")+
            Environment.NewLine+(!reliable287 ? "Streaks hidden because coverage or game order is uncertain. Rankings use available games." :
            (pitch ? "Longest winning and scoreless runs. Game Score applies to starts." :
            "Longest hitting and on-base streaks. Most total bases includes ties."));
    }
    void ResetFilters(object sender,EventArgs e) {
        low286=high286=null;
        ready=false;
        foreach(ComboBox b in filters) b.SelectedIndex=0;
        recent.SelectedIndex=group.SelectedIndex=0; start.Value=start.MinDate; end.Value=end.MaxDate;
        ready=true; RefreshRows();
    }
    void Changed(object sender,EventArgs e) { if(ready) { low286=high286=null; RefreshRows(); } }
    string DateKey(DateTimePicker p) { return p.Value.ToString("yyyy-MM-dd",System.Globalization.CultureInfo.InvariantCulture); }
    void Column(string title) {
        int i=table.Columns.Add("c"+table.Columns.Count,title);
        table.Columns[i].SortMode=DataGridViewColumnSortMode.NotSortable;
    }
    void Put(string name,int count,object[] line,bool detail,int index) {
        var cells=new System.Collections.Generic.List<object>();
        if(!detail && group.Text=="Month" && name.Length==7 && name[4]=='-')
            name=System.Globalization.CultureInfo.InvariantCulture.DateTimeFormat.GetMonthName(Int32.Parse(name.Substring(5)));
        cells.Add(name);
        if(detail) {
            cells.Add(index<0 ? count+" G" : line[1]); cells.Add(index<0 ? "" : line[2]);
            cells.Add(index<0 ? "" : line[3]); cells.Add(index<0 ? "" : line[pitch?4:5]);
            if(pitch) cells.Add(index<0 ? "" : line[5]);
        } else cells.Add(count);
        foreach(int j in columns) {
            if(detail && j>=(pitch?23:24)) {
                if(j==28 && pitch && index>=0) cells.Add(line[5].ToString().Contains("SV") ? 1 : 0);
                else cells.Add(index<0 ? null : full[index][j]);
            } else cells.Add(line[j]);
        }
        if(detail && pitch) cells.Add(index<0 ? null : (object)Highlights286.Score(games[index]));
        int n=table.Rows.Add(cells.ToArray());
        if(name=="Selected") {
            table.Rows[n].DefaultCellStyle.BackColor=Color.FromArgb(211,226,240);
            table.Rows[n].DefaultCellStyle.Font=table.ColumnHeadersDefaultCellStyle.Font;
        }
    }
    void RefreshRows() {
        string[] chosen=new string[fields.Length];
        for(int i=0;i<fields.Length;i++) chosen[i]=filters[i].SelectedIndex>0 ? filters[i].Text : "";
        int[] take={0,7,15,30};
        int[] matches=Splits285.Select(games,DateKey(start),DateKey(end),fields,chosen,take[recent.SelectedIndex]);
        bool highlights=group.Text=="Highlights";
        start.Enabled=end.Enabled=recent.Enabled=!highlights;
        foreach(ComboBox b in filters) b.Enabled=!highlights;
        if(low286!=null) matches=Array.FindAll(matches,delegate(int i) {
            return String.CompareOrdinal(games[i][0],low286)>=0 && String.CompareOrdinal(games[i][0],high286)<=0;
        });
        bool detail=group.Text=="Games";
        table.SuspendLayout();
        try {
            table.Columns.Clear();
            if(highlights) { ShowHighlights286(); return; }
            Column(detail ? "Date" : group.Text);
            if(detail) { Column("Team"); Column("Opp"); Column("Result"); Column("Role"); if(pitch) Column("Dec"); }
            else Column("G");
            for(int i=0;i<columns.Length;i++) {
                bool ytd=detail && columns[i]>=(pitch?23:24) && !(pitch && columns[i]==28);
                Column((ytd ? "YTD " : "")+headings[i]);
            }
            table.Columns[0].DefaultCellStyle.Alignment=DataGridViewContentAlignment.MiddleLeft;
            if(detail && pitch) Column("Game Score");
            string half=(Splits285.HasBreak(year) ? "All-Star cutoff " : "Calendar cutoff ")+Splits285.Cut(year);
            if(matches.Length==0) {
                status.Text=start.Value>end.Value ? "From must be on or before To." : "No matching appearances. Change a filter or choose Reset.";
                return;
            }
            var sets=new System.Collections.Generic.SortedDictionary<string,System.Collections.Generic.List<int>>(StringComparer.Ordinal);
            foreach(int index in matches) {
                if(detail) { Put(games[index][0],1,full[index],true,index); continue; }
                string key=Splits285.Key(games[index],group.Text);
                if(!sets.ContainsKey(key)) sets[key]=new System.Collections.Generic.List<int>();
                sets[key].Add(index);
            }
            foreach(var pair in sets)
                Put(pair.Key,pair.Value.Count,Splits285.Total(games,pair.Value.ToArray(),pitch),false,-1);
            object[] totals=matches.Length==games.Length ? full[games.Length] : Splits285.Total(games,matches,pitch);
            Put("Selected",matches.Length,totals,detail,-1);
            status.Text=(reliable287 ? "" : coverage287+"   |   ")+(low286==null ? "" : low286+" to "+high286+"   |   ")+matches.Length+" of "+games.Length+" appearances   |   "+half+"   |   Selected   "+
                (pitch ? totals[23]+"   "+totals[6]+" IP   "+totals[24]+" ERA   "+totals[25]+" WHIP" :
                         totals[24]+" AVG   "+totals[25]+" OBP   "+totals[26]+" SLG   "+totals[27]+" OPS")+
                Environment.NewLine+(detail ? "YTD includes all earlier games. Selected totals use only matching games." :
                "Group by Games to see individual appearances. Recent games are selected after filtering.");
        } finally {
            table.ResumeLayout(true);
            FitGrid();
        }
    }
}

public sealed class CareerViewGrid : DataGridView {
    public void LoadGameRows283(string[][] games, Font bold, Color totalColor, bool pitching) {
        object[][] lines=Running284.Lines(games,pitching);
        var batch=new DataGridViewRow[lines.Length];
        for(int i=0;i<lines.Length;i++) {
            var row=(DataGridViewRow)RowTemplate.Clone();
            row.CreateCells(this,lines[i]);
            if(i==games.Length) {
                row.DefaultCellStyle.Font=bold;
                row.DefaultCellStyle.BackColor=totalColor;
            } else {
                for(int j=9;j<=21;j++) {
                    int value;
                    if(!Int32.TryParse(games[i][j],out value)) continue;
                    if(pitching ? ((j==11 && value>=10) || (j==21 && value==1))
                                : ((j==12 && value>0) || ((j==9 || j==13) && value>=3)))
                        row.Cells[j].Style.Font=bold;
                }
            }
            batch[i]=row;
        }
        Rows.AddRange(batch);
    }

    sealed class Footer : Panel {
        readonly CareerViewGrid owner;
        public Footer(CareerViewGrid grid) {
            owner=grid; DoubleBuffered=true; TabStop=false;
            BackColor=Color.FromArgb(222,235,231); ForeColor=Color.FromArgb(17,48,48);
            AccessibleName="Historical career totals";
        }
        protected override void OnPaint(PaintEventArgs e) {
            DataGridViewRow r=owner.pinned;
            if (r==null || r.DataGridView!=owner || r.Index<0) return;
            Graphics g=e.Graphics;
            foreach (DataGridViewColumn c in owner.Columns) {
                if (!c.Visible || !c.Displayed) continue;
                Rectangle box=owner.GetCellDisplayRectangle(c.Index,-1,false);
                Rectangle clip=owner.GetCellDisplayRectangle(c.Index,-1,true);
                clip.Offset(-Left,0);clip.Y=0;clip.Height=Height;
                if (clip.Width<1) continue;
                DataGridViewCell cell=r.Cells[c.Index];
                DataGridViewCellStyle style=cell.InheritedStyle;
                box.X+=style.Padding.Left-Left+1;
                box.Width-=style.Padding.Horizontal+2;
                box.Y=0;box.Height=Height;
                if (box.Width<1) continue;
                TextFormatFlags flags=TextFormatFlags.SingleLine|TextFormatFlags.VerticalCenter|TextFormatFlags.NoPrefix|TextFormatFlags.PreserveGraphicsClipping;
                if (style.Alignment==DataGridViewContentAlignment.MiddleRight) flags|=TextFormatFlags.Right;
                if (style.Alignment==DataGridViewContentAlignment.MiddleCenter) flags|=TextFormatFlags.HorizontalCenter;
                var saved=g.Save();
                g.IntersectClip(clip);
                TextRenderer.DrawText(g,Convert.ToString(cell.Value),style.Font,box,ForeColor,flags);
                g.Restore(saved);
            }
            using (Pen pen=new Pen(Color.FromArgb(120,ForeColor))) g.DrawLine(pen,0,0,Width,0);
        }
    }
    // Draw guides only in the data area, preserving native cell styles and dimensions.
    int guideRow220=-1;
    void GuideRow220(int next) {
        if(next==guideRow220)return;
        int old=guideRow220;
        guideRow220=next;
        if(old>=0 && old<RowCount)InvalidateRow(old);
        if(next>=0 && next<RowCount)InvalidateRow(next);
    }
    protected override void OnRowPostPaint(DataGridViewRowPostPaintEventArgs e) {
        base.OnRowPostPaint(e);
        if(!Columns.Contains("Team") || !Columns.Contains("G"))return;
        int top=e.RowBounds.Top, bottom=e.RowBounds.Bottom-1;
        int edge=Columns.GetColumnsWidth(DataGridViewElementStates.Visible|DataGridViewElementStates.Frozen);
        int end=Math.Min(ClientSize.Width,Columns.GetColumnsWidth(DataGridViewElementStates.Visible)-HorizontalScrollingOffset);
        if(end<=0 || bottom<=top)return;
        Color ink=DefaultCellStyle.ForeColor;
        if(ink.IsEmpty)ink=ForeColor;
        using(var pen=new Pen(Color.FromArgb(40,ink))){
            foreach(DataGridViewColumn col in Columns){
                if(!col.Visible || !col.Displayed || col.Frozen)continue;
                switch(col.Name){
                    case "G": case "IP": case "BA": case "WHIP": case "TB": case "Awards": case "Inn":
                        int x=GetCellDisplayRectangle(col.Index,e.RowIndex,false).Left;
                        if(x>edge+2 && x<end)e.Graphics.DrawLine(pen,x,top,x,bottom);
                        break;
                }
            }
            if(edge>0 && edge<end){
                pen.Color=Color.FromArgb(92,ink);
                e.Graphics.DrawLine(pen,edge-1,top,edge-1,bottom);
            }
            if(e.RowIndex==guideRow220){
                pen.Color=Color.FromArgb(138,ink);
                e.Graphics.DrawLine(pen,0,bottom,end-1,bottom);
            }
        }
    }
    readonly Footer strip;
    DataGridViewRow pinned;
    TrackBar slider;
    bool busy;
    public CareerViewGrid() {
        DoubleBuffered=true;
        CellMouseEnter+=delegate(object sender,DataGridViewCellEventArgs e){GuideRow220(e.RowIndex);};
        MouseLeave+=delegate {GuideRow220(-1);};
        Scroll+=delegate {GuideRow220(-1);};
        RowsRemoved+=delegate {guideRow220=-1;};
        strip=new Footer(this);strip.Visible=false;Controls.Add(strip);
    }
    public void SetTotalColors(Color bg,Color fg) { strip.BackColor=bg; strip.ForeColor=fg; strip.Invalidate(); }
    public void ConnectSlider(TrackBar t) {
        slider=t;
        t.Scroll+=delegate {
            if (!busy && RowCount>0 && ClientSize.Height>ColumnHeadersHeight)
                FirstDisplayedScrollingRowIndex=Math.Min(RowCount-1,t.Value);
        };
    }
    public int PageRows() {return Math.Max(1,DisplayedRowCount(false)-(strip.Visible?1:0));}
    public void PinTotal(DataGridViewRow row) {pinned=row;RefreshTools();}
    public void RefreshTools() {
        if (strip==null || busy || IsDisposed || Disposing) return;
        busy=true;
        try {
            int bottom=ClientSize.Height-1-(HorizontalScrollBar.Visible?HorizontalScrollBar.Height:0);
            int right=ClientSize.Width-1-(VerticalScrollBar.Visible?VerticalScrollBar.Width:0);
            bool ready=Visible && RowCount>0 && ColumnCount>0 && bottom>ColumnHeadersHeight && right>1;
            if (slider!=null && !slider.IsDisposed) {
                int max=ready?Math.Max(0,RowCount-Math.Max(1,DisplayedRowCount(false))):0;
                slider.Enabled=max>0;
                slider.Maximum=max;
                slider.Value=ready?Math.Max(0,Math.Min(max,FirstDisplayedScrollingRowIndex)):0;
            }
            if (!ready || pinned==null || pinned.DataGridView!=this || pinned.Index<0 ||
                !VerticalScrollBar.Visible || bottom-ColumnHeadersHeight<3*pinned.Height ||
                FirstDisplayedScrollingRowIndex>pinned.Index) { strip.Visible=false;return; }
            int height=pinned.Height;
            if (pinned.Displayed && GetRowDisplayRectangle(pinned.Index,false).Bottom<=bottom) {
                strip.Visible=false;return;
            }
            strip.SetBounds(1,bottom-height,right-1,height);
            strip.Visible=true;strip.BringToFront();strip.Invalidate();
        } finally {busy=false;}
    }
    protected override void OnScroll(ScrollEventArgs e) {base.OnScroll(e);RefreshTools();Invalidate();}
    protected override void OnSizeChanged(EventArgs e) {base.OnSizeChanged(e);RefreshTools();}
    protected override void OnColumnWidthChanged(DataGridViewColumnEventArgs e) {
        base.OnColumnWidthChanged(e); if(strip!=null && strip.Visible) strip.Invalidate();
    }
}
'@
}
$grid = New-Object CareerViewGrid
$grid.Dock = 'Fill'
$grid.Font = $tableFont
$grid.DefaultCellStyle.Font = $tableFont
$grid.EnableHeadersVisualStyles = $false
$grid.ColumnHeadersDefaultCellStyle.Font = $headingFont
$grid.ColumnHeadersHeightSizeMode = 'AutoSize'
$grid.RowTemplate.Height = $tableFont.Height + 8
$grid.DefaultCellStyle.Padding = [Windows.Forms.Padding]::new(5, 4, 5, 4)
$grid.BackgroundColor = $script:theme19.Canvas
$grid.DefaultCellStyle.Alignment = 'MiddleRight'
$grid.ColumnHeadersDefaultCellStyle.Alignment = 'MiddleCenter'
$grid.CellBorderStyle = 'SingleHorizontal'
$grid.GridColor = $script:theme19.Line
$grid.ColumnHeadersDefaultCellStyle.BackColor = $script:theme19.Columns
$grid.AlternatingRowsDefaultCellStyle.BackColor = $script:theme19.Stripe
$grid.AutoSizeRowsMode = 'AllCells'
$grid.AllowUserToResizeRows = $false
$grid.ReadOnly = $true
$grid.AllowUserToAddRows = $false
$grid.RowHeadersVisible = $false
$grid.AutoSizeColumnsMode = 'AllCells'
$defaults = $json.DeserializeObject((Read-Startup125 'pitch-defaults'))
$battingFirst=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/two-way-seasons.json')))

$bio = New-Object Windows.Forms.Label
$bio.Dock = 'Top'
$uiFont = [Drawing.Font]::new('Segoe UI',[single]($fontPixels * 1.10),[Drawing.FontStyle]::Regular,[Drawing.GraphicsUnit]::Pixel)
$bio.Font = $uiFont
$bio.Height = $uiFont.Height + 14
$bio.TextAlign = 'MiddleLeft'
$txArchive = Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/transactions.zip')
$honorArchive = Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/honors.zip')
$profiles = Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/profiles.zip')
$summary = New-Object Windows.Forms.Label
$summary.Dock = 'Top'
$summary.Font = $uiFont
$summary.Height = $uiFont.Height + 12
$summary.AutoEllipsis = $true
$honors = New-Object Windows.Forms.FlowLayoutPanel
$honors.Dock = 'Top'
$honors.WrapContents = $true
$honors.BackColor = $script:theme19.Honors
$awardControls = [ordered]@{}
$leaders213=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/league-titles.json')))
$labels213=@{
    'HR'='Home Run Leader'
    'RBI'='RBI Leader'
    'SB'='Stolen Base Leader'
    'H'='Hits Leader'
    'R'='Runs Leader'
    'W'='Wins Leader'
    'SO'='Strikeout Leader'
    'SV'='Saves Leader'
    'SHO'='Shutout Leader'
    'BA'='Batting Champion'
    'ERA'='ERA Champion'
}
function New-TitleBadge213([string]$code213) {
    $bmp213=[Drawing.Bitmap]::new(96,96)
    $gfx213=[Drawing.Graphics]::FromImage($bmp213)
    $face213=if ($code213 -in 'W','SO','SV','SHO','ERA') { '#80314A' } else { '#123F65' }
    $ink213=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($face213))
    $size213=if ($code213.Length -gt 2) { 32 } elseif ($code213.Length -eq 2) { 42 } else { 51 }
    $font213=[Drawing.Font]::new('Segoe UI',[single]$size213,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
    $fmt213=[Drawing.StringFormat]::new()
    try {
        $gfx213.SmoothingMode='AntiAlias'
        $gfx213.TextRenderingHint='AntiAliasGridFit'
        $gfx213.FillEllipse([Drawing.Brushes]::Goldenrod,1,1,94,94)
        $gfx213.FillEllipse($ink213,7,7,82,82)
        $fmt213.Alignment='Center'
        $fmt213.LineAlignment='Center'
        $fmt213.FormatFlags='NoWrap'
        $gfx213.DrawString($code213,$font213,[Drawing.Brushes]::White,[Drawing.RectangleF]::new(0,0,96,92),$fmt213)
    } finally { $fmt213.Dispose(); $font213.Dispose(); $ink213.Dispose(); $gfx213.Dispose() }
    return $bmp213
}
$awardStrip = [Drawing.Bitmap]::new((Join-Path $PSScriptRoot '../Data/AwardIcons.png'))
$awardPeriod = New-Object Windows.Forms.Label
$awardPeriod.AutoSize = $true
$awardPeriod.Margin = [Windows.Forms.Padding]::new(8,10,10,3)
$honors.Controls.Add($awardPeriod)
$openHonors = { $script:mode='honors'; Update-Card }
$awardPeriod.Add_Click($openHonors)
$champCup=[Drawing.Bitmap]::new(64,64)
$cupGraphics=[Drawing.Graphics]::FromImage($champCup)
$cupGold=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(246,188,48))
$cupEdge=[Drawing.Pen]::new([Drawing.Color]::FromArgb(140,91,15),3)
try {
    $cupGraphics.SmoothingMode='AntiAlias'
    $cupGraphics.DrawEllipse($cupEdge,6,13,18,19)
    $cupGraphics.DrawEllipse($cupEdge,40,13,18,19)
    $bowl=[Drawing.Point[]]@([Drawing.Point]::new(15,10),[Drawing.Point]::new(49,10),[Drawing.Point]::new(45,29),[Drawing.Point]::new(37,38),[Drawing.Point]::new(27,38),[Drawing.Point]::new(19,29))
    $cupGraphics.FillPolygon($cupGold,$bowl)
    $cupGraphics.DrawPolygon($cupEdge,$bowl)
    $cupGraphics.FillRectangle($cupGold,28,38,8,12)
    $cupGraphics.FillRectangle($cupGold,18,50,28,6)
    $cupGraphics.DrawRectangle($cupEdge,18,50,28,6)
} finally { $cupEdge.Dispose(); $cupGold.Dispose(); $cupGraphics.Dispose() }
$championshipClubs=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/championship-clubs.json')))
$i=0
foreach ($spec in @(
    'Hall of Fame (Player)|Hall of Fame',
    'Most Valuable Player|MVP',
    'Cy Young Award|Cy Young',
    'Triple Crown|Triple Crown',
    'Pitching Triple Crown|Pitching Triple Crown',
    'World Series Winner|World Series Winner',
    'World Series MVP|World Series MVP',
    'ALCS MVP|ALCS MVP',
    'NLCS MVP|NLCS MVP',
    'All-Star Game MVP|All-Star MVP',
    'All-Star|All-Star',
    'Rookie of the Year|Rookie of the Year',
    'Gold Glove|Gold Glove',
    'Platinum Glove|Platinum Glove',
    'Silver Slugger|Silver Slugger',
    'Hank Aaron Award|Hank Aaron Award',
    'Roberto Clemente Award|Clemente Award',
    'Reliever of the Year Award|Reliever of the Year',
    'Comeback Player of the Year|Comeback Player',
    'Outstanding DH Award|Outstanding DH',
    'Babe Ruth Award|Babe Ruth Award',
    'All-MLB Team - First Team|All-MLB First Team',
    'All-MLB Team - Second Team|All-MLB Second Team',
    'Lou Gehrig Memorial Award|Gehrig Award',
    'Hutch Award|Hutch Award',
    'Home Run Leader|HR',
    'RBI Leader|RBI',
    'Stolen Base Leader|SB',
    'Hits Leader|H',
    'Runs Leader|R',
    'Wins Leader|W',
    'Strikeout Leader|SO',
    'Saves Leader|SV',
    'Shutout Leader|SHO',
    'Batting Champion|BA',
    'ERA Champion|ERA'
)) {
    $title,$short=$spec.Split('|')
    $badge=[HonorChip203]::new()
    $badge.AutoSize=$true
    $badge.AutoSizeMode='GrowAndShrink'
    $badge.WrapContents=$false
    $side=[Math]::Max(28,$uiFont.Height*2)
    $icon=[HeaderAward217]::new()
    $icon.Size=[Drawing.Size]::new($side,$side)
    $icon.SizeMode='Zoom'
    $icon.Margin=[Windows.Forms.Padding]::new(0,0,4,0)
    $rect=[Drawing.Rectangle]::new((64*$i),0,64,64)
    if ($labels213.ContainsKey($short)) { $icon.Image=New-TitleBadge213 $short } elseif ($title -eq 'World Series Winner') { $icon.Image=$champCup } elseif ($title -eq 'All-Star') {
        $star=[Drawing.Bitmap]::new(64,64)
        $canvas=[Drawing.Graphics]::FromImage($star)
        $gold=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(248,177,16))
        $edge=[Drawing.Pen]::new([Drawing.Color]::Ivory,[single]2)
        try {
            $canvas.SmoothingMode='AntiAlias'
            $points=[Drawing.PointF[]]@(for ($v=0; $v -lt 10; $v++) {
                $angle=($v*36-90)*[Math]::PI/180
                $radius=if ($v % 2) { 12 } else { 30 }
                [Drawing.PointF]::new(32+$radius*[Math]::Cos($angle),34+$radius*[Math]::Sin($angle))
            })
            $canvas.FillPolygon($gold,$points)
            $edge.LineJoin='Round'
            $canvas.DrawPolygon($edge,$points)
        } finally { $canvas.Dispose(); $gold.Dispose(); $edge.Dispose() }
        $icon.Image=$star
    } else {
        $icon.Image=$awardStrip.Clone($rect,$awardStrip.PixelFormat)
        if ($title -eq 'Hall of Fame (Player)') {
            $plaque=[Drawing.Bitmap]::new($icon.Image)
            $icon.Image.Dispose()
            for ($y=0;$y -lt $plaque.Height;$y++) {
                for ($x=0;$x -lt $plaque.Width;$x++) {
                    $pixel=$plaque.GetPixel($x,$y)
                    if (!$pixel.A) { continue }
                    $tone=(0.30*$pixel.R+0.59*$pixel.G+0.11*$pixel.B)/255
                    $bronze=[Drawing.Color]::FromArgb($pixel.A,[int](45+195*$tone),[int](24+153*$tone),[int](15+107*$tone))
                    $plaque.SetPixel($x,$y,$bronze)
                }
            }
            $icon.Image=$plaque
        }
    }
    $caption=New-Object Windows.Forms.Label
    $caption.AutoSize=$true
    $caption.Anchor='Left'
    $caption.TextAlign='MiddleLeft'
    $caption.Margin=[Windows.Forms.Padding]::Empty
    $caption.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.42),'Regular','Pixel')
    $caption.Tag=$short
    $badge.AccessibleName=$title
    $badge.Cursor=[Windows.Forms.Cursors]::Hand
    $badge.Margin=[Windows.Forms.Padding]::new(3,2,4,2)
    $badge.Padding=[Windows.Forms.Padding]::new(8,3,10,3)
    $badge.Controls.Add($icon)
    $badge.Controls.Add($caption)
    foreach ($part in @($badge,$icon,$caption)) { $part.Add_Click($openHonors) }
    $badge.Visible=$false
    $honors.Controls.Add($badge)
    $awardControls[$title]=@{Panel=$badge;Caption=$caption;Icon=$icon}
    if ($title -ne 'World Series Winner') { $i++ }
}
$awardStrip.Dispose()
$crownDetails216=$json.DeserializeObject('{"alexape01|1920":"NL \u00b7 27 W \u00b7 173 SO \u00b7 1.91 ERA","alexape01|1916":"NL \u00b7 33 W \u00b7 167 SO \u00b7 1.55 ERA","alexape01|1915":"NL \u00b7 31 W \u00b7 241 SO \u00b7 1.22 ERA","biebesh01|2020":"AL \u00b7 8 W \u00b7 122 SO \u00b7 1.63 ERA","bondto01|1877":"NL \u00b7 40 W \u00b7 170 SO \u00b7 2.11 ERA","cabremi01|2012":"AL \u00b7 .330 BA \u00b7 44 HR \u00b7 139 RBI","carltst01|1972":"NL \u00b7 27 W \u00b7 310 SO \u00b7 1.97 ERA","clarkjo01|1889":"NL \u00b7 49 W \u00b7 284 SO \u00b7 2.73 ERA","clemero02|1998":"AL \u00b7 20 W (tied) \u00b7 271 SO \u00b7 2.65 ERA","clemero02|1997":"AL \u00b7 21 W \u00b7 292 SO \u00b7 2.05 ERA","cobbty01|1909":"AL \u00b7 .377 BA \u00b7 9 HR \u00b7 107 RBI","fellebo01|1940":"AL \u00b7 27 W \u00b7 261 SO \u00b7 2.61 ERA","foxxji01|1933":"AL \u00b7 .356 BA \u00b7 48 HR \u00b7 163 RBI","gehrilo01|1934":"AL \u00b7 .363 BA \u00b7 49 HR \u00b7 165 RBI","gomezle01|1937":"AL \u00b7 21 W \u00b7 194 SO \u00b7 2.33 ERA","gomezle01|1934":"AL \u00b7 26 W \u00b7 158 SO \u00b7 2.33 ERA","goodedw01|1985":"NL \u00b7 24 W \u00b7 268 SO \u00b7 1.53 ERA","grovele01|1931":"AL \u00b7 31 W \u00b7 175 SO \u00b7 2.06 ERA","grovele01|1930":"AL \u00b7 28 W \u00b7 209 SO \u00b7 2.54 ERA","hinespa01|1878":"NL \u00b7 .358 BA \u00b7 4 HR \u00b7 50 RBI","hornsro01|1925":"NL \u00b7 .403 BA \u00b7 39 HR \u00b7 143 RBI","hornsro01|1922":"NL \u00b7 .401 BA \u00b7 42 HR \u00b7 152 RBI","johnsra05|2002":"NL \u00b7 24 W \u00b7 334 SO \u00b7 2.32 ERA","johnswa01|1924":"AL \u00b7 23 W \u00b7 158 SO \u00b7 2.72 ERA","johnswa01|1918":"AL \u00b7 23 W \u00b7 162 SO \u00b7 1.27 ERA","johnswa01|1913":"AL \u00b7 36 W \u00b7 243 SO \u00b7 1.14 ERA","keefeti01|1888":"NL \u00b7 35 W \u00b7 335 SO \u00b7 1.74 ERA","kershcl01|2011":"NL \u00b7 21 W (tied) \u00b7 248 SO \u00b7 2.28 ERA","kleinch01|1933":"NL \u00b7 .368 BA \u00b7 28 HR \u00b7 120 RBI","koufasa01|1966":"NL \u00b7 27 W \u00b7 317 SO \u00b7 1.73 ERA","koufasa01|1965":"NL \u00b7 26 W \u00b7 382 SO \u00b7 2.04 ERA","koufasa01|1963":"NL \u00b7 25 W (tied) \u00b7 306 SO \u00b7 1.88 ERA","lajoina01|1901":"AL \u00b7 .426 BA \u00b7 14 HR \u00b7 125 RBI","mantlmi01|1956":"AL \u00b7 .353 BA \u00b7 52 HR \u00b7 130 RBI","martipe02|1999":"AL \u00b7 23 W \u00b7 313 SO \u00b7 2.07 ERA","mathech01|1908":"NL \u00b7 37 W \u00b7 259 SO \u00b7 1.43 ERA","mathech01|1905":"NL \u00b7 31 W \u00b7 206 SO \u00b7 1.28 ERA","medwijo01|1937":"NL \u00b7 .374 BA \u00b7 31 HR (tied) \u00b7 154 RBI","newhoha01|1945":"AL \u00b7 25 W \u00b7 212 SO \u00b7 1.81 ERA","peavyja01|2007":"NL \u00b7 19 W \u00b7 240 SO \u00b7 2.54 ERA","radboch01|1884":"NL \u00b7 60 W \u00b7 441 SO \u00b7 1.38 ERA","robinfr02|1966":"AL \u00b7 .316 BA \u00b7 49 HR \u00b7 122 RBI","rusieam01|1894":"NL \u00b7 36 W \u00b7 195 SO \u00b7 2.78 ERA","salech01|2024":"NL \u00b7 18 W \u00b7 225 SO \u00b7 2.38 ERA","santajo01|2006":"AL \u00b7 19 W (tied) \u00b7 245 SO \u00b7 2.77 ERA","skubata01|2024":"AL \u00b7 18 W \u00b7 228 SO \u00b7 2.39 ERA","vanceda01|1924":"NL \u00b7 28 W \u00b7 262 SO \u00b7 2.16 ERA","vaughhi01|1918":"NL \u00b7 22 W \u00b7 148 SO \u00b7 1.74 ERA","verlaju01|2011":"AL \u00b7 24 W \u00b7 250 SO \u00b7 2.40 ERA","wadderu01|1905":"AL \u00b7 27 W \u00b7 287 SO \u00b7 1.48 ERA","waltebu01|1939":"NL \u00b7 27 W \u00b7 137 SO (tied) \u00b7 2.29 ERA","willite01|1947":"AL \u00b7 .343 BA \u00b7 32 HR \u00b7 114 RBI","willite01|1942":"AL \u00b7 .356 BA \u00b7 36 HR \u00b7 137 RBI","yastrca01|1967":"AL \u00b7 .326 BA \u00b7 44 HR (tied) \u00b7 121 RBI","youngcy01|1901":"AL \u00b7 33 W \u00b7 158 SO \u00b7 1.62 ERA"}')
$labels213['TC']='Triple Crown'
$labels213['PTC']='Pitching Triple Crown'
$tiles215=@{ TC=12; PTC=13; BA=0; HR=14; SB=3; RBI=4; H=5; R=6; W=7; ERA=8; SO=9; SV=10; SHO=11 }
$images215=@{}
$letters215=@{}
$atlas215=[Drawing.Bitmap]::new((Join-Path $PSScriptRoot '../Data/Trophies.png'))
try {
    for ($j215=0;$j215 -lt 16;$j215++) {
        $x215=[int][Math]::Floor(($j215 % 4)*$atlas215.Width/4)
        $y215=[int][Math]::Floor([Math]::Floor($j215/4)*$atlas215.Height/4)
        $rect215=[Drawing.Rectangle]::new($x215,$y215,313,313)
        $images215[$j215]=$atlas215.Clone($rect215,$atlas215.PixelFormat)
    }
} finally { $atlas215.Dispose() }
foreach ($code215 in $tiles215.Keys) {
    $letters215[$code215]=$awardControls[$labels213[$code215]].Icon.Image
}


$summary.TextAlign = 'MiddleLeft'
$bio.AutoEllipsis = $true
$nav = [CardNavigation17]::new()
$nav.AutoSize = $true
$nav.AutoSizeMode = 'GrowAndShrink'
$nav.WrapContents = $true
$nav.Padding = [Windows.Forms.Padding]::new(10,8,10,8)
$nav.BackColor = [Drawing.Color]::FromArgb(233,240,241)
$nav.Dock = 'Top'
$nav.Height = $tableFont.Height + 22
$nav.Font = $uiFont
$scope = New-Object Windows.Forms.CheckBox
$scope.Dock = 'Left'
$scope.AutoSize = $true
$scope.Visible = $false
$scope.Checked = $true
$scope.Add_CheckedChanged({ Update-Card })
$nav.BackColor = $script:theme19.Canvas
$toolbar = New-Object Windows.Forms.TableLayoutPanel
$toolbar.Dock = 'Top'
$toolbar.AutoSize = $true
$toolbar.ColumnCount = 1
[void]$toolbar.ColumnStyles.Add([Windows.Forms.ColumnStyle]::new('Percent',100))
$toolbar.AutoSizeMode='GrowAndShrink'
$toolbar.Controls.Add($nav,0,0)
$scope.Font = $uiFont
$scope.Anchor = 'Right'
$scope.Margin = [Windows.Forms.Padding]::new(10,4,14,4)
$replay = New-Object Windows.Forms.CheckBox
$replay.Text = 'Show replay stats'
$replay.AutoSize = $true
$replay.Checked = $true
$replay.Visible = $false
$replay.Font = $uiFont
$replay.Anchor = 'Right'
$replay.Add_CheckedChanged({ Update-Card })
$showUniform=New-Object Windows.Forms.CheckBox
$showUniform.Text='Show uniform'
$showUniform.Font=$uiFont
$showUniform.AutoSize=$true
$showUniform.Anchor='Right'
$showUniform.Checked=$false
$showUniform.Add_CheckedChanged({
    $uniform.Visible=!$script:compactCard -and !$script:collapsed209 -and $showUniform.Checked -and ($null -ne $uniform.Image)
    Update-Card
})
$replayOnly=New-Object Windows.Forms.CheckBox
$replayOnly.Text='Replay only for current season'
$replayOnly.Checked=$false
$replayOnly.AutoSize=$true
$replayOnly.Visible=$false
$replayOnly.Font=$uiFont
$replayOnly.Anchor='Right'
$replayOnly.Add_CheckedChanged({ Update-Card })
$byTeam=New-Object Windows.Forms.CheckBox
$byTeam.Text='Career by team'
$byTeam.Font=$uiFont
$byTeam.AutoSize=$true
$byTeam.Visible=$false
$byTeam.Anchor='Right'
$byTeam.Add_CheckedChanged({ Update-Card })
$post=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/postseason.zip')
# Generated from paired teams by year and series, both disciplines.
$opponents212=$json.DeserializeObject('{"1884|WS|NY4":"PRO","1884|WS|PRO":"NY4","1885|WS|CHN":"SL4","1885|WS|SL4":"CHN","1886|WS|CHN":"SL4","1886|WS|SL4":"CHN","1887|WS|DTN":"SL4","1887|WS|SL4":"DTN","1888|WS|NY1":"SL4","1888|WS|SL4":"NY1","1889|WS|BR3":"NY1","1889|WS|NY1":"BR3","1890|WS|BRO":"LS2","1890|WS|LS2":"BRO","1892|CS|BSN":"CL4","1892|CS|CL4":"BSN","1903|WS|BOS":"PIT","1903|WS|PIT":"BOS","1905|WS|NY1":"PHA","1905|WS|PHA":"NY1","1906|WS|CHA":"CHN","1906|WS|CHN":"CHA","1907|WS|CHN":"DET","1907|WS|DET":"CHN","1908|WS|CHN":"DET","1908|WS|DET":"CHN","1909|WS|DET":"PIT","1909|WS|PIT":"DET","1910|WS|CHN":"PHA","1910|WS|PHA":"CHN","1911|WS|NY1":"PHA","1911|WS|PHA":"NY1","1912|WS|BOS":"NY1","1912|WS|NY1":"BOS","1913|WS|NY1":"PHA","1913|WS|PHA":"NY1","1914|WS|BSN":"PHA","1914|WS|PHA":"BSN","1915|WS|BOS":"PHI","1915|WS|PHI":"BOS","1916|WS|BOS":"BRO","1916|WS|BRO":"BOS","1917|WS|CHA":"NY1","1917|WS|NY1":"CHA","1918|WS|BOS":"CHN","1918|WS|CHN":"BOS","1919|WS|CHA":"CIN","1919|WS|CIN":"CHA","1920|WS|BRO":"CLE","1920|WS|CLE":"BRO","1921|WS|NY1":"NYA","1921|WS|NYA":"NY1","1922|WS|NY1":"NYA","1922|WS|NYA":"NY1","1923|WS|NY1":"NYA","1923|WS|NYA":"NY1","1924|NWS|HIL":"KCM","1924|NWS|KCM":"HIL","1924|WS|NY1":"WS1","1924|WS|WS1":"NY1","1925|NNC|KCM":"SLS","1925|NNC|SLS":"KCM","1925|NWS|HIL":"KCM","1925|NWS|KCM":"HIL","1925|WS|PIT":"WS1","1925|WS|WS1":"PIT","1926|NNC|CAG":"KCM","1926|NNC|KCM":"CAG","1926|NWS|ACB":"CAG","1926|NWS|CAG":"ACB","1926|WS|NYA":"SLN","1926|WS|SLN":"NYA","1927|NNC|BBB":"CAG","1927|NNC|CAG":"BBB","1927|NWS|ACB":"CAG","1927|NWS|CAG":"ACB","1927|WS|NYA":"PIT","1927|WS|PIT":"NYA","1928|NNC|CAG":"SLS","1928|NNC|SLS":"CAG","1928|WS|NYA":"SLN","1928|WS|SLN":"NYA","1929|WS|CHN":"PHA","1929|WS|PHA":"CHN","1930|NNC|DS":"SLS","1930|NNC|SLS":"DS","1930|WS|PHA":"SLN","1930|WS|SLN":"PHA","1931|WS|PHA":"SLN","1931|WS|SLN":"PHA","1932|NSC|CAG":"NEG","1932|NSC|NEG":"CAG","1932|WS|CHN":"NYA","1932|WS|NYA":"CHN","1933|WS|NY1":"WS1","1933|WS|WS1":"NY1","1934|NLC|CAG":"PS","1934|NLC|PS":"CAG","1934|WS|DET":"SLN","1934|WS|SLN":"DET","1935|NLC|NYC":"PC","1935|NLC|PC":"NYC","1935|WS|CHN":"DET","1935|WS|DET":"CHN","1936|WS|NY1":"NYA","1936|WS|NYA":"NY1","1937|ALC|CAG":"KCM","1937|ALC|KCM":"CAG","1937|WS|NY1":"NYA","1937|WS|NYA":"NY1","1938|WS|CHN":"NYA","1938|WS|NYA":"CHN","1939|ALC|KCM":"SL3","1939|ALC|SL3":"KCM","1939|NLC|BEG":"HG","1939|NLC|HG":"BEG","1939|NLP1|BEG":"NE","1939|NLP1|NE":"BEG","1939|NLP2|HG":"PS","1939|NLP2|PS":"HG","1939|WS|CIN":"NYA","1939|WS|NYA":"CIN","1940|WS|CIN":"DET","1940|WS|DET":"CIN","1941|NLC|HG":"NYC","1941|NLC|NYC":"HG","1941|WS|BRO":"NYA","1941|WS|NYA":"BRO","1942|NWS|HG":"KCM","1942|NWS|KCM":"HG","1942|WS|NYA":"SLN","1942|WS|SLN":"NYA","1943|ALC|BBB":"CAG","1943|ALC|CAG":"BBB","1943|NWS|BBB":"HG","1943|NWS|HG":"BBB","1943|WS|NYA":"SLN","1943|WS|SLN":"NYA","1944|NWS|BBB":"HG","1944|NWS|HG":"BBB","1944|WS|SLA":"SLN","1944|WS|SLN":"SLA","1945|NWS|CBE":"HG","1945|NWS|HG":"CBE","1945|WS|CHN":"DET","1945|WS|DET":"CHN","1946|NWS|KCM":"NE","1946|NWS|NE":"KCM","1946|WS|BOS":"SLN","1946|WS|SLN":"BOS","1947|NWS|CBE":"NYC","1947|NWS|NYC":"CBE","1947|WS|BRO":"NYA","1947|WS|NYA":"BRO","1948|ALC|BBB":"KCM","1948|ALC|KCM":"BBB","1948|NLC|BEG":"HG","1948|NLC|HG":"BEG","1948|NWS|BBB":"HG","1948|NWS|HG":"BBB","1948|WS|BSN":"CLE","1948|WS|CLE":"BSN","1949|WS|BRO":"NYA","1949|WS|NYA":"BRO","1950|WS|NYA":"PHI","1950|WS|PHI":"NYA","1951|WS|NY1":"NYA","1951|WS|NYA":"NY1","1952|WS|BRO":"NYA","1952|WS|NYA":"BRO","1953|WS|BRO":"NYA","1953|WS|NYA":"BRO","1954|WS|CLE":"NY1","1954|WS|NY1":"CLE","1955|WS|BRO":"NYA","1955|WS|NYA":"BRO","1956|WS|BRO":"NYA","1956|WS|NYA":"BRO","1957|WS|ML1":"NYA","1957|WS|NYA":"ML1","1958|WS|ML1":"NYA","1958|WS|NYA":"ML1","1959|WS|CHA":"LAN","1959|WS|LAN":"CHA","1960|WS|NYA":"PIT","1960|WS|PIT":"NYA","1961|WS|CIN":"NYA","1961|WS|NYA":"CIN","1962|WS|NYA":"SFN","1962|WS|SFN":"NYA","1963|WS|LAN":"NYA","1963|WS|NYA":"LAN","1964|WS|NYA":"SLN","1964|WS|SLN":"NYA","1965|WS|LAN":"MIN","1965|WS|MIN":"LAN","1966|WS|BAL":"LAN","1966|WS|LAN":"BAL","1967|WS|BOS":"SLN","1967|WS|SLN":"BOS","1968|WS|DET":"SLN","1968|WS|SLN":"DET","1969|ALCS|BAL":"MIN","1969|ALCS|MIN":"BAL","1969|NLCS|ATL":"NYN","1969|NLCS|NYN":"ATL","1969|WS|BAL":"NYN","1969|WS|NYN":"BAL","1970|ALCS|BAL":"MIN","1970|ALCS|MIN":"BAL","1970|NLCS|CIN":"PIT","1970|NLCS|PIT":"CIN","1970|WS|BAL":"CIN","1970|WS|CIN":"BAL","1971|ALCS|BAL":"OAK","1971|ALCS|OAK":"BAL","1971|NLCS|PIT":"SFN","1971|NLCS|SFN":"PIT","1971|WS|BAL":"PIT","1971|WS|PIT":"BAL","1972|ALCS|DET":"OAK","1972|ALCS|OAK":"DET","1972|NLCS|CIN":"PIT","1972|NLCS|PIT":"CIN","1972|WS|CIN":"OAK","1972|WS|OAK":"CIN","1973|ALCS|BAL":"OAK","1973|ALCS|OAK":"BAL","1973|NLCS|CIN":"NYN","1973|NLCS|NYN":"CIN","1973|WS|NYN":"OAK","1973|WS|OAK":"NYN","1974|ALCS|BAL":"OAK","1974|ALCS|OAK":"BAL","1974|NLCS|LAN":"PIT","1974|NLCS|PIT":"LAN","1974|WS|LAN":"OAK","1974|WS|OAK":"LAN","1975|ALCS|BOS":"OAK","1975|ALCS|OAK":"BOS","1975|NLCS|CIN":"PIT","1975|NLCS|PIT":"CIN","1975|WS|BOS":"CIN","1975|WS|CIN":"BOS","1976|ALCS|KCA":"NYA","1976|ALCS|NYA":"KCA","1976|NLCS|CIN":"PHI","1976|NLCS|PHI":"CIN","1976|WS|CIN":"NYA","1976|WS|NYA":"CIN","1977|ALCS|KCA":"NYA","1977|ALCS|NYA":"KCA","1977|NLCS|LAN":"PHI","1977|NLCS|PHI":"LAN","1977|WS|LAN":"NYA","1977|WS|NYA":"LAN","1978|ALCS|KCA":"NYA","1978|ALCS|NYA":"KCA","1978|NLCS|LAN":"PHI","1978|NLCS|PHI":"LAN","1978|WS|LAN":"NYA","1978|WS|NYA":"LAN","1979|ALCS|BAL":"CAL","1979|ALCS|CAL":"BAL","1979|NLCS|CIN":"PIT","1979|NLCS|PIT":"CIN","1979|WS|BAL":"PIT","1979|WS|PIT":"BAL","1980|ALCS|KCA":"NYA","1980|ALCS|NYA":"KCA","1980|NLCS|HOU":"PHI","1980|NLCS|PHI":"HOU","1980|WS|KCA":"PHI","1980|WS|PHI":"KCA","1981|AEDIV|ML4":"NYA","1981|AEDIV|NYA":"ML4","1981|ALCS|NYA":"OAK","1981|ALCS|OAK":"NYA","1981|AWDIV|KCA":"OAK","1981|AWDIV|OAK":"KCA","1981|NEDIV|MON":"PHI","1981|NEDIV|PHI":"MON","1981|NLCS|LAN":"MON","1981|NLCS|MON":"LAN","1981|NWDIV|HOU":"LAN","1981|NWDIV|LAN":"HOU","1981|WS|LAN":"NYA","1981|WS|NYA":"LAN","1982|ALCS|CAL":"ML4","1982|ALCS|ML4":"CAL","1982|NLCS|ATL":"SLN","1982|NLCS|SLN":"ATL","1982|WS|ML4":"SLN","1982|WS|SLN":"ML4","1983|ALCS|BAL":"CHA","1983|ALCS|CHA":"BAL","1983|NLCS|LAN":"PHI","1983|NLCS|PHI":"LAN","1983|WS|BAL":"PHI","1983|WS|PHI":"BAL","1984|ALCS|DET":"KCA","1984|ALCS|KCA":"DET","1984|NLCS|CHN":"SDN","1984|NLCS|SDN":"CHN","1984|WS|DET":"SDN","1984|WS|SDN":"DET","1985|ALCS|KCA":"TOR","1985|ALCS|TOR":"KCA","1985|NLCS|LAN":"SLN","1985|NLCS|SLN":"LAN","1985|WS|KCA":"SLN","1985|WS|SLN":"KCA","1986|ALCS|BOS":"CAL","1986|ALCS|CAL":"BOS","1986|NLCS|HOU":"NYN","1986|NLCS|NYN":"HOU","1986|WS|BOS":"NYN","1986|WS|NYN":"BOS","1987|ALCS|DET":"MIN","1987|ALCS|MIN":"DET","1987|NLCS|SFN":"SLN","1987|NLCS|SLN":"SFN","1987|WS|MIN":"SLN","1987|WS|SLN":"MIN","1988|ALCS|BOS":"OAK","1988|ALCS|OAK":"BOS","1988|NLCS|LAN":"NYN","1988|NLCS|NYN":"LAN","1988|WS|LAN":"OAK","1988|WS|OAK":"LAN","1989|ALCS|OAK":"TOR","1989|ALCS|TOR":"OAK","1989|NLCS|CHN":"SFN","1989|NLCS|SFN":"CHN","1989|WS|OAK":"SFN","1989|WS|SFN":"OAK","1990|ALCS|BOS":"OAK","1990|ALCS|OAK":"BOS","1990|NLCS|CIN":"PIT","1990|NLCS|PIT":"CIN","1990|WS|CIN":"OAK","1990|WS|OAK":"CIN","1991|ALCS|MIN":"TOR","1991|ALCS|TOR":"MIN","1991|NLCS|ATL":"PIT","1991|NLCS|PIT":"ATL","1991|WS|ATL":"MIN","1991|WS|MIN":"ATL","1992|ALCS|OAK":"TOR","1992|ALCS|TOR":"OAK","1992|NLCS|ATL":"PIT","1992|NLCS|PIT":"ATL","1992|WS|ATL":"TOR","1992|WS|TOR":"ATL","1993|ALCS|CHA":"TOR","1993|ALCS|TOR":"CHA","1993|NLCS|ATL":"PHI","1993|NLCS|PHI":"ATL","1993|WS|PHI":"TOR","1993|WS|TOR":"PHI","1995|ALCS|CLE":"SEA","1995|ALCS|SEA":"CLE","1995|ALDS1|BOS":"CLE","1995|ALDS1|CLE":"BOS","1995|ALDS2|NYA":"SEA","1995|ALDS2|SEA":"NYA","1995|NLCS|ATL":"CIN","1995|NLCS|CIN":"ATL","1995|NLDS1|ATL":"COL","1995|NLDS1|COL":"ATL","1995|NLDS2|CIN":"LAN","1995|NLDS2|LAN":"CIN","1995|WS|ATL":"CLE","1995|WS|CLE":"ATL","1996|ALCS|BAL":"NYA","1996|ALCS|NYA":"BAL","1996|ALDS1|BAL":"CLE","1996|ALDS1|CLE":"BAL","1996|ALDS2|NYA":"TEX","1996|ALDS2|TEX":"NYA","1996|NLCS|ATL":"SLN","1996|NLCS|SLN":"ATL","1996|NLDS1|ATL":"LAN","1996|NLDS1|LAN":"ATL","1996|NLDS2|SDN":"SLN","1996|NLDS2|SLN":"SDN","1996|WS|ATL":"NYA","1996|WS|NYA":"ATL","1997|ALCS|BAL":"CLE","1997|ALCS|CLE":"BAL","1997|ALDS1|CLE":"NYA","1997|ALDS1|NYA":"CLE","1997|ALDS2|BAL":"SEA","1997|ALDS2|SEA":"BAL","1997|NLCS|ATL":"FLO","1997|NLCS|FLO":"ATL","1997|NLDS1|FLO":"SFN","1997|NLDS1|SFN":"FLO","1997|NLDS2|ATL":"HOU","1997|NLDS2|HOU":"ATL","1997|WS|CLE":"FLO","1997|WS|FLO":"CLE","1998|ALCS|CLE":"NYA","1998|ALCS|NYA":"CLE","1998|ALDS1|BOS":"CLE","1998|ALDS1|CLE":"BOS","1998|ALDS2|NYA":"TEX","1998|ALDS2|TEX":"NYA","1998|NLCS|ATL":"SDN","1998|NLCS|SDN":"ATL","1998|NLDS1|ATL":"CHN","1998|NLDS1|CHN":"ATL","1998|NLDS2|HOU":"SDN","1998|NLDS2|SDN":"HOU","1998|WS|NYA":"SDN","1998|WS|SDN":"NYA","1999|ALCS|BOS":"NYA","1999|ALCS|NYA":"BOS","1999|ALDS1|BOS":"CLE","1999|ALDS1|CLE":"BOS","1999|ALDS2|NYA":"TEX","1999|ALDS2|TEX":"NYA","1999|NLCS|ATL":"NYN","1999|NLCS|NYN":"ATL","1999|NLDS1|ATL":"HOU","1999|NLDS1|HOU":"ATL","1999|NLDS2|ARI":"NYN","1999|NLDS2|NYN":"ARI","1999|WS|ATL":"NYA","1999|WS|NYA":"ATL","2000|ALCS|NYA":"SEA","2000|ALCS|SEA":"NYA","2000|ALDS1|NYA":"OAK","2000|ALDS1|OAK":"NYA","2000|ALDS2|CHA":"SEA","2000|ALDS2|SEA":"CHA","2000|NLCS|NYN":"SLN","2000|NLCS|SLN":"NYN","2000|NLDS1|ATL":"SLN","2000|NLDS1|SLN":"ATL","2000|NLDS2|NYN":"SFN","2000|NLDS2|SFN":"NYN","2000|WS|NYA":"NYN","2000|WS|NYN":"NYA","2001|ALCS|NYA":"SEA","2001|ALCS|SEA":"NYA","2001|ALDS1|CLE":"SEA","2001|ALDS1|SEA":"CLE","2001|ALDS2|NYA":"OAK","2001|ALDS2|OAK":"NYA","2001|NLCS|ARI":"ATL","2001|NLCS|ATL":"ARI","2001|NLDS1|ATL":"HOU","2001|NLDS1|HOU":"ATL","2001|NLDS2|ARI":"SLN","2001|NLDS2|SLN":"ARI","2001|WS|ARI":"NYA","2001|WS|NYA":"ARI","2002|ALCS|ANA":"MIN","2002|ALCS|MIN":"ANA","2002|ALDS1|ANA":"NYA","2002|ALDS1|NYA":"ANA","2002|ALDS2|MIN":"OAK","2002|ALDS2|OAK":"MIN","2002|NLCS|SFN":"SLN","2002|NLCS|SLN":"SFN","2002|NLDS1|ATL":"SFN","2002|NLDS1|SFN":"ATL","2002|NLDS2|ARI":"SLN","2002|NLDS2|SLN":"ARI","2002|WS|ANA":"SFN","2002|WS|SFN":"ANA","2003|ALCS|BOS":"NYA","2003|ALCS|NYA":"BOS","2003|ALDS1|MIN":"NYA","2003|ALDS1|NYA":"MIN","2003|ALDS2|BOS":"OAK","2003|ALDS2|OAK":"BOS","2003|NLCS|CHN":"FLO","2003|NLCS|FLO":"CHN","2003|NLDS1|FLO":"SFN","2003|NLDS1|SFN":"FLO","2003|NLDS2|ATL":"CHN","2003|NLDS2|CHN":"ATL","2003|WS|FLO":"NYA","2003|WS|NYA":"FLO","2004|ALCS|BOS":"NYA","2004|ALCS|NYA":"BOS","2004|ALDS1|ANA":"BOS","2004|ALDS1|BOS":"ANA","2004|ALDS2|MIN":"NYA","2004|ALDS2|NYA":"MIN","2004|NLCS|HOU":"SLN","2004|NLCS|SLN":"HOU","2004|NLDS1|LAN":"SLN","2004|NLDS1|SLN":"LAN","2004|NLDS2|ATL":"HOU","2004|NLDS2|HOU":"ATL","2004|WS|BOS":"SLN","2004|WS|SLN":"BOS","2005|ALCS|CHA":"LAA","2005|ALCS|LAA":"CHA","2005|ALDS1|BOS":"CHA","2005|ALDS1|CHA":"BOS","2005|ALDS2|LAA":"NYA","2005|ALDS2|NYA":"LAA","2005|NLCS|HOU":"SLN","2005|NLCS|SLN":"HOU","2005|NLDS1|SDN":"SLN","2005|NLDS1|SLN":"SDN","2005|NLDS2|ATL":"HOU","2005|NLDS2|HOU":"ATL","2005|WS|CHA":"HOU","2005|WS|HOU":"CHA","2006|ALCS|DET":"OAK","2006|ALCS|OAK":"DET","2006|ALDS1|DET":"NYA","2006|ALDS1|NYA":"DET","2006|ALDS2|MIN":"OAK","2006|ALDS2|OAK":"MIN","2006|NLCS|NYN":"SLN","2006|NLCS|SLN":"NYN","2006|NLDS1|LAN":"NYN","2006|NLDS1|NYN":"LAN","2006|NLDS2|SDN":"SLN","2006|NLDS2|SLN":"SDN","2006|WS|DET":"SLN","2006|WS|SLN":"DET","2007|ALCS|BOS":"CLE","2007|ALCS|CLE":"BOS","2007|ALDS1|BOS":"LAA","2007|ALDS1|LAA":"BOS","2007|ALDS2|CLE":"NYA","2007|ALDS2|NYA":"CLE","2007|NLCS|ARI":"COL","2007|NLCS|COL":"ARI","2007|NLDS1|ARI":"CHN","2007|NLDS1|CHN":"ARI","2007|NLDS2|COL":"PHI","2007|NLDS2|PHI":"COL","2007|WS|BOS":"COL","2007|WS|COL":"BOS","2008|ALCS|BOS":"TBA","2008|ALCS|TBA":"BOS","2008|ALDS1|BOS":"LAA","2008|ALDS1|LAA":"BOS","2008|ALDS2|CHA":"TBA","2008|ALDS2|TBA":"CHA","2008|NLCS|LAN":"PHI","2008|NLCS|PHI":"LAN","2008|NLDS1|CHN":"LAN","2008|NLDS1|LAN":"CHN","2008|NLDS2|MIL":"PHI","2008|NLDS2|PHI":"MIL","2008|WS|PHI":"TBA","2008|WS|TBA":"PHI","2009|ALCS|LAA":"NYA","2009|ALCS|NYA":"LAA","2009|ALDS1|MIN":"NYA","2009|ALDS1|NYA":"MIN","2009|ALDS2|BOS":"LAA","2009|ALDS2|LAA":"BOS","2009|NLCS|LAN":"PHI","2009|NLCS|PHI":"LAN","2009|NLDS1|LAN":"SLN","2009|NLDS1|SLN":"LAN","2009|NLDS2|COL":"PHI","2009|NLDS2|PHI":"COL","2009|WS|NYA":"PHI","2009|WS|PHI":"NYA","2010|ALCS|NYA":"TEX","2010|ALCS|TEX":"NYA","2010|ALDS1|TBA":"TEX","2010|ALDS1|TEX":"TBA","2010|ALDS2|MIN":"NYA","2010|ALDS2|NYA":"MIN","2010|NLCS|PHI":"SFN","2010|NLCS|SFN":"PHI","2010|NLDS1|CIN":"PHI","2010|NLDS1|PHI":"CIN","2010|NLDS2|ATL":"SFN","2010|NLDS2|SFN":"ATL","2010|WS|SFN":"TEX","2010|WS|TEX":"SFN","2011|ALCS|DET":"TEX","2011|ALCS|TEX":"DET","2011|ALDS1|DET":"NYA","2011|ALDS1|NYA":"DET","2011|ALDS2|TBA":"TEX","2011|ALDS2|TEX":"TBA","2011|NLCS|MIL":"SLN","2011|NLCS|SLN":"MIL","2011|NLDS1|PHI":"SLN","2011|NLDS1|SLN":"PHI","2011|NLDS2|ARI":"MIL","2011|NLDS2|MIL":"ARI","2011|WS|SLN":"TEX","2011|WS|TEX":"SLN","2012|ALCS|DET":"NYA","2012|ALCS|NYA":"DET","2012|ALDS1|BAL":"NYA","2012|ALDS1|NYA":"BAL","2012|ALDS2|DET":"OAK","2012|ALDS2|OAK":"DET","2012|ALWC|BAL":"TEX","2012|ALWC|TEX":"BAL","2012|NLCS|SFN":"SLN","2012|NLCS|SLN":"SFN","2012|NLDS1|SLN":"WAS","2012|NLDS1|WAS":"SLN","2012|NLDS2|CIN":"SFN","2012|NLDS2|SFN":"CIN","2012|NLWC|ATL":"SLN","2012|NLWC|SLN":"ATL","2012|WS|DET":"SFN","2012|WS|SFN":"DET","2013|ALCS|BOS":"DET","2013|ALCS|DET":"BOS","2013|ALDS1|BOS":"TBA","2013|ALDS1|TBA":"BOS","2013|ALDS2|DET":"OAK","2013|ALDS2|OAK":"DET","2013|ALWC|CLE":"TBA","2013|ALWC|TBA":"CLE","2013|NLCS|LAN":"SLN","2013|NLCS|SLN":"LAN","2013|NLDS1|PIT":"SLN","2013|NLDS1|SLN":"PIT","2013|NLDS2|ATL":"LAN","2013|NLDS2|LAN":"ATL","2013|NLWC|CIN":"PIT","2013|NLWC|PIT":"CIN","2013|WS|BOS":"SLN","2013|WS|SLN":"BOS","2014|ALCS|BAL":"KCA","2014|ALCS|KCA":"BAL","2014|ALDS1|KCA":"LAA","2014|ALDS1|LAA":"KCA","2014|ALDS2|BAL":"DET","2014|ALDS2|DET":"BAL","2014|ALWC|KCA":"OAK","2014|ALWC|OAK":"KCA","2014|NLCS|SFN":"SLN","2014|NLCS|SLN":"SFN","2014|NLDS1|SFN":"WAS","2014|NLDS1|WAS":"SFN","2014|NLDS2|LAN":"SLN","2014|NLDS2|SLN":"LAN","2014|NLWC|PIT":"SFN","2014|NLWC|SFN":"PIT","2014|WS|KCA":"SFN","2014|WS|SFN":"KCA","2015|ALCS|KCA":"TOR","2015|ALCS|TOR":"KCA","2015|ALDS1|HOU":"KCA","2015|ALDS1|KCA":"HOU","2015|ALDS2|TEX":"TOR","2015|ALDS2|TOR":"TEX","2015|ALWC|HOU":"NYA","2015|ALWC|NYA":"HOU","2015|NLCS|CHN":"NYN","2015|NLCS|NYN":"CHN","2015|NLDS1|CHN":"SLN","2015|NLDS1|SLN":"CHN","2015|NLDS2|LAN":"NYN","2015|NLDS2|NYN":"LAN","2015|NLWC|CHN":"PIT","2015|NLWC|PIT":"CHN","2015|WS|KCA":"NYN","2015|WS|NYN":"KCA","2016|ALCS|CLE":"TOR","2016|ALCS|TOR":"CLE","2016|ALDS1|TEX":"TOR","2016|ALDS1|TOR":"TEX","2016|ALDS2|BOS":"CLE","2016|ALDS2|CLE":"BOS","2016|ALWC|BAL":"TOR","2016|ALWC|TOR":"BAL","2016|NLCS|CHN":"LAN","2016|NLCS|LAN":"CHN","2016|NLDS1|CHN":"SFN","2016|NLDS1|SFN":"CHN","2016|NLDS2|LAN":"WAS","2016|NLDS2|WAS":"LAN","2016|NLWC|NYN":"SFN","2016|NLWC|SFN":"NYN","2016|WS|CHN":"CLE","2016|WS|CLE":"CHN","2017|ALCS|HOU":"NYA","2017|ALCS|NYA":"HOU","2017|ALDS1|CLE":"NYA","2017|ALDS1|NYA":"CLE","2017|ALDS2|BOS":"HOU","2017|ALDS2|HOU":"BOS","2017|ALWC|MIN":"NYA","2017|ALWC|NYA":"MIN","2017|NLCS|CHN":"LAN","2017|NLCS|LAN":"CHN","2017|NLDS1|ARI":"LAN","2017|NLDS1|LAN":"ARI","2017|NLDS2|CHN":"WAS","2017|NLDS2|WAS":"CHN","2017|NLWC|ARI":"COL","2017|NLWC|COL":"ARI","2017|WS|HOU":"LAN","2017|WS|LAN":"HOU","2018|ALCS|BOS":"HOU","2018|ALCS|HOU":"BOS","2018|ALDS1|BOS":"NYA","2018|ALDS1|NYA":"BOS","2018|ALDS2|CLE":"HOU","2018|ALDS2|HOU":"CLE","2018|ALWC|NYA":"OAK","2018|ALWC|OAK":"NYA","2018|NLCS|LAN":"MIL","2018|NLCS|MIL":"LAN","2018|NLDS1|COL":"MIL","2018|NLDS1|MIL":"COL","2018|NLDS2|ATL":"LAN","2018|NLDS2|LAN":"ATL","2018|NLWC|CHN":"COL","2018|NLWC|COL":"CHN","2018|WS|BOS":"LAN","2018|WS|LAN":"BOS","2019|ALCS|HOU":"NYA","2019|ALCS|NYA":"HOU","2019|ALDS1|HOU":"TBA","2019|ALDS1|TBA":"HOU","2019|ALDS2|MIN":"NYA","2019|ALDS2|NYA":"MIN","2019|ALWC|OAK":"TBA","2019|ALWC|TBA":"OAK","2019|NLCS|SLN":"WAS","2019|NLCS|WAS":"SLN","2019|NLDS1|LAN":"WAS","2019|NLDS1|WAS":"LAN","2019|NLDS2|ATL":"SLN","2019|NLDS2|SLN":"ATL","2019|NLWC|MIL":"WAS","2019|NLWC|WAS":"MIL","2019|WS|HOU":"WAS","2019|WS|WAS":"HOU","2020|ALCS|HOU":"TBA","2020|ALCS|TBA":"HOU","2020|ALDS1|NYA":"TBA","2020|ALDS1|TBA":"NYA","2020|ALDS2|HOU":"OAK","2020|ALDS2|OAK":"HOU","2020|ALWC1|TBA":"TOR","2020|ALWC1|TOR":"TBA","2020|ALWC2|CLE":"NYA","2020|ALWC2|NYA":"CLE","2020|ALWC3|HOU":"MIN","2020|ALWC3|MIN":"HOU","2020|ALWC4|CHA":"OAK","2020|ALWC4|OAK":"CHA","2020|NLCS|ATL":"LAN","2020|NLCS|LAN":"ATL","2020|NLDS1|LAN":"SDN","2020|NLDS1|SDN":"LAN","2020|NLDS2|ATL":"MIA","2020|NLDS2|MIA":"ATL","2020|NLWC1|LAN":"MIL","2020|NLWC1|MIL":"LAN","2020|NLWC2|SDN":"SLN","2020|NLWC2|SLN":"SDN","2020|NLWC3|CHN":"MIA","2020|NLWC3|MIA":"CHN","2020|NLWC4|ATL":"CIN","2020|NLWC4|CIN":"ATL","2020|WS|LAN":"TBA","2020|WS|TBA":"LAN","2021|ALCS|BOS":"HOU","2021|ALCS|HOU":"BOS","2021|ALDS1|CHA":"HOU","2021|ALDS1|HOU":"CHA","2021|ALDS2|BOS":"TBA","2021|ALDS2|TBA":"BOS","2021|ALWC|BOS":"NYA","2021|ALWC|NYA":"BOS","2021|NLCS|ATL":"LAN","2021|NLCS|LAN":"ATL","2021|NLDS1|ATL":"MIL","2021|NLDS1|MIL":"ATL","2021|NLDS2|LAN":"SFN","2021|NLDS2|SFN":"LAN","2021|NLWC|LAN":"SLN","2021|NLWC|SLN":"LAN","2021|WS|ATL":"HOU","2021|WS|HOU":"ATL","2022|ALCS|HOU":"NYA","2022|ALCS|NYA":"HOU","2022|ALDS1|CLE":"NYA","2022|ALDS1|NYA":"CLE","2022|ALDS2|HOU":"SEA","2022|ALDS2|SEA":"HOU","2022|ALWC1|CLE":"TBA","2022|ALWC1|TBA":"CLE","2022|ALWC2|SEA":"TOR","2022|ALWC2|TOR":"SEA","2022|NLCS|PHI":"SDN","2022|NLCS|SDN":"PHI","2022|NLDS1|ATL":"PHI","2022|NLDS1|PHI":"ATL","2022|NLDS2|LAN":"SDN","2022|NLDS2|SDN":"LAN","2022|NLWC1|NYN":"SDN","2022|NLWC1|SDN":"NYN","2022|NLWC2|PHI":"SLN","2022|NLWC2|SLN":"PHI","2022|WS|HOU":"PHI","2022|WS|PHI":"HOU","2023|ALCS|HOU":"TEX","2023|ALCS|TEX":"HOU","2023|ALDS1|BAL":"TEX","2023|ALDS1|TEX":"BAL","2023|ALDS2|HOU":"MIN","2023|ALDS2|MIN":"HOU","2023|ALWC1|TBA":"TEX","2023|ALWC1|TEX":"TBA","2023|ALWC2|MIN":"TOR","2023|ALWC2|TOR":"MIN","2023|NLCS|ARI":"PHI","2023|NLCS|PHI":"ARI","2023|NLDS1|ATL":"PHI","2023|NLDS1|PHI":"ATL","2023|NLDS2|ARI":"LAN","2023|NLDS2|LAN":"ARI","2023|NLWC1|ARI":"MIL","2023|NLWC1|MIL":"ARI","2023|NLWC2|MIA":"PHI","2023|NLWC2|PHI":"MIA","2023|WS|ARI":"TEX","2023|WS|TEX":"ARI","2024|ALCS|CLE":"NYA","2024|ALCS|NYA":"CLE","2024|ALDS1|CLE":"DET","2024|ALDS1|DET":"CLE","2024|ALDS2|KCA":"NYA","2024|ALDS2|NYA":"KCA","2024|ALWC1|DET":"HOU","2024|ALWC1|HOU":"DET","2024|ALWC2|BAL":"KCA","2024|ALWC2|KCA":"BAL","2024|NLCS|LAN":"NYN","2024|NLCS|NYN":"LAN","2024|NLDS1|NYN":"PHI","2024|NLDS1|PHI":"NYN","2024|NLDS2|LAN":"SDN","2024|NLDS2|SDN":"LAN","2024|NLWC1|MIL":"NYN","2024|NLWC1|NYN":"MIL","2024|NLWC2|ATL":"SDN","2024|NLWC2|SDN":"ATL","2024|WS|LAN":"NYA","2024|WS|NYA":"LAN","2025|ALCS|SEA":"TOR","2025|ALCS|TOR":"SEA","2025|ALDS1|NYA":"TOR","2025|ALDS1|TOR":"NYA","2025|ALDS2|DET":"SEA","2025|ALDS2|SEA":"DET","2025|ALWC1|CLE":"DET","2025|ALWC1|DET":"CLE","2025|ALWC2|BOS":"NYA","2025|ALWC2|NYA":"BOS","2025|NLCS|LAN":"MIL","2025|NLCS|MIL":"LAN","2025|NLDS1|CHN":"MIL","2025|NLDS1|MIL":"CHN","2025|NLDS2|LAN":"PHI","2025|NLDS2|PHI":"LAN","2025|NLWC1|CIN":"LAN","2025|NLWC1|LAN":"CIN","2025|NLWC2|CHN":"SDN","2025|NLWC2|SDN":"CHN","2025|WS|LAN":"TOR","2025|WS|TOR":"LAN"}')
$voteArchive=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/award-voting.zip')
$teamCareerArchive=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/career-teams.zip')
$options=New-Object Windows.Forms.TableLayoutPanel
$options.AutoSize=$true
$options.AutoSizeMode='GrowAndShrink'
$options.Anchor='Right'
$options.Padding=[Windows.Forms.Padding]::new(6,2,6,2)
$options.BackColor=$script:theme19.Tools
$options.ColumnCount=4
$options.RowCount=2
$options.Controls.Add($replay,0,0)
$options.Controls.Add($replayOnly,1,0)
$options.Controls.Add($byTeam,0,1)
$options.Controls.Add($scope,1,1)
$options.Controls.Add($showUniform,2,1)
$showStory=New-Object Windows.Forms.CheckBox
$showStory.Text='Replay insight'
$showStory.AutoSize=$true
$showStory.Font=$uiFont
$showStory.Checked=$true
$showStory.Visible=$false
$showStory.Add_CheckedChanged({ Update-Card })
$options.Controls.Add($showStory,2,0)
$showNick=New-Object Windows.Forms.CheckBox
$showNick.Text='Nicknames'
$showNick.AutoSize=$true
$showNick.Font=$uiFont
$showNick.Checked=$true
$showNick.Add_CheckedChanged({ Update-Card })
$options.Controls.Add($showNick,3,0)
foreach ($option in $options.Controls) {
    $option.Dock='None'
    $option.Anchor='Left'
    $option.Margin=[Windows.Forms.Padding]::new(5,2,5,2)
}
# Keep the checkbox state and change handlers on a detached panel. Hiding its parent would mask per-tab visibility.
$toolbar.BackColor = $script:theme19.Canvas
$status.BackColor = [Drawing.Color]::FromArgb(14,42,77)
$status.ForeColor = [Drawing.Color]::White
$details = New-Object Windows.Forms.Button
$details.Text = 'Player bio & honors'
$details.UseMnemonic = $false
$details.AutoSize = $true
$details.Dock = 'Left'
$bioExtras = $json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/bio-extras.json')))
$familyCredit = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Retrosheet-credit.txt') -TotalCount 1)
function Get-BaseballFamily($id,$limit) {
    foreach ($link in $bioExtras.family[$id]) {
        $person = $bioExtras.persons[$link[0]]
        $known = @($person[2] | Where-Object { [int]$_[0] -le $limit })
        if ($limit -lt 9999 -and !$known.Count) { continue }
        $debut = if ($known.Count) { " · $($known[0][0]) debut" }
        [pscustomobject]@{ Label="$($link[1]) · $($person[0])$debut"; Person=$person }
    }
}
function Get-FamilyProfile($member,$limit) {
    $p = $member.Person
    $lines = @($member.Label,'')
    foreach ($role in $p[2]) {
        if ([int]$role[0] -le $limit) { $lines += "$($role[1]) debut · $($role[0])" }
    }
    if ($p[1]) {
        foreach ($section in 'Batting','Pitching') {
            $key = if ($section -eq 'Batting') { $p[1] } else { "pitch/$($p[1])" }
            if (!$history.GetEntry($key)) { continue }
            $shown = @(foreach ($row in $json.DeserializeObject((Read-Entry $key))) {
                if ($row[0] -eq 'Career' -or [int]$row[0] -gt $limit -or $row[2] -eq 'Total') { continue }
                if ($section -eq 'Batting') { "$($row[0])  $($row[2])  ·  $($row[4]) G  ·  $($row[7]) H  ·  $($row[10]) HR" }
                else { "$($row[0])  $($row[2])  ·  $($row[4])–$($row[5])  ·  $($row[7]) ERA  ·  $($row[14]) IP" }
            })
            if ($shown.Count) { $lines += @('',$section) + $shown }
        }
    }
    ($lines + @('',$familyCredit)) -join [Environment]::NewLine
}
function Edit-PlayerNames15([string]$who15,[string]$label15) {
    $path15=Join-Path $PSScriptRoot 'nickname-overrides.csv'
    $win15=New-Object Windows.Forms.Form
    try {
        $win15.Text="Nicknames · $label15 ($who15)"
        $win15.AutoScaleMode='None'
        $win15.Font=Get-DialogFont271 Names
        $space15=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $unit15=$win15.Font.Height
        $win15.StartPosition='CenterParent'
        $win15.ClientSize=[Drawing.Size]::new([int][Math]::Min(30.0*$unit15,0.9*$space15.Width),[int][Math]::Min(17.0*$unit15,0.82*$space15.Height))
        $win15.MinimumSize=$win15.Size
        $win15.Padding=[Windows.Forms.Padding]::new(14)
        $hint15=New-Object Windows.Forms.Label
        $hint15.Text='One nickname per line. The first appears in the header. Move lines to reorder. Use Restore defaults to preview the packaged list.'
        $hint15.Dock='Top'
        $hint15.Height=4*$unit15+8
        $box15=New-Object Windows.Forms.TextBox
        $box15.Multiline=$true
        $box15.WordWrap=$false
        $box15.ScrollBars='Both'
        $box15.Dock='Fill'
        $box15.AcceptsReturn=$true
        $hide15=New-Object Windows.Forms.CheckBox
        $hide15.Dock='Bottom'
        $hide15.Height=2*$win15.Font.Height
        $hide15.Text='Hide nicknames for this player'
        $hide15.Add_CheckedChanged({ $box15.Enabled=!$hide15.Checked })
        $defaults15=@($script:nickDb[$who15] | Where-Object { $_ })
        $box15.Lines=[string[]]$defaults15
        if ($script:nickOverrides.ContainsKey($who15)) {
            $saved15=@($script:nickOverrides[$who15])
            if ($saved15.Count) { $box15.Lines=[string[]]$saved15 }
            else { $hide15.Checked=$true }
        }
        $bar15=New-Object Windows.Forms.FlowLayoutPanel
        $bar15.Dock='Bottom'
        $bar15.AutoSize=$true
        foreach ($caption15 in 'Save','Cancel','Restore defaults') {
            $btn15=New-Object Windows.Forms.Button
            $btn15.Text=$caption15
            $btn15.AutoSize=$true
            $btn15.Padding=[Windows.Forms.Padding]::new(8,2,8,2)
            if ($caption15 -eq 'Save') { $btn15.DialogResult='OK' }
            elseif ($caption15 -eq 'Cancel') { $btn15.DialogResult='Cancel'; $win15.CancelButton=$btn15 }
            else { $btn15.Add_Click({ $hide15.Checked=$false; $box15.Lines=[string[]]$defaults15 }) }
            $bar15.Controls.Add($btn15)
        }
        foreach ($ctl15 in $box15,$hint15,$hide15,$bar15) { $win15.Controls.Add($ctl15) }
        Set-Dialog19 $win15
    while ($win15.ShowDialog($form) -eq 'OK') {
            $temp15=$null
            try {
                $names15=@($box15.Lines | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                $value15=$names15 -join '|'
                if ($hide15.Checked) { $value15='-' }
                elseif ($value15 -ceq ($defaults15 -join '|')) { $value15='' }
                else {
                    if (!$value15) { throw 'Choose Hide or Restore defaults to clear the list.' }
                    $used15=@(Convert-NameKey $label15)
                    foreach ($token15 in ($label15 -split '\s+')) { $used15+=(Convert-NameKey $token15) }
                    foreach ($item15 in $names15) {
                        $key15=Convert-NameKey $item15
                        if (!$key15 -or $item15.Length -gt 60 -or $item15 -match '[|\x00-\x1f]|^[=+@-]' -or $used15 -contains $key15) { throw "Check '$item15'. Use unique nicknames up to 60 characters, without pipes, formula prefixes or repeats of the player name." }
                        $used15+=$key15
                    }
                }
                $exists15=[IO.File]::Exists($path15)
                $rows15=@()
                if ($exists15) {
                    $original15=[IO.File]::ReadAllText($path15)
                    if ($original15 -notmatch '^"?PlayerID"?,"?Nicknames"?(\r?\n|$)') { throw 'Unexpected CSV header. Check nickname-overrides.csv.' }
                    $rows15=@(Import-Csv -LiteralPath $path15 -Encoding UTF8 -ErrorAction Stop | Where-Object { ([string]$_.PlayerID).Trim() -ne $who15 })
                }
                if ($value15) { $rows15+=[pscustomobject]@{PlayerID=$who15;Nicknames=$value15} }
                $temp15=Join-Path $PSScriptRoot ([IO.Path]::GetRandomFileName())
                if ($rows15.Count) { $rows15 | Export-Csv -LiteralPath $temp15 -NoTypeInformation -Encoding UTF8 -ErrorAction Stop }
                else { [IO.File]::WriteAllText($temp15,'PlayerID,Nicknames'+[Environment]::NewLine) }
                if ($exists15) {
                    if ([IO.File]::ReadAllText($path15) -cne $original15) { throw 'Overrides changed during save. Please retry.' }
                    [IO.File]::Replace($temp15,$path15,($path15+'.bak'))
                } else { [IO.File]::Move($temp15,$path15) }
                if (!$value15) { $script:nickOverrides.Remove($who15) }
                elseif ($value15 -eq '-') { $script:nickOverrides[$who15]=@() }
                else { $script:nickOverrides[$who15]=$names15 }
                $script:lastKey=''
                break
            } catch { [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Nicknames could not be saved') }
            finally { if ($temp15 -and [IO.File]::Exists($temp15)) { Remove-Item -LiteralPath $temp15 -ErrorAction SilentlyContinue } }
        }
    } finally { $win15.Dispose() }
}
$details.Add_Click({
    $dialog = New-Object Windows.Forms.Form
    $dialog.Text = $status.Text.Trim()
    $dialog.StartPosition = 'CenterParent'
    $dialog.AutoScaleMode='None'
    $dialog.Font=Get-DialogFont271 Bio
    $space271=[Windows.Forms.Screen]::FromControl($form).WorkingArea
    $width271=[Math]::Min(0.9*$space271.Width,[Math]::Max(0.85*$form.Width,28.0*$dialog.Font.Height))
    $dialog.Size=[Drawing.Size]::new([int]$width271,[int]($space271.Height*0.64))
    $text = New-Object Windows.Forms.TextBox
    $text.Multiline = $true
    $text.ReadOnly = $true
    $text.Font = $dialog.Font
    $text.ScrollBars = 'Vertical'
    $text.Dock = 'Fill'
    $text.Text = $script:profileText
    $text.Select(0,0)
    $dialog.Controls.Add($text)
    $edit15=New-Object Windows.Forms.Button
    $edit15.Text='Edit nicknames...'
    $edit15.Dock='Bottom'
    $edit15.Font=$dialog.Font
    $edit15.Height=2*$dialog.Font.Height+8
    $edit15.DialogResult='Retry'
    $edit15.Enabled=[bool]$script:nickPlayerId
    $dialog.Controls.Add($edit15)
    $members = @($script:visibleFamily)
    if ($members.Count) {
        $picker = New-Object Windows.Forms.ComboBox
        $picker.DropDownStyle = 'DropDownList'
        $picker.Dock = 'Top'
        $picker.Font = $dialog.Font
        [void]$picker.Items.Add($dialog.Text + ' · Bio & honors')
        foreach ($m in $members) { [void]$picker.Items.Add($m.Label) }
        $picker.SelectedIndex = 0
        $picker.Add_SelectedIndexChanged({
            $edit15.Enabled=($picker.SelectedIndex -eq 0 -and [bool]$script:nickPlayerId)
            if ($picker.SelectedIndex -eq 0) { $text.Text=$script:profileText }
            else { $text.Text=Get-FamilyProfile $members[($picker.SelectedIndex-1)] $script:bioLimit }
            $text.Select(0,0)
        })
        $dialog.Controls.Add($picker)
    }
    Set-Dialog19 $dialog
    $timer.Stop()
    try {
        if ($dialog.ShowDialog($form) -eq 'Retry') { Edit-PlayerNames15 $script:nickPlayerId $dialog.Text }
    } finally { $dialog.Dispose(); $timer.Start() }
    if (!$script:lastKey) { Update-Card }
})
$web = New-Object Windows.Forms.Button
$web.Text = 'Baseball-Reference'
$web.AutoSize = $true
$web.Dock = 'Left'
$web.Add_Click({ if ($script:reference -match '^[a-z0-9]+$') { Start-Process ("https://www.baseball-reference.com/players/{0}/{1}.shtml" -f $script:reference[0],$script:reference) } })
$actions = New-Object Windows.Forms.FlowLayoutPanel
$actions.Dock = 'Right'
$actions.AutoSize = $true
$actions.WrapContents = $false
$actions.Controls.Add($details)
$actions.Controls.Add($web)
$identityBar = New-Object Windows.Forms.Panel
$identityBar.Dock = 'Top'
$identityBar.BackColor = $script:theme19.Canvas
$identityBar.Controls.Add($bio)
$bio.Dock = 'Fill'
$bio.Font = [Drawing.Font]::new('Segoe UI',[single]($fontPixels * 1.25),'Bold','Pixel')
$identityBar.Controls.Add($actions)
$identityBar.Height = [Math]::Max($bio.Font.Height + 14,$uiFont.Height + 26)
$summary.BackColor = $script:theme19.Canvas
foreach ($label in @($bio,$summary,$status)) { $label.Padding = [Windows.Forms.Padding]::new(12,0,6,0) }
$web.Visible = $false
$details.Visible = $false
$buttons = @{}
foreach ($view in 'batting','pitching','fielding','game logs','postseason','transactions','honors','award voting','milestones') {
    $button = New-Object Windows.Forms.Button
    $button.Text = (Get-Culture).TextInfo.ToTitleCase($view)
    $button.Tag = $view
    $button.Dock = 'None'
    $button.AutoSize = $true
    $button.Visible = $false
    $button.Add_Click({ param($sender,$eventArgs) $script:mode = $sender.Tag; Update-Card })
    $nav.Controls.Add($button)
    $buttons[$view] = $button
}
$switchPost=New-Object Windows.Forms.Button
$switchPost.AutoSize=$true
$switchPost.Dock='Right'
$switchPost.Visible=$false
$switchPost.Add_Click({
    if ($script:mode -eq 'game logs') {
        $script:logPitch283=!$script:logPitch283
        Update-Card
        return
    }
    $script:discipline=if ($script:discipline -eq 'Pitching') { 'Batting' } else { 'Pitching' }
    Update-Card
})
$nav.Controls.Add($switchPost)
foreach ($control in (@($nav.Controls) + @($actions.Controls))) {
    $control.Font = $uiFont
    $control.Margin = [Windows.Forms.Padding]::new(4)
    if ($control -is [Windows.Forms.Button]) {
        $control.FlatStyle = 'Flat'
        $control.FlatAppearance.BorderColor = $script:theme19.Border
        $control.BackColor = $script:theme19.Canvas
        $control.Padding = [Windows.Forms.Padding]::new(6,2,6,2)
    }
}
$navFont16=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.41),'Bold','Pixel')
$toolsFont16=[Drawing.Font]::new('Segoe UI Semibold',[single]($fontPixels*1.36),'Regular','Pixel')
$switchPost.Font=$toolsFont16
foreach ($tab in $buttons.Values) {
    [Navigation219]::Tab($tab)
    $tab.Font=$navFont16
    $tab.AutoSizeMode='GrowAndShrink'
    $tab.FlatAppearance.BorderSize=0
    $tab.Padding=[Windows.Forms.Padding]::new(10,5,10,7)
    $tab.Margin=[Windows.Forms.Padding]::new(2)
}
$milestones = Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/milestones.zip')
$grid.Add_CellContentClick({
    param($sender,$eventArgs)
    if ($script:mode -ne 'milestones' -or $eventArgs.RowIndex -lt 0 -or $eventArgs.ColumnIndex -ne 1) { return }
    $url = $grid.Rows[$eventArgs.RowIndex].Cells[1].Tag
    if ($url -match '^https://(www\.)?retrosheet\.org/boxesetc/[0-9]{4}/B[A-Za-z0-9]+\.htm$') { Start-Process $url }
})

function Test-Podium230($finish) {
    return ([string]$finish -match '^(#|T-)[123]$')
}
function Set-DetailColumn230($name) {
    $detail=$grid.Columns[$name]
    $detail.DefaultCellStyle.WrapMode='True'
    $detail.DefaultCellStyle.Alignment='MiddleLeft'
    $detail.HeaderCell.Style.Alignment='MiddleLeft'
    $detail.MinimumWidth=150
    $detail.AutoSizeMode='Fill'
}
function Show-Milestones($playerId,$cutoff,$selectedYear) {
    $grid.Columns.Clear()
    foreach ($label in 'Section','Date','Milestone','Career total','Needed','Game detail') {
        [void]$grid.Columns.Add($label,$label)
        $grid.Columns[$label].SortMode = 'NotSortable'
        $grid.Columns[$label].DefaultCellStyle.Alignment = 'MiddleLeft'
    }
    $grid.Columns['Career total'].DefaultCellStyle.Alignment = 'MiddleRight'
    $grid.Columns['Needed'].DefaultCellStyle.Alignment = 'MiddleRight'
    $entry = $milestones.GetEntry($playerId)
    if (!$entry) {
        [void]$grid.Rows.Add([object[]]@('','', 'No recorded milestones','','',''))
        return
    }
    $reader = [IO.StreamReader]::new($entry.Open())
    try { $data = $json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
    $labels = @('hits','home runs','stolen bases','wins','strikeouts','saves')
    $firsts = @('First hit','First home run','First stolen base','First win','First pitching strikeout','First save')
    $steps = @(
        ,@(1,100,500,1000,1500,2000,2500,3000,3500,4000,4500,5000,5500,6000)
        ,@(1,50,100,200,300,400,500,600,700,800,900,1000)
        ,@(1,50,100,200,300,400,500,600,700,800,900,1000,1100,1200,1300,1400,1500,1600)
        ,@(1,50,100,150,200,250,300,350,400,450,500,550,600)
        ,@(1,100,500,1000,1500,2000,2500,3000,3500,4000,4500,5000,5500,6000,6500)
        ,@(1,50,100,200,300,400,500,600,700,800)
    )
    $totals = @($null,$null,$null,$null,$null,$null)
    foreach ($y in ($data[0].Keys | Sort-Object)) {
        if ([int]$y -gt $cutoff) { break }
        for ($j=0; $j -lt 6; $j++) {
            $v = $data[0][$y][$j]
            if ($null -ne $v) { $totals[$j] = $v }
        }
    }
    for ($j=0; $j -lt 6; $j++) {
        if ($null -eq $totals[$j] -or $totals[$j] -le 0) { continue }
        foreach ($target in $steps[$j]) {
            if ($target -gt $totals[$j]) {
                [void]$grid.Rows.Add([object[]]@('Approaching','',('{0:N0} {1}' -f $target,$labels[$j]),('{0:N0}' -f $totals[$j]),('{0:N0}' -f ($target-$totals[$j])), ''))
                break
            }
        }
    }
    foreach ($item in $data[1]) {
        if ([int]$item[0] -gt $cutoff) { continue }
        $j = [int]$item[2]
        $title = if ($item[3] -eq 1) { $firsts[$j] } else { '{0:N0} {1}' -f $item[3],$labels[$j] }
        $rowIndex = $grid.Rows.Add([object[]]@('Reached',$item[1],$title,'','',$item[5]))
        $row = $grid.Rows[$rowIndex]
        if ($item[0] -eq $selectedYear) { $row.DefaultCellStyle.BackColor = $script:theme19.Current }
        if ($item[4]) {
            $link = New-Object Windows.Forms.DataGridViewLinkCell
            $link.Value = $item[1]
            $link.Tag = $item[4]
            $link.LinkColor=$script:theme19.BlueInk
            $link.VisitedLinkColor=$script:theme19.BlueInk
            $link.ActiveLinkColor=$script:theme19.Text
            $link.LinkBehavior='AlwaysUnderline'
            $row.Cells[1] = $link
        }
    }
    if (!$grid.Rows.Count) { [void]$grid.Rows.Add([object[]]@('','','No recorded milestones in this range','','','')) }
}

$script:gridSorts=@{}
$script:markedSeasons=@{}
$script:statView=$null
function Get-StatSortValue($value,[string]$column) {
    $text=([string]$value).Trim()
    if (!$text -or $text -in '-','—') { return $null }
    if ($column -in 'Team','Opp','Lg','Pos','Round','Awards','Years') { return $text }
    $text=($text -replace '[★*%]','').Trim()
    if ($column -in 'IP','Inn' -and $text -match '^(\d+)(?:\.([012]))?$') {
        return 3*[int]$Matches[1]+[int]$Matches[2]
    }
    $number=0.0
    if ([double]::TryParse($text,[Globalization.NumberStyles]::Float,[cultureinfo]::InvariantCulture,[ref]$number)) { return $number }
    return $null
}
function Apply-StatOrder {
    $state=$script:gridSorts[$script:statView]
    $groups=$script:statBlocks
    if ($state -and $grid.Columns.Contains($state.Column)) {
        $col=$grid.Columns[$state.Column]
        foreach ($block in $groups) {
            $raw=$block.Anchor.Cells[$col.Index].Value
            if ($null -ne $block.FullSeason -and $col.Index -lt $block.FullSeason.Length) {
                $raw=$block.FullSeason[$col.Index]
            }
            $block.Value=Get-StatSortValue $raw $col.Name
        }
        $groups=@($groups | Sort-Object @{Expression={ $null -eq $_.Value }},@{Expression={ $_.Value };Descending=$state.Desc},Order)
        $col.HeaderCell.SortGlyphDirection=if ($state.Desc) { 'Descending' } else { 'Ascending' }
    }
    $ordered=[Collections.Generic.List[Windows.Forms.DataGridViewRow]]::new()
    foreach ($block in $groups) { $ordered.AddRange($block.Rows) }
    $ordered.AddRange($script:statFooters)
    if ($ordered.Count) {
        $sortedOffset=$grid.HorizontalScrollingOffset
        $grid.CurrentCell=$null
        $grid.Rows.Clear()
        $grid.Rows.AddRange($ordered.ToArray())
        $grid.CurrentCell=$null
        if ($script:gridReady) { $grid.HorizontalScrollingOffset=$sortedOffset }
        $grid.ClearSelection()
        $grid.RefreshTools()
    }
}
function Set-WarLegend198 {
    if ($null -eq $script:heatLegend198) { New-WarLegend198 }
    $heatLegend198.BackColor=$script:theme19.Canvas
    $heatLegend198.ForeColor=$form.ForeColor
    $heatLegend198.Controls[0].BackColor=$script:theme19.Canvas
    $base198=@('#FCE4E4','#FCEBD9','#FFF8D6','#DCF2DF','#D9EBFF')
    $strong198=@('#F4B6B6','#FAD7AA','#FFF0B3','#B7E4C7','#9AC7F5')
    if ($script:dark19) {
        $base198=@('#52282F','#50351F','#48411C','#184637','#1B385A')
        $strong198=@('#793440','#704322','#62541C','#205D43','#254F80')
    }
    $script:base198=@()
    $script:strong198=@()
    for ($j198=0;$j198 -lt 5;$j198++) {
        $script:base198+=[Drawing.ColorTranslator]::FromHtml($base198[$j198])
        $script:strong198+=[Drawing.ColorTranslator]::FromHtml($strong198[$j198])
        $chip=$heatLegend198.Controls[$j198+1]
        $chip.BackColor=if ($script:heat198 -eq 2) { $script:base198[$j198] } else { $script:strong198[$j198] }
    }
    $heatLegend198.Visible=$true
}
function Set-WarHeat198($line198,$yr198,$team198,$active198) {
    $warCell198=$line198.Cells['bWAR']
    $raw198=([string]$warCell198.Value).Trim().Replace(',','.').Replace('−','-')
    if ($raw198 -notmatch '^[+-]?\d+(?:\.\d+)?$') { return }
    $v198=[Math]::Round([double]::Parse($raw198,[Globalization.CultureInfo]::InvariantCulture),1)
    $tier198=if ($v198 -lt 0) { 0 } elseif ($v198 -lt 2) { 1 } elseif ($v198 -lt 5) { 2 } elseif ($v198 -lt 8) { 3 } else { 4 }
    $warCell198.ToolTipText="$raw198 bWAR · $yr198 $team198`n$($heatLegend198.Controls[$tier198+1].Text)"
    $warCell198.Style.Font=$script:statBoldFont
    $line198.Tag.Heat=$script:strong198[$tier198]
    $warCell198.Style.BackColor=$line198.Tag.Heat
    if ($script:heat198 -eq 2) {
        $line198.DefaultCellStyle.BackColor=$script:base198[$tier198]
        $line198.Tag.Original=$script:base198[$tier198]
        $line198.Tag.Blue=([int]$yr198 -eq $active198)
        $line198.Tag.Purple=($team198 -eq 'Total')
        if ($line198.Tag.Purple) { $line198.DefaultCellStyle.Font=$script:statBoldFont }
    }
}
function Initialize-StatRows([int]$currentYear) {
    $teamView=$byTeam.Checked -and $script:mode -ne 'postseason'
    $script:statView="$script:mode|$teamView"
    if ($script:mode -eq 'postseason') { $script:statView+="|$script:discipline" }
    $script:statBlocks=[Collections.ArrayList]::new()
    $script:statFooters=[Collections.Generic.List[Windows.Forms.DataGridViewRow]]::new()
    $useHeat198=$script:heat198 -gt 0 -and !$teamView -and $script:mode -in 'batting','pitching' -and $grid.Columns.Contains('bWAR')
    if ($useHeat198) {
        try { Set-WarLegend198 }
        catch {
            $useHeat198=$false
            $script:heat198=0
            if ($null -ne $script:heatLegend198) { $heatLegend198.Visible=$false }
            [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'WAR shading disabled for this session')
        }
    }
    $seasonGroups=@{}
    $hiddenTotals=@{}
    if (!$teamView -and $script:mode -in 'batting','pitching' -and $replayOnly.Checked -and $replay.Checked) {
        foreach ($historyLine in $cardRows) {
            if ($historyLine[0] -eq $currentYear -and $historyLine[2] -eq 'Total') {
                $hiddenTotals[[string]$currentYear]=$historyLine
            }
        }
    }
    $occurrences=@{}
    $kind253=if ($script:mode -eq 'postseason') { $script:discipline } else { $script:mode }
    $defs253=Get-Glossary253 $kind253
    foreach ($col in $grid.Columns) {
        $col.SortMode='Programmatic'
        if (!$col.ToolTipText) {
            $hint253='Click to sort, reverse, then restore the original order.'
            if ($defs253[$col.Name]) { $hint253=$defs253[$col.Name]+[Environment]::NewLine+$hint253 }
            $col.ToolTipText=$hint253
        }
    }
    foreach ($row in $grid.Rows) {
        $season=if (!$teamView) { ([string]$row.Cells['Season'].Value -replace '★','').Trim() }
        if ($season -eq 'Career') { $script:statFooters.Add($row); continue }
        $isReplay=$row.DefaultCellStyle.BackColor -eq $script:theme19.Replay
        if ($useHeat198 -and $isReplay -and $null -ne $row.Cells['bWAR'].Value) {
            $score2104=[double]$row.Cells['bWAR'].Value
            $tier2104=if ($score2104 -lt 0) { 0 } elseif ($score2104 -lt 2) { 1 } elseif ($score2104 -lt 5) { 2 } elseif ($score2104 -lt 8) { 3 } else { 4 }
            $row.Cells['bWAR'].Style.BackColor=$script:strong198[$tier2104]
            $row.Cells['bWAR'].Style.Font=$script:statBoldFont
        }
        $seasonKey=if ($season -eq 'Replay') { [string]$currentYear } else { $season }
        $team=[string]$row.Cells['Team'].Value
        if (!$teamView -and $script:mode -ne 'postseason' -and $season -match '^\d{4}$') {
            $position=if ($grid.Columns.Contains('Pos')) { $row.Cells['Pos'].Value }
            $prefix="$script:mode|$seasonKey|$team|$position|$isReplay"
            $occurrences[$prefix]=1+[int]$occurrences[$prefix]
            $key="$prefix|$($occurrences[$prefix])"
            $row.Tag=@{MarkKey=$key; Original=$row.DefaultCellStyle.BackColor}
            if ($useHeat198 -and !$isReplay) { Set-WarHeat198 $row $season $team $currentYear }
            if ($script:markedSeasons.ContainsKey($key)) {
                $row.DefaultCellStyle.BackColor=$script:theme19.Marked
                if ($row.Tag.Heat) { $row.Cells['bWAR'].Style.BackColor=[Drawing.Color]::Empty }
            }
        }
        $grouped=!$teamView -and $script:mode -in 'batting','pitching'
        if ($grouped -and $seasonGroups.ContainsKey($seasonKey)) {
            $block=$seasonGroups[$seasonKey]
            if ($team -eq 'Total' -and !$isReplay) { $block.Anchor=$row }
        } else {
            $block=[pscustomobject]@{Anchor=$row; FullSeason=$null; Rows=[Collections.Generic.List[Windows.Forms.DataGridViewRow]]::new(); Order=$row.Index; Value=$null}
            [void]$script:statBlocks.Add($block)
            if ($grouped) { $seasonGroups[$seasonKey]=$block; $block.FullSeason=$hiddenTotals[$seasonKey] }
        }
        $block.Rows.Add($row)
    }
    if ($script:gridSorts.ContainsKey($script:statView)) { Apply-StatOrder }
}
$grid.Add_ColumnHeaderMouseClick({
    param($sender,$e)
    if (!$script:statView -or $e.ColumnIndex -lt 0 -or $e.Button -ne 'Left') { return }
    $column=$grid.Columns[$e.ColumnIndex]
    $state=$script:gridSorts[$script:statView]
    foreach ($c in $grid.Columns) { $c.HeaderCell.SortGlyphDirection='None' }
    if (!$state -or $state.Column -ne $column.Name) {
        $ascending=$column.Name -in 'Season','Years','Team','Opp','Lg','Pos','Round','Awards'
        if ($script:mode -eq 'fielding' -and $column.Name -in 'E/1K','SB/9','PB/9') { $ascending=$true }
        if ($script:mode -eq 'batting' -and $column.Name -in 'K%','AB/HR') { $ascending=$true }
        if ($script:mode -eq 'pitching' -or ($script:mode -eq 'postseason' -and $script:discipline -eq 'Pitching')) {
            $ascending=$ascending -or $column.Name -in 'ERA','FIP','WHIP','BAA','H9','HR9','BB9','BB%','H%','HR%','HBP%','ERA-FIP'
        }
        $script:gridSorts[$script:statView]=@{Column=$column.Name; Desc=!$ascending; Reversed=$false}
    } elseif (!$state.Reversed) {
        $state.Desc=!$state.Desc
        $state.Reversed=$true
    } else { $script:gridSorts.Remove($script:statView) }
    Apply-StatOrder
})
$grid.Add_CellMouseClick({
    param($sender,$e)
    if (!$script:statView -or $e.Button -ne 'Left' -or $e.RowIndex -lt 0 -or $e.ColumnIndex -lt 0) { return }
    if ($grid.Columns[$e.ColumnIndex].Name -ne 'Season') { return }
    $row=$grid.Rows[$e.RowIndex]
    if (!$row.Tag -or !$row.Tag.MarkKey) { return }
    $key=$row.Tag.MarkKey
    if ($script:markedSeasons.ContainsKey($key)) {
        $script:markedSeasons.Remove($key)
        $row.DefaultCellStyle.BackColor=$row.Tag.Original
    } else {
        $script:markedSeasons[$key]=$true
        $row.DefaultCellStyle.BackColor=$script:theme19.Marked
    }
    $grid.ClearSelection()
    if ($row.Tag.Heat) {
        $row.Cells['bWAR'].Style.BackColor=if ($script:markedSeasons.ContainsKey($key)) { [Drawing.Color]::Empty } else { $row.Tag.Heat }
    }
    $grid.InvalidateRow($e.RowIndex)
})
$grid.Add_RowPostPaint({
    param($sender,$e)
    $tag=$grid.Rows[$e.RowIndex].Tag
    if ($tag -and $tag.MarkKey -and $script:markedSeasons.ContainsKey($tag.MarkKey)) {
        $e.Graphics.FillRectangle([Drawing.Brushes]::DarkGoldenrod,$e.RowBounds.Left,$e.RowBounds.Top,4,$e.RowBounds.Height)
    } elseif ($tag -and $tag.Heat) {
        $left198=$e.RowBounds.Left
        if ($tag.Blue) {
            $e.Graphics.FillRectangle([Drawing.Brushes]::DodgerBlue,$left198,$e.RowBounds.Top,5,$e.RowBounds.Height)
            $left198+=5
        }
        if ($tag.Purple) { $e.Graphics.FillRectangle([Drawing.Brushes]::MediumPurple,$left198,$e.RowBounds.Top,5,$e.RowBounds.Height) }
    }
})

$fieldExtras=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/field-extras.json')))
function Set-CatcherTotals($gridRow,$records) {
    if (!$records.Count) {
        $gridRow.Cells['CS%'].Value=$null
        return
    }
    $pb=0; $sb=0; $cs=0; $knownPB=$true; $knownSB=$true; $knownCS=$true
    foreach ($rec in $records) {
        if ($null -eq $rec[2]) { $knownPB=$false } else { $pb+=$rec[2] }
        if ($null -eq $rec[3]) { $knownSB=$false } else { $sb+=$rec[3] }
        if ($null -eq $rec[4]) { $knownCS=$false } else { $cs+=$rec[4] }
    }
    $gridRow.Cells['PB'].Value=if ($knownPB) { $pb }
    $gridRow.Cells['SB'].Value=if ($knownSB) { $sb }
    $gridRow.Cells['CS'].Value=if ($knownCS) { $cs }
    $gridRow.Cells['CS%'].Value=if ($knownCS -and $knownSB -and ($sb+$cs)) { (100.0*$cs/($sb+$cs)).ToString('0.0',[cultureinfo]::InvariantCulture) }
}
function Format-WarLine($modeName,$totals,$peaks,$caption) {
    $parts=@()
    $slots=if ($modeName -eq 'pitching') { 2 } elseif ($modeName -eq 'fielding') { 1 } else { 0,1 }
    foreach ($i in $slots) {
        if (!$totals[$i]) { continue }
        $label=@('bWAR','dWAR','Pitching bWAR')[$i]
        $parts+="$label $($totals[$i])"
    }
    if (!$parts.Count) { return '' }
    $main=@($slots)[0]
    if (!$totals[$main]) { $main=1 }
    if ($peaks[$main]) {
        $stat=if ($main -eq 1) { 'dWAR' } else { 'bWAR' }
        $bestLabel=if ($totals[$main].EndsWith('*')) { 'Best recorded' } else { 'Best' }
        $bestText=$peaks[$main] -replace ', (\d{4}, .*)\)$',', …)'
        $parts+="$bestLabel $stat $bestText"
    }
    return "$caption    " + ($parts -join '    ·    ')
}
function Set-ClubWar($careerGrid,$modeName,$clubs,$maxYear) {
    $sets=@{}
    foreach ($line in $careerGrid.Rows) {
        $clubName=[string]$line.Cells['Team'].Value
        if (!$sets.ContainsKey($clubName)) { $sets[$clubName]=@() }
        $sets[$clubName]+=,$line
    }
    foreach ($clubName in $sets.Keys) {
        $years=$clubs[$clubName]
        if (!$years) { continue }
        $last=$years.Keys | Where-Object { [int]$_ -le $maxYear } | Sort-Object -Descending | Select-Object -First 1
        if ($last) { Set-CareerWar $careerGrid $modeName $years[$last] $sets[$clubName] }
    }
}
function Set-CareerWar($careerGrid,$modeName,$values,$clubRows=$null) {
    if ($null -ne $clubRows) { $footers=@($clubRows) }
    else { $footers=@($careerGrid.Rows | Where-Object { $_.Cells['Season'].Value -eq 'Career' }) }
    if (!$footers.Count) { return }
    $target=$footers[0]
    $metrics=@('bWAR','dWAR')
    if ($modeName -eq 'pitching') { $metrics=@('bWAR') }
    if ($modeName -eq 'fielding') {
        $metrics=@('dWAR')
        $eligible=@($footers | Where-Object { $_.Cells['Pos'].Value -notin 'P','DH','OF' })
        if (!$eligible.Count) { $eligible=@($footers | Where-Object { $_.Cells['Pos'].Value -eq 'OF' }) }
        if (!$eligible.Count) { return }
        $target=$eligible[0]
        $best=-1.0
        foreach ($line in $eligible) {
            $innings=0.0
            [void][double]::TryParse([string]$line.Cells['Inn'].Value,[Globalization.NumberStyles]::AllowDecimalPoint,[cultureinfo]::InvariantCulture,[ref]$innings)
            $score=$innings*100000+[int]$line.Cells['G'].Value
            if ($score -gt $best) { $best=$score; $target=$line }
        }
    }
    foreach ($metric in $metrics) {
        $slot=if ($metric -eq 'dWAR') { 1 } elseif ($modeName -eq 'pitching') { 2 } else { 0 }
        $cell=$target.Cells[$metric]
        $cell.Value=$values[$slot]
        $detail=if ($slot -eq 1) { 'Overall defensive WAR across all positions, including positional adjustments.' } elseif ($slot -eq 2) { 'Pitching WAR only.' } else { 'Position player WAR including defense. Pitching WAR is separate.' }
        if ($null -eq $cell.Value) { $detail+=' No verified seasons available.' }
        elseif (([string]$cell.Value).EndsWith('*')) { $detail+=' * Partial total. One or more seasons lack a verified value.' }
        $cell.ToolTipText=$detail+' Historical seasons only, rounded after summing.'
    }
}
function Set-Columns($columnEntry) {
    $grid.Columns.Clear()
foreach ($c in ((Read-Entry $columnEntry) -split '\|')) {
    if ($columnEntry -eq 'field-columns' -and $c -eq 'SB%') { $c='CS%' }
    [void]$grid.Columns.Add($c,$c)
    $grid.Columns[$c].HeaderCell.Style.Font = $script:statBoldFont
    $grid.Columns[$c].SortMode = 'NotSortable'
}
# Change display order only, preserving the historical row schema.
$nextWarIndex = $grid.Columns['Lg'].DisplayIndex + 1
foreach ($warColumn in 'bWAR','dWAR') {
    if ($grid.Columns.Contains($warColumn)) {
        $grid.Columns[$warColumn].DisplayIndex = $nextWarIndex
        $nextWarIndex++
    }
}
if ($grid.Columns.Contains('dWAR')) {
    $grid.Columns['dWAR'].ToolTipText='Baseball-Reference defensive WAR for the full season or team stint. Shown once on Fielding at the primary position. * indicates partial career coverage. Includes positional adjustment and is already reflected in bWAR. Replay rows use experimental APCB estimates.'
}
if ($grid.Columns.Contains('bWAR')) {
    $grid.Columns['bWAR'].ToolTipText='Baseball-Reference Wins Above Replacement for this historical season or team stint. Career sums historical seasons once. * indicates partial coverage. Replay rows show independent experimental APCB estimates from saved games.'
}
$grid.Columns['Season'].DefaultCellStyle.Alignment = 'MiddleLeft'
$grid.Columns['Season'].HeaderCell.Style.Alignment = 'MiddleLeft'
foreach ($field in 'Team','Lg') { $grid.Columns[$field].DefaultCellStyle.Alignment = 'MiddleCenter' }
}
$form.Controls.Add($grid)
$script:newest210=$false
$txPanel=[Windows.Forms.Panel]::new()
$txPanel.Visible=$false
$txPanel.Dock='Fill'
$txText=[Windows.Forms.RichTextBox]::new()
$txText.Dock='Fill'
$txText.BorderStyle='None'
$txText.ReadOnly=$true
$txText.DetectUrls=$false
$txText.WordWrap=$true
$txText.ScrollBars='Vertical'
$txSort=[Windows.Forms.Button]::new()
$txSort.Dock='Top'
$txSort.FlatStyle='Flat'
$txSort.FlatAppearance.BorderSize=0
$txSort.TextAlign='MiddleLeft'
$txPanel.Controls.Add($txText)
$txPanel.Controls.Add($txSort)
$form.Controls.Add($txPanel)
$form.Controls.SetChildIndex($txPanel,0)
function Format-Date210([string]$date210) {
    $dt=[datetime]::MinValue
    $culture=[Globalization.CultureInfo]::InvariantCulture
    foreach ($fmt in 'yyyy-MM-dd','yyyy-MM') {
        if ([datetime]::TryParseExact($date210,$fmt,$culture,[Globalization.DateTimeStyles]::None,[ref]$dt)) {
            if ($fmt.Length -eq 7) { return $dt.ToString('MMMM yyyy',$culture) }
            return $dt.ToString('MMMM d, yyyy',$culture)
        }
    }
    return $date210
}
function Join-Names210($people210) {
    if ($people210.Count -lt 3) { return ($people210 -join ' and ') }
    return (($people210[0..($people210.Count-2)] -join ', ') + ', and ' + $people210[-1])
}
function Format-Move210($m,$cut) {
    $kind=$m[2]; $src=$m[3]; $dst=$m[4]; $note=$m[5]
    $line=$kind
    if ($src) { $line+=" from $src" }
    if ($dst) { $line+=" to $dst" }
    $extra=@(); $outgoing=@(); $incoming=@(); $later=@(); $pending=$false
    $simple=($kind -eq 'Traded' -and $src -and $dst -and $src -ne $dst)
    if ($m.Length -gt 6) {
        foreach ($p in $m[6]) {
            if ($p[0] -gt $cut) { $pending=$true; continue }
            $extra+=$p[1]
            $match210=[regex]::Match($p[1],'^(.+?) → (.+?)(?: \((\d{4}-\d\d(?:-\d\d)?)\))?$')
            $who=$match210.Groups[1].Value; $club=$match210.Groups[2].Value
            if (!$match210.Success -or $club -notin @($src,$dst)) { $simple=$false; continue }
            if ($match210.Groups[3].Success) {
                $when=Format-Date210 $match210.Groups[3].Value
                $prep210=if ($match210.Groups[3].Length -eq 7) { 'In' } else { 'On' }
                $later+="$prep210 $when, $club received $who."
            } elseif ($club -eq $dst) { $outgoing+=$who } else { $incoming+=$who }
        }
    }
    if ($simple) {
        $line="Traded by the $src"
        if ($outgoing.Count) { $line+=" along with $(Join-Names210 $outgoing)" }
        $line+=" to the $dst"
        if ($incoming.Count) { $line+=" for $(Join-Names210 $incoming)" }
        $extra=$later
    } elseif ($src -and !$dst) {
        switch ($kind) {
            'Released' { $line="Released by the $src" }
            'Granted free agency' { $line="Granted free agency by the $src" }
        }
    } elseif ($dst -and !$src) {
        switch ($kind) {
            'Amateur draft' { $line="Selected by the $dst in the $($m[0]) amateur draft" }
            'Drafted, did not sign' { $line="Drafted by the $dst but did not sign" }
            'Signed after draft' { $line="Signed with the $dst after the draft" }
            'Signed as free agent' { $line="Signed with the $dst as a free agent" }
            'Signed as amateur free agent' { $line="Signed with the $dst as an amateur free agent" }
            'Signed with first major league team' { $line="Signed with the $dst, his first major league team" }
        }
    } elseif ($src -and $dst) {
        switch ($kind) {
            'Purchased' { $line="Purchased by the $dst from the $src" }
            'Claimed on waivers' { $line="Claimed off waivers by the $dst from the $src" }
            'Rule 5 draft' { $line="Selected by the $dst from the $src in the Rule 5 draft" }
        }
    }
    if ($note) { $line+=" ($note)" }
    $line+='.'
    if ($extra.Count) { $line+=' '+($extra -join '  ·  ') }
    if ($pending) { $line+=' Additional trade details pending.' }
    return $line
}
function Show-Timeline210 {
    $txText.SuspendLayout()
    try {
        $t210=$script:theme19
        $txText.Clear()
        $txText.Font=$script:statBodyFont
        $txText.BackColor=$t210.Canvas
        $txText.ForeColor=$t210.Text
        $txSort.BackColor=$t210.Identity
        $txSort.ForeColor=$t210.IdentityInk
        $txSort.Font=$script:statBoldFont
        $txSort.Height=$txSort.Font.Height+16
        $order210=if ($script:newest210) { 'Newest first ↓' } else { 'Oldest first ↑' }
        $range211=if ($script:cut210 -eq 9999) { 'Full career' } else { "Through $script:cut210" }
        $txSort.Text="  Transactions ($n210)    ·    $range211    ·    $order210    ·    Click to reverse order"
        $nl210=[Environment]::NewLine
        $txText.SelectionIndent=14
        $txText.SelectionRightIndent=14
        $txText.SelectedText=$nl210
        $n210=$script:moves210.Count
        if (!$n210) { $txText.SelectedText="No archived moves in this range.$nl210$nl210" }
        $indexes211=[Collections.Generic.List[int]]::new()
        if ($script:newest210) {
            for ($i211=0;$i211 -lt $n210;$i211++) { $indexes211.Add($i211) }
        } else {
            # Reverse date groups while retaining the original order within each date.
            $end211=$n210
            while ($end211 -gt 0) {
                $first211=$end211-1
                while ($first211 -gt 0 -and $script:moves210[$first211-1][1] -eq $script:moves210[$first211][1]) { $first211-- }
                for ($i211=$first211;$i211 -lt $end211;$i211++) { $indexes211.Add($i211) }
                $end211=$first211
            }
        }
        foreach ($idx210 in $indexes211) {
            $m210=$script:moves210[$idx210]
            $txText.SelectionFont=$script:statBoldFont
            $txText.SelectionColor=$t210.BlueInk
            $txText.SelectionBackColor=if ($m210[0] -eq $script:year210) { $t210.Current } else { $t210.Canvas }
            $txText.SelectedText="$(Format-Date210 $m210[1])    "
            $story210=Format-Move210 $m210 $script:cut210
            $clubs210=@($m210[3],$m210[4]) | Where-Object { $_ } | ForEach-Object { [regex]::Escape($_) }
            $parts210=if ($clubs210) { [regex]::Split($story210,'('+($clubs210 -join '|')+')') } else { $story210 }
            foreach ($part210 in $parts210) {
                if (!$part210) { continue }
                $txText.SelectionFont=if ($part210 -in @($m210[3],$m210[4])) { $script:statBoldFont } else { $script:statBodyFont }
                $txText.SelectionColor=$t210.Text
                $txText.SelectedText=$part210
            }
            $txText.SelectionBackColor=$t210.Canvas
            $txText.SelectedText=$nl210+$nl210
        }
        $txText.SelectionFont=$script:statBodyFont
        $txText.SelectionColor=$t210.Text
        $txText.SelectedText='Source · Retrosheet, 1873–February 2022 (see Retrosheet-credit.txt)'
        $txText.Select(0,0)
        $txPanel.Visible=$true
        $grid.Visible=$false
        $txText.ScrollToCaret()
    } catch {
        $txPanel.Visible=$false
        $grid.Visible=$true
        $summary.Text="Timeline unavailable · $($_.Exception.Message)"
    } finally { $txText.ResumeLayout() }
}
$txSort.Add_Click({ $script:newest210=!$script:newest210; Show-Timeline210 })

$script:heatPath198=Join-Path $env:LOCALAPPDATA 'APC Career Card\war-shading.txt'
$script:heat198=0
try {
    $saved198=[IO.File]::ReadAllText($script:heatPath198).Trim()
    if ($saved198 -in '1','2') { $script:heat198=[int]$saved198 }
} catch {}
$script:heatLegend198=$null
function New-WarLegend198 {
$script:heatLegend198=[Windows.Forms.FlowLayoutPanel]::new()
$heatLegend198.Dock='Top'
$heatLegend198.Visible=$false
$heatLegend198.AutoSize=$true
$heatLegend198.AutoSizeMode='GrowAndShrink'
$heatLegend198.WrapContents=$true
$heatLegend198.Font=[Drawing.Font]::new('Segoe UI',[single]([Math]::Max(15.0,[Math]::Min($screen.Width/81.0,$fontPixels*1.26))),'Bold','Pixel')
foreach ($caption198 in 'bWAR','Replacement Level  < 0','Reserve  0.0–1.9','Starter  2.0–4.9','All-Star  5.0–7.9','MVP  8.0+') {
    $chip198=[Windows.Forms.Label]::new()
    $chip198.AutoSize=$true
    $chip198.Text=$caption198
    $chip198.Padding=[Windows.Forms.Padding]::new(9,3,9,3)
    $chip198.Margin=[Windows.Forms.Padding]::new(2)
    $heatLegend198.Controls.Add($chip198)
}
$form.Controls.Add($heatLegend198)
$form.Controls.SetChildIndex($heatLegend198,($form.Controls.GetChildIndex($grid)+1))
}
$form.Controls.Add($toolbar)

$headerText = New-Object Windows.Forms.Panel
$headerText.Dock = 'Fill'
$facts = New-Object Windows.Forms.Label
$facts.Dock = 'Top'
$facts.Padding = $summary.Padding
$facts.Font = [Drawing.Font]::new('Segoe UI',[single]($fontPixels * 1.52),'Regular','Pixel')
$facts.Height = 2 * $facts.Font.Height + 14
$facts.AutoEllipsis = $true
$facts.TextAlign = 'MiddleLeft'
$facts.BackColor = $script:theme19.Canvas
$live = New-Object Windows.Forms.Panel
$script:boardAvailable15=$false
$live.Dock = 'Top'
$live.Visible = $false
$live.BackColor = $script:theme19.Replay
$live.ForeColor = $script:theme19.Text
$live.Padding = [Windows.Forms.Padding]::new(12,3,8,4)
$replayTitle = New-Object Windows.Forms.Label
$replayTitle.Dock = 'Top'
$replayTitle.Font = $headingFont
$replayTitle.Height = $headingFont.Height + 6
$replayTitle.AutoEllipsis = $true
$replayTitle.TextAlign = 'MiddleLeft'
$statFont = [Drawing.Font]::new('Segoe UI',[single]($fontPixels*2.22),'Bold','Pixel')
$groupFont205=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.45),'Bold','Pixel')
$labelFont = [Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.36),'Bold','Pixel')
$comparisonFont = [Drawing.Font]::new('Segoe UI Semibold',[single]($fontPixels*1.48),'Regular','Pixel')
$scoreFont204=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*2.45),'Bold','Pixel')
$compareFont204=[Drawing.Font]::new('Segoe UI Semibold',[single]($fontPixels*1.62),'Regular','Pixel')
$replayScroll = New-Object Windows.Forms.Panel
$replayScroll.Dock = 'Fill'
$replayScroll.AutoScroll = $true
$live.Controls.Add($replayScroll)
$live.Controls.Add($replayTitle)
$insightLine=New-Object Windows.Forms.Label
$insightLine.Dock='Bottom'
$insightLine.AutoSize=$false
$insightLine.AutoEllipsis=$true
$insightLine.UseMnemonic=$false
$insightLine.TextAlign='MiddleLeft'
$insightLine.Padding=[Windows.Forms.Padding]::new(10,1,10,1)
$insightLine.Font=$comparisonFont
$insightLine.BackColor=$script:theme19.Info
$insightLine.ForeColor=$script:theme19.BlueInk
$insightLine.Visible=$false
$live.Controls.Add($insightLine)
$sampleStrip=New-Object Windows.Forms.Panel
$sampleStrip.Dock='Top'
$sampleStrip.Height=$comparisonFont.Height+13
$sampleStrip.Visible=$false
$sampleParts=@()
foreach ($shade in '#EFF1F4','#E8F1F9','#E3F3EC') {
    $partLabel=New-Object Windows.Forms.Label
    $partLabel.AutoSize=$false
    $partLabel.Dock='None'
    $partLabel.TextAlign='MiddleCenter'
    $partLabel.Font=$comparisonFont
    $partLabel.BackColor=[Drawing.ColorTranslator]::FromHtml($shade)
    $partLabel.ForeColor=$script:theme19.BlueInk
    $partLabel.UseMnemonic=$false
    $partLabel.AutoEllipsis=$true
    $sampleStrip.Controls.Add($partLabel)
    $sampleParts+=$partLabel
}
# Only draw progress when APC supplies a verified schedule length.
$seasonTrack12=[Windows.Forms.Panel]::new()
$seasonTrack12.Dock='Bottom'
$seasonTrack12.Height=[Math]::Max(3,[int]($comparisonFont.Height/5))
$seasonTrack12.Visible=$false
$seasonFill12=[Windows.Forms.Panel]::new()
$seasonFill12.Dock='Left'
$seasonTrack12.Controls.Add($seasonFill12)
$seasonTrack12.Add_SizeChanged({
    param($sender,$e)
    if ($null -ne $sender.Tag) {
        $sender.Controls[0].Width=[int]($sender.ClientSize.Width*[double]$sender.Tag)
    }
})
$sampleParts[0].Controls.Add($seasonTrack12)
function Update-ReplayStripBounds($strip) {
    $pixels=$strip.ClientSize.Width
    if ($pixels -lt 12 -or $strip.Controls.Count -ne 3) { return }
    $breaks=@(0,[int]($pixels*0.31),[int]($pixels*0.61),$pixels)
    for ($idx=0;$idx -lt 3;$idx++) {
        $tile=$strip.Controls[$idx]
        $tile.SetBounds(($breaks[$idx]+1),0,($breaks[$idx+1]-$breaks[$idx]-2),[Math]::Max(1,($strip.ClientSize.Height-2)))
        if ($null -ne $tile.Tag) {
            $wideText=[string]$tile.Tag.FullText
            $required=[Windows.Forms.TextRenderer]::MeasureText($wideText,$tile.Font).Width
            if (($required+8) -le $tile.Width) { $tile.Text=$wideText }
            else { $tile.Text=$tile.Tag.ShortText }
        }
    }
}
$live.Add_SizeChanged({ param($sender,$e)
    if ($sender.Visible -and $sender.ClientSize.Width -ne $script:boardWidth15) {
        $script:boardWidth15=$sender.ClientSize.Width
        Resize-ReplayBoard12
    }
})
$sampleStrip.Add_Resize({param($sender,$e) Update-ReplayStripBounds $sender})
$live.Controls.Add($sampleStrip)
function Set-SampleText($box,$full,$short,$details) {
    $box.Tag=@{FullText=$full;ShortText=$short}
    $box.Text=$short
    $seasonTips.SetToolTip($box,($full+[Environment]::NewLine+$details))
}
function Get-EqualWorkRate($row,$key,$volume,$factor) {
    if ($volume -gt 0 -and [string]$row[$key] -match '^[0-9]+$') {
        return ([double]$row[$key]*$factor/$volume).ToString('0.0',[cultureinfo]::InvariantCulture)
    }
    return '—'
}
$replayTables = @{}
$historicalColumns=@{batting=((Read-Startup125 'columns') -split '[|]'); pitching=((Read-Startup125 'pitch-columns') -split '[|]')}
function Get-ComparisonOuts($ip) {
    if ([string]$ip -match '^(\d+)(?:\.([012]))?$') { return 3*[int]$Matches[1]+[int]$Matches[2] }
}
function Get-ProjectionStamp($folder) {
    $team = [IO.FileInfo]::new([IO.Path]::Combine($folder,'Teamdata'))
    $sked = [IO.FileInfo]::new([IO.Path]::Combine($folder,'SKED.SKD'))
    $t = if ($team.Exists) { "$($team.Length):$($team.LastWriteTimeUtc.Ticks)" } else { '-' }
    $s = if ($sked.Exists) { "$($sked.Length):$($sked.LastWriteTimeUtc.Ticks)" } else { '-' }
    return "$folder|$script:recordStamp|$t|$s"
}
function Get-ProjectionGames($folder,$playerNumber,$targetYear,$targetCode) {
    if (!$playerNumber) { return }
    try {
        $key=Get-ProjectionStamp $folder
        if ($script:projectionKey -ne $key) {
            $script:projectionKey=$null
            $script:projectionNotes1932=@{}
            $script:seasonByRecord=@{}
            $teamFile=[IO.FileInfo]::new([IO.Path]::Combine($folder,'Teamdata'))
            $schedule=[IO.FileInfo]::new([IO.Path]::Combine($folder,'SKED.SKD'))
            if (!$teamFile.Exists) { return }
            $teams=[IO.File]::ReadAllBytes($teamFile.FullName)
            if (!$teams.Length -or $teams.Length % 1000) { return }
            $byRecord=@{}
            $lengthByRecord=@{}
            $scheduled=@{}
            $validSchedule=$false
            $notes1932=@{}
            $clubsByPlayer=@{}
            if ($schedule.Exists) {
                try {
                    $games=[IO.File]::ReadAllBytes($schedule.FullName)
                    if ($games.Length -ge 199 -and ($games.Length % 200) -in 0,199) {
                        $validSchedule=$true
                        $maxClub=$teams.Length/1000
                        for ($i=0;$i+107 -le $games.Length;$i+=200) {
                            $visitor=[int]$games[$i]
                            $homeClub1932=[int]$games[$i+1]
                            if ($visitor -lt 1 -or $homeClub1932 -lt 1 -or $visitor -gt $maxClub -or $homeClub1932 -gt $maxClub -or $visitor -eq $homeClub1932 -or $games[$i+5] -notin (1..12) -or $games[$i+6] -notin (1..31)) {
                                $validSchedule=$false
                            } else {
                                $scheduled[$visitor]++
                                $scheduled[$homeClub1932]++
                            }
                        }
                    }
                } catch { $validSchedule=$false }
            }
            for ($i=0;$i -lt $teams.Length;$i+=1000) {
                $club=1+[int]($i/1000)
                $starts=0
                $decisions=0
                $mostAppearances=0
                $defStarts=@(0,0,0,0,0,0,0,0)
                $roster=@{}
                for ($j=0;$j -lt 50;$j++) {
                    $n=[int][BitConverter]::ToUInt16($teams,$i+101+2*$j)
                    if (!$n -or $n*1200 -gt $script:replayBytes.Length -or $roster.ContainsKey($n)) { continue }
                    $roster[$n]=$true
                    $offset=($n-1)*1200
                    for ($pos1932=0;$pos1932 -lt 8;$pos1932++) {
                        $defStarts[$pos1932]+=[int]$script:replayBytes[$offset+745+10*$pos1932]
                    }
                    $starts+=$script:replayBytes[$offset+543]
                    $decisions+=[int]$script:replayBytes[$offset+550]+[int]$script:replayBytes[$offset+551]
                    $mostAppearances=[Math]::Max([int]$mostAppearances,[int][BitConverter]::ToUInt16($script:replayBytes,$offset+272))
                    $mostAppearances=[Math]::Max([int]$mostAppearances,[int]$script:replayBytes[$offset+542])
                }
                $supported=$starts -gt 0 -and $starts -ge $mostAppearances -and $starts -eq $decisions
                $note1932="Pitching starts $starts, decisions $decisions, most appearances $mostAppearances, defensive starts C through RF: $($defStarts -join ', ')."
                if (!$supported) {
                    foreach ($candidate1932 in $defStarts) {
                        if ($candidate1932 -le 0 -or $candidate1932 -lt $mostAppearances) { continue }
                        if ($validSchedule -and $candidate1932 -gt $scheduled[$club]) { continue }
                        $votes1932=@($defStarts -eq $candidate1932).Count
                        if ($votes1932 -eq 8 -or ($votes1932 -ge 6 -and ($candidate1932 -eq $starts -or $candidate1932 -eq $decisions))) {
                            $starts=$candidate1932
                            $supported=$true
                            $note1932="Verified by $votes1932 of 8 defensive positions. "+$note1932
                            break
                        }
                    }
                }
                # An unscheduled reserve roster cannot supply the active league clock.
                if ($validSchedule -and (!$scheduled[$club] -or $starts -gt $scheduled[$club])) {
                    $supported=$false
                    $note1932="Roster outside the verified schedule. "+$note1932
                }
                $rawCode=[Text.Encoding]::ASCII.GetString($teams,$i+64,3).Trim([char]0,[char]32)
                $clubInfo=[pscustomobject]@{
                    Code=if ($rawCode) { Get-TeamCode $rawCode } else { '?' }
                    Year=[BitConverter]::ToUInt16($teams,$i+50)
                    Games=if ($supported) { $starts } else { 0 }
                    Length=if ($validSchedule) { [int]$scheduled[$club] } else { 0 }
                    Detail=$note1932
                }
                foreach ($n in $roster.Keys) {
                    if (!$clubsByPlayer.ContainsKey($n)) { $clubsByPlayer[$n]=@() }
                    $clubsByPlayer[$n]+=$clubInfo
                    $notes1932[$n]=if ($byRecord.ContainsKey($n)) { 'Record appears on multiple rosters.' } else { $note1932 }
                    if ($byRecord.ContainsKey($n) -or !$supported) { $byRecord[$n]=0 }
                    else {
                        $byRecord[$n]=$starts
                        if ($validSchedule -and $scheduled[$club] -ge $starts) {
                            $lengthByRecord[$n]=[int]$scheduled[$club]
                        }
                    }
                }
            }
            $script:clubsByPlayer1934=$clubsByPlayer
            $script:projectionNotes1932=$notes1932
            $script:seasonByRecord=$lengthByRecord
            $script:projectionByRecord=$byRecord
            $script:projectionKey=$key
        }
        $rec1934=[int]$playerNumber
        $options1934=$script:clubsByPlayer1934[$rec1934]
        if ($options1934.Count -gt 1) {
            $script:seasonByRecord[$rec1934]=0
            $labels1934=($options1934 | ForEach-Object { "$($_.Code) $($_.Year) ($($_.Games) games)" }) -join ', '
            $script:projectionNotes1932[$rec1934]="Multiple rosters for $targetCode $targetYear. $labels1934"
            $active1934=@($options1934 | Where-Object { $_.Length -gt 0 })
            if ($active1934.Count -eq 0) { $active1934=$options1934 }
            $exact1934=@($active1934 | Where-Object { $_.Code -eq $targetCode -and $_.Year -eq $targetYear })
            if ($exact1934.Count -eq 1) { $chosen1934=$exact1934[0] }
            elseif ($active1934.Count -eq 1 -and $active1934[0].Length -gt 0) { $chosen1934=$active1934[0] }
            else { return 0 }
            $script:projectionNotes1932[$rec1934]="Selected $($chosen1934.Code) from multiple rosters. $($chosen1934.Detail)"
            if (!$chosen1934.Games -or ($chosen1934.Length -and $chosen1934.Games -gt $chosen1934.Length)) { return 0 }
            $script:seasonByRecord[$rec1934]=$chosen1934.Length
            return $chosen1934.Games
        }
        return $script:projectionByRecord[$rec1934]
    } catch { return }
}
function Get-ProjectedCount($field,$saved,$games,$seasonGames) {
    if ($field -notin 'IP','ER','W','L','SV','BB','SO','HR','RBI','H','AB','2B','3B','R','SB','CS') { return '' }
    if (!$games -or !$saved -or !$saved.G -or $saved.G -gt $games -or $null -eq $saved[$field]) { return '—' }
    $count=$saved[$field]
    if ($seasonGames -lt $games -or $games -le 0) { return '—' }
    if ($field -eq 'IP') {
        $count=Get-ComparisonOuts $count
        if ($null -eq $count) { return '—' }
    }
    $total=[int][Math]::Round([double]$seasonGames*$count/$games,[MidpointRounding]::AwayFromZero)
    if ($field -eq 'IP') { return ('{0}.{1}' -f [Math]::Floor($total/3),($total%3)) }
    return [string]$total
}
function Get-PaceCell($field,$now,$actual,$work,$original,$unit) {
    if ($null -eq $actual -or [string]$actual -eq '' -or $null -eq $now -or [string]$now -eq '') { return }
    if ($field -in 'W','L','SV') { return }
    if ($field -in 'BA','OBP','SLG','OPS','ERA','Against','WHIP','H9','HR9','BB9','SO9') {
        if (!$work) { return }
        $delta=[double]$now-[double]$actual
        $format=if ($field -eq 'ERA') {'+0.00;-0.00;0.00'} elseif ($field -in 'H9','HR9','BB9','SO9') {'+0.0;-0.0;0.0'} else {'+.000;-.000;.000'}
        return @($delta.ToString($format,[cultureinfo]::InvariantCulture),'Replay minus actual rate')
    }
    if (!$original) { return }
    if ($field -in 'IP','AB') { return @(('{0:0}% used' -f (100*$work/[double]$original)),"Share of historical workload ($unit)") }
    if (!$work -or [double]$actual -le 0) { return }
    $expected=[double]$actual*$work/$original
    return @(('{0:0}%' -f (100*[double]$now/$expected)),("$now observed; {0:0.##} expected at the historical rate per $unit. 100% = historical pace." -f $expected))
}
$script:rateBands=@{BA=0.020;OBP=0.020;SLG=0.040;OPS=0.050;ERA=0.40;WHIP=0.10;Against=0.020;H9=0.75;HR9=0.20;BB9=0.40;SO9=0.75}
function Set-ReplayVariance($cell,$field,$projected,$now,$actual,$work,$original,$unit,$stage) {
    $cell.Text='—'
    $cell.BackColor=(Get-ReplayColor19 ('#FCF6E8'))
    $cell.ForeColor=(Get-ReplayColor19 ('#534427'))
    $seasonTips.SetToolTip($cell,'No comparable historical value or reliable projection.')
    if ([string]$actual -notmatch '^[+-]?[0-9]*[.]?[0-9]+$') { return }
    $pitch=($unit -eq 'inning')
    $lower=if ($pitch) { $field -in 'ER','L','BB','ERA','Against','WHIP','H9','HR9','BB9' } else { $field -in 'SO','CS' }
    $fmt=[cultureinfo]::InvariantCulture
    $pace=@(Get-PaceCell $field $now $actual $work $original $unit)
    if ($script:rateBands.ContainsKey($field)) {
        if (!$pace.Count) { return }
        $cell.Text=$pace[0]
        $band=$script:rateBands[$field]
        $score=[Math]::Round(([double]$now-[double]$actual)/$band,6)
        $tip="Replay minus actual · Neutral within ±$band"
    } else {
        if ($projected -notmatch '^[0-9]+([.][012])?$') { return }
        $base=[double]$actual
        $estimate=[double]$projected
        if ($field -eq 'IP') {
            $base=Get-ComparisonOuts $actual
            $estimate=Get-ComparisonOuts $projected
            if (!$base) { return }
        }
        $tip="Projected $projected vs actual $actual"
        if ($pace.Count) { $tip+=[Environment]::NewLine+"Workload comparison · $($pace[0]) · $($pace[1])" }
        if ($base -lt 5 -and $field -ne 'IP') {
            $cell.Text=($estimate-$base).ToString('+0;-0;0',$fmt)
            $seasonTips.SetToolTip($cell,$tip+[Environment]::NewLine+'Difference in events because actual is below five.')
            return
        }
        $pct=[Math]::Round(100.0*($estimate-$base)/$base,1,[MidpointRounding]::AwayFromZero)
        $cell.Text=$pct.ToString('+0.#;-0.#;0',$fmt)+'%'
        $score=$pct/10.0
        if ($field -in 'AB','IP') { $score=0; $tip+=' · Playing time only' }
        else { $tip+=' · Neutral within ±10%' }
    }
    if ($lower) { $score=-$score; $tip+=' · Lower is better' }
    if ($stage -and [Math]::Abs($score) -gt 1) {
        $strong=($stage -eq 2 -and [Math]::Abs($score) -gt 2.5)
        if ($score -gt 0) {
            $bg=if ($strong) {'#A4E0BE'} elseif ($stage -eq 2) {'#CDEEDB'} else {'#E4F4EB'}
            $fg='#07472F'
        } else {
            $bg=if ($strong) {'#FFB9B4'} elseif ($stage -eq 2) {'#FFDBD6'} else {'#FBEAE7'}
            $fg='#7D201F'
        }
        $cell.BackColor=(Get-ReplayColor19 ($bg))
        $cell.ForeColor=(Get-ReplayColor19 ($fg))
    }
    $seasonTips.SetToolTip($cell,$tip)
}
foreach ($view in 'batting','pitching') {
    $names = if ($view -eq 'batting') { 'AVG OBP SLG OPS HR RBI R H AB 2B 3B BB K SB CS'.Split() }
             else { 'IP ER W L SV ERA BB K BAA WHIP H/9 HR/9 BB/9 K/9'.Split() }
    $layout=[ReplayBoard204]::new()
    $layout.Pitching=($view -eq 'pitching')
    $layout.Gutter=[int][Math]::Max(2.0,$fontPixels*0.20)
    $layout.HeadingFont=$groupFont205
    $layout.Padding=[Windows.Forms.Padding]::new(0,($groupFont205.Height+2),0,0)
    $layout.ForeColor=[Drawing.ColorTranslator]::FromHtml('#14283D')
    $layout.Dock = 'Top'
    $layout.Visible = $false
    $layout.ColumnCount = 1+$names.Count
    $layout.RowCount = 5
    $layout.Height = $layout.Padding.Top+($labelFont.Height+2) + 3*($compareFont204.Height+5) + $scoreFont204.Height+9
    $cellWidth = [Windows.Forms.TextRenderer]::MeasureText('1.000',$scoreFont204).Width + 8
    $cellWidth=[Math]::Max([int]$cellWidth,([Windows.Forms.TextRenderer]::MeasureText('+100.0%',$compareFont204).Width+$layout.Gutter+8))
    $rowLabelWidth=[Windows.Forms.TextRenderer]::MeasureText('Projected 9999',$compareFont204).Width+16
    $layout.MinimumSize = [Drawing.Size]::new(($names.Count*$cellWidth+$rowLabelWidth),$layout.Height)
    [void]$layout.ColumnStyles.Add([Windows.Forms.ColumnStyle]::new('Absolute',$rowLabelWidth))
    [void]$layout.RowStyles.Add([Windows.Forms.RowStyle]::new('Absolute',($labelFont.Height+2)))
    [void]$layout.RowStyles.Add([Windows.Forms.RowStyle]::new('Percent',100))
    foreach ($r in 2,3,4) { [void]$layout.RowStyles.Add([Windows.Forms.RowStyle]::new('Absolute',($compareFont204.Height+5))) }
    # Shared row styles keep each caption and its values on one continuous band.
    $bands=@('#FFFFFF','#184C41','#EDF4FA','#FCF6E8','#F1F2F3') | ForEach-Object { [Drawing.ColorTranslator]::FromHtml($_) }
    $inks=@('#334155','#FFFFFF','#193D59','#534427','#394551') | ForEach-Object { [Drawing.ColorTranslator]::FromHtml($_) }
    # Keep the header and score aligned, including during horizontal scrolling.
    $layout.BackColor=$script:theme19.Canvas
    $bands[0]=[Drawing.ColorTranslator]::FromHtml('#14283D')
    $inks[0]=[Drawing.Color]::White
    $boardTitle=[Windows.Forms.Label]::new()
    $boardTitle.Dock='Fill'
    $boardTitle.TextAlign='MiddleLeft'
    $boardTitle.Padding=[Windows.Forms.Padding]::new(8,0,0,0)
    $boardTitle.Margin=[Windows.Forms.Padding]::Empty
    $boardTitle.Font=$labelFont
    $boardTitle.Text=''
    $boardTitle.BackColor=$bands[0]
    $boardTitle.ForeColor=$inks[0]
    $layout.Controls.Add($boardTitle,0,0)
    $breakColumns=if ($view -eq 'batting') { @(4,7,11,13) } else { @(2,5,8,10) }
    $rowLabels=@()
    foreach ($caption in 'Replay','Projected 162','Variance','Actual') {
        $label=New-Object Windows.Forms.Label
        $label.Dock='Fill'
        $label.Margin=[Windows.Forms.Padding]::Empty
        $label.TextAlign='MiddleLeft'
        $row=$rowLabels.Count+1
        $label.Font=if ($row -eq 1) { $scoreFont204 } else { $compareFont204 }
        $label.BackColor=$bands[$row]
        $label.ForeColor=$inks[$row]
        $label.Padding=[Windows.Forms.Padding]::new(8,0,0,0)
        if ($row -eq 1) { $label.Margin=[Windows.Forms.Padding]::new(0,0,0,2) }
        $label.Text=$caption
        $rowLabels+=$label
        $layout.Controls.Add($label,0,$rowLabels.Count)
    }
    $actualCells=@()
    $projectedCells=@()
    $paceCells=@()
    $valueCells = @()
    for ($col=0; $col -lt $names.Count; $col++) {
        [void]$layout.ColumnStyles.Add([Windows.Forms.ColumnStyle]::new('Percent',(100.0/$names.Count)))
        foreach ($r in 0,1,2,3,4) {
            $cell = [ReplayCell15]::new()
            $cell.Dock = 'Fill'
            $gapLeft=if ($col -eq 0 -or $col -in $breakColumns) { $layout.Gutter } else { 0 }
            $cell.VarianceRow=($r -eq 3)
            $cell.Neutral=$bands[3]
            $gapBelow=if ($r -eq 1) { 2 } else { 0 }
            $cell.Margin=[Windows.Forms.Padding]::new($gapLeft,0,0,$gapBelow)
            $cell.TextAlign = 'MiddleCenter'
            if ($r -eq 0) { $cell.Font=$labelFont; $cell.Text=$names[$col] }
            elseif ($r -eq 1) { $cell.Font=$scoreFont204; $valueCells += $cell }
            elseif ($r -eq 2) { $cell.Font=$compareFont204; $projectedCells+=$cell }
            elseif ($r -eq 3) { $cell.Font=$compareFont204; $paceCells+=$cell }
            else { $cell.Font=$compareFont204; $actualCells+=$cell }
            $cell.BackColor=$bands[$r]
            $cell.ForeColor=$inks[$r]
            $layout.Controls.Add($cell,($col+1),$r)
        }
    }
    $replayScroll.Controls.Add($layout)
    $replayTables[$view] = @{Panel=$layout; Values=$valueCells; Actual=$actualCells; Pace=$paceCells; Projected=$projectedCells; RowLabels=$rowLabels}
}
$live.Add_Paint({
    param($sender,$e)
    if ($sender.Tag -is [Drawing.Color]) {
        $brush = [Drawing.SolidBrush]::new($sender.Tag)
        try { $e.Graphics.FillRectangle($brush,0,0,4,$sender.Height) } finally { $brush.Dispose() }
    }
})
$form.Controls.Add($live)
$numberHistory=New-Object Windows.Forms.FlowLayoutPanel
$numberHistory.Dock='Top'
$numberHistory.WrapContents=$true
$numberHistory.BackColor=$script:theme19.Numbers
$numberHistory.Visible=$false
$historyBand207=[Windows.Forms.Panel]::new()
$historyBand207.Dock='Top'
$historyBand207.Height=0
$numberHistory.Dock='None'
$historyBand207.Controls.Add($numberHistory)
$headerText.Controls.Add($historyBand207)
$badgeColors=@{
 ANA='862633003263';ARI='6E1E33DBB782';ATH='004B36EFB21E';ATL='13274FCE1141'
 BAL='171717DF4601';BOS='0C2340BD3039';BRO='005A9CBAC9E0';BSN='13274FCE1141'
 CAL='002654BA0021';CHA='161616B2B7BB';CHN='0E338CCC3433';CIN='A41124191919'
 CLE='0C2340E31937';COL='33006FBDC1C6';DET='0C2340FA4616';FLO='111111009CA6'
 HOU='002D62EB6E1F';KC1='12284CC41E3A';KCA='004687BD9B60';LAA='862633003263'
 LAN='005A9CE8EFF8';MIA='17171700A3E0';MIL='12284CFFC52F';MIN='002B5CDB3E47'
 ML1='13274FCE1141';ML4='12284CFFC52F';MON='003087E4002B';NY1='171717FD5A1E'
 NYA='0C2340264466';NYN='002D72FF5910';OAK='003831EFB21E';PHA='12284CA6BACB'
 PHI='9E1938002D72';PIT='151515FDB827';SDN='2F241DFCC200';SE1='003B75FFCA28'
 SEA='0C2C56005C5C';SFN='171717FD5A1E';SLA='522915E07031';SLN='9D16350C2340'
 TBA='092C5C8FBCE6';TEX='003278C0111F';TOR='134A8EDE354B';WAS='941D310C2340'
 WS1='0C2340C41E3A';WS2='0C2340C41E3A'
}
function Show-NumberHistory($playerKey,$through) {
    $token="$playerKey|$through|$($scope.Checked)"
    if ($numberHistory.Tag -eq $token) {
        $numberHistory.Visible=($numberHistory.Controls.Count -gt 1)
        return
    }
    $numberHistory.SuspendLayout()
    try {
        $numberHistory.Visible=$false
        $numberHistory.Tag=$null
        while ($numberHistory.Controls.Count) {
            $child=$numberHistory.Controls[0]
            $seasonTips.SetToolTip($child,'')
            $numberHistory.Controls.RemoveAt(0)
            $child.Dispose()
        }
        $runs=New-Object Collections.ArrayList
        $prior=@{}
        $order=@{}
        foreach ($source in @("$playerKey","pitch/$playerKey","field/$playerKey")) {
            if (!$history.GetEntry($source)) { continue }
            foreach ($rec in $json.DeserializeObject((Read-Entry $source))) {
                $yr=[string]$rec[0]; $clubId=[string]$rec[2]
                if ($yr -notmatch '^[0-9]{4}$' -or $clubId -eq 'Total') { continue }
                if (!$order.ContainsKey($yr)) { $order[$yr]=@() }
                if ($order[$yr] -notcontains $clubId) { $order[$yr]+=$clubId }
            }
        }
        $endYear=[Math]::Min([int]$through,[int]([datetime]::Now.Year))
        for ($y=1929;$y -le $endYear;$y++) {
            $map=$jerseys["$playerKey|$y"]
            if (!$map) { continue }
            $clubs=@($order[[string]$y])+@($map.Keys | Sort-Object)
            $seen=@{}
            foreach ($clubId in $clubs) {
                if (!$clubId -or $seen[$clubId] -or !$map.ContainsKey($clubId)) { continue }
                $seen[$clubId]=$true
                $clubName=$teamNames["$y|$clubId"]
                if (!$clubName) { $clubName=$clubId }
                foreach ($digit in $map[$clubId]) {
                    $pairKey="$clubId|$digit|$clubName"
                    $run=$prior[$pairKey]
                    if (!$run -or $run.Last -lt ($y-1)) {
                        $run=@{Team=$clubId;Name=$clubName;Number=[string]$digit;First=$y;Last=$y;Mixed=$false}
                        [void]$runs.Add($run)
                        $prior[$pairKey]=$run
                    }
                    $run.Last=$y
                    if ($map[$clubId].Count -gt 1) { $run.Mixed=$true }
                }
            }
        }
        if ($runs.Count) {
            $diam=[int]($fontPixels*4.2)
            $captionLabel=New-Object Windows.Forms.Label
            $captionLabel.Font=$bioLabelFont
            $captionLabel.AutoSize=$false
            $captionLabel.Text='UNIFORM HISTORY'
            $captionLabel.AccessibleName='Uniform history by club and season'
            $captionLabel.TextAlign='MiddleLeft'
            $captionLabel.ForeColor=$script:theme19.NumberInk
            $captionLabel.Width=$captionLabel.PreferredWidth+10
            $captionLabel.Height=[int]($diam*1.34)
            $captionLabel.Margin=[Windows.Forms.Padding]::new(10,2,6,2)
            $numberHistory.Controls.Add($captionLabel)
            foreach ($run in $runs) {
                $palette=$badgeColors[$run.Team]
                if (!$palette) { $palette='183750A9BDCB' }
                $striped=$run.Team -in 'NYA','CHN','NYN','PHI','COL','CHA'
                $tile=[CareerNumberBadge]::new($run.Team,$run.Number,$palette,$striped,$diam)
                $years=[string]$run.First
                if ($run.Last -gt $run.First) { $years+="–$($run.Last)" }
                $tip="$($run.Name) · #$($run.Number)"+[Environment]::NewLine+$years
                if ($run.Mixed) { $tip+=[Environment]::NewLine+'Multiple numbers in one season. Order unknown.' }
                $tile.Years203=$years
                $tile.ForeColor=$script:theme19.NumberInk
                $tile.AccessibleName=$tip
                $seasonTips.SetToolTip($tile,$tip)
                $tile.Margin=[Windows.Forms.Padding]::new(4,2,8,2)
                $numberHistory.Controls.Add($tile)
            }
            $period14=[Windows.Forms.Label]::new()
            $period14.Text=if ($scope.Checked) { "Through $through" } else { 'Full career' }
            $period14.Font=$facts.Font
            $period14.ForeColor=$script:theme19.NumberInk
            $period14.TextAlign='MiddleRight'
            $period14.Height=$captionLabel.Height
            $period14.Width=$period14.PreferredWidth+8
            $period14.Margin=[Windows.Forms.Padding]::new(8,2,10,2)
            $numberHistory.Controls.Add($period14)
            $numberHistory.Visible=$true
        }
        $numberHistory.Tag=$token
    } catch {
        $numberHistory.Visible=$false
        Write-Warning ("Uniform history unavailable - "+$_.Exception.Message)
    } finally { $numberHistory.ResumeLayout() }
}
$honors.Dock='None'
$historyBand207.Controls.Add($honors)


$storyLine = New-Object Windows.Forms.Label
$storyLine.Dock = 'Top'
$storyLine.BackColor = $script:theme19.Canvas
$storyLine.ForeColor = $script:theme19.Story
$storyLine.Font = $uiFont
$storyLine.Padding = [Windows.Forms.Padding]::new(10,4,10,4)
$storyLine.AutoEllipsis = $false
$storyLine.UseMnemonic = $false
$storyLine.Visible = $false

$seasonHighlight=New-Object Windows.Forms.Label
$seasonHighlight.Dock='Top'
$seasonHighlight.Padding=[Windows.Forms.Padding]::new(10,5,10,5)
$seasonHighlight.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.05),'Bold','Pixel')
$seasonHighlight.BackColor=$script:theme19.Highlight
$seasonHighlight.ForeColor=$script:theme19.HighlightInk
$seasonHighlight.UseMnemonic=$false
$seasonHighlight.Visible=$false
$highlightCaption=[InfoTitle202]::new()
$seasonHonor=New-Object Windows.Forms.Label
$seasonHonor.Font=$facts.Font
$highlightCaption.Font=$uiFont
$highlightCaption.BackColor=$seasonHighlight.BackColor
$seasonHonor.Visible=$false
$highlightCaption.Visible=$false
$storyLine.Font=$facts.Font
$storyNav222=[Windows.Forms.Label]::new()
$storyNav222.Font=[Drawing.Font]::new($facts.Font,[Drawing.FontStyle]::Bold)
$storyNav222.ForeColor=$script:theme19.BlueInk
$storyNav222.BackColor=$script:theme19.Canvas
$storyNav222.Cursor=[Windows.Forms.Cursors]::Hand
$storyNav222.Visible=$false
$featured221=[Windows.Forms.Label]::new()
$featured221.Font=[Drawing.Font]::new($facts.Font.FontFamily,[single]($facts.Font.Size*1.08),[Drawing.FontStyle]::Bold,$facts.Font.Unit)
$featured221.BackColor=$script:theme19.Canvas
$featured221.ForeColor=$script:theme19.Text
$featured221.Visible=$false
$bioLabelFont=[Drawing.Font]::new($facts.Font,[Drawing.FontStyle]::Bold)
function New-VitalRow {
    $row=New-Object Windows.Forms.FlowLayoutPanel
    $row.WrapContents=$true
    $row.Padding=[Windows.Forms.Padding]::new(10,2,6,2)
    $row.Visible=$false
    return $row
}
$physicalRow=New-VitalRow
$datesRow=New-VitalRow
$collegeRow=New-VitalRow
$collegeCaption=New-Object Windows.Forms.Label
$collegeCaption.Text='College to MLB'
$collegeCaption.Font=$bioLabelFont
$collegeDescription=New-Object Windows.Forms.Label
$collegeDescription.Font=$facts.Font
foreach ($collegePart in @($collegeCaption,$collegeDescription)) {
    $collegePart.AutoSize=$true
    $collegePart.UseMnemonic=$false
    $collegePart.Margin=[Windows.Forms.Padding]::new(0,0,4,0)
    $collegeRow.Controls.Add($collegePart)
}
$seasonHonor.Font=$bioLabelFont
function Add-Vital($row,$caption,$value) {
    $pair=New-Object Windows.Forms.FlowLayoutPanel
    $pair.AutoSize=$true
    $pair.AutoSizeMode='GrowAndShrink'
    $pair.WrapContents=$false
    $pair.Margin=[Windows.Forms.Padding]::new(0,0,14,0)
    foreach ($word in @($caption,$value)) {
        $label=New-Object Windows.Forms.Label
        $label.AutoSize=$true
        $label.UseMnemonic=$false
        $label.Font=if ($word -eq $caption) { $bioLabelFont } else { $facts.Font }
        $label.Margin=[Windows.Forms.Padding]::new(0,0,4,0)
        $label.Text=$word
        $pair.Controls.Add($label)
    }
    $row.Controls.Add($pair)
}
function Format-BioDate($value) {
    if ($value -match '\d{4}-\d{2}-\d{2}') {
        $raw=$Matches[0]
        try { return $value.Replace($raw,[datetime]::ParseExact($raw,'yyyy-MM-dd',[cultureinfo]::InvariantCulture).ToString('MMM d, yyyy',[cultureinfo]::InvariantCulture)) } catch {}
    }
    return $value
}
$bioArchive=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/bio-notes.zip')
$summaryArchive=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/rank-summaries.zip')
$warLine=New-Object Windows.Forms.Label
$warLine.Font=$bioLabelFont
$warLine.BackColor=$script:theme19.History
$warLine.ForeColor=$script:theme19.HistoryInk
$warLine.Visible=$false
$leagueSummary=New-Object Windows.Forms.Label
$leagueSummary.Font=$facts.Font
$leagueSummary.BackColor=$seasonHighlight.BackColor
$leagueSummary.Visible=$false
# Stories describe actual seasons, independently of replay mode and career scope.
$script:storyBook220=$null
try { $script:storyBook220=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/season-stories.zip') }
catch { Write-Warning 'Season stories unavailable. Using the original profile.' }
function Get-SeasonStory220($book,$parser,[string]$entryName,[int]$seasonYear) {
    if (!$book -or !$entryName) { return }
    try {
        if ($script:storyKey220 -cne $entryName -or $script:storySource220 -ne $book) {
            $entry=$book.GetEntry($entryName)
            if (!$entry) { return }
            $input220=[IO.StreamReader]::new($entry.Open(),[Text.Encoding]::UTF8)
            try { $storyMap=$parser.DeserializeObject($input220.ReadToEnd()) }
            finally { $input220.Dispose() }
            $script:storyMap220=$storyMap
            $script:storyKey220=$entryName
            $script:storySource220=$book
        }
        $seasonKey=[string]$seasonYear
        if ($script:storyMap220.ContainsKey($seasonKey)) {
            foreach ($line220 in $script:storyMap220[$seasonKey]) {
                if ($line220 -is [string] -and $line220.Trim()) { $line220 }
            }
        }
    } catch { return }
}
$highlightArchive=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/season-highlights.zip')


$bioArea=New-Object Windows.Forms.Panel
$bioArea.Dock='Top'
$bioArea.Height=0
foreach ($part in @($highlightCaption,$seasonHighlight,$leagueSummary,$warLine,$summary,$facts,$storyNav222,$featured221,$storyLine)) {
    $part.Dock='None'
    $part.TextAlign='TopLeft'
    $part.AutoEllipsis=$false
    $part.UseMnemonic=$false
    $part.Padding=[Windows.Forms.Padding]::new(10,2,8,2)
    $bioArea.Controls.Add($part)
}
$bioArea.Controls.Add($physicalRow)
$bioArea.Controls.Add($datesRow)
$bioArea.Controls.Add($collegeRow)
$storyLine.Padding=[Windows.Forms.Padding]::new(10,5,8,4)
# Keep season and career awards in one wrapping band.
$seasonHonor.AutoSize=$true
$seasonHonor.UseMnemonic=$false
$seasonHonor.Padding=[Windows.Forms.Padding]::new(8,5,8,5)
$seasonHonor.Margin=[Windows.Forms.Padding]::new(2,3,2,3)
$seasonHonor.Anchor='Left'
$more14=[Windows.Forms.Button]::new()
$more14.AutoSize=$true
$more14.AutoSizeMode='GrowAndShrink'
$more14.FlatStyle='Flat'
$more14.FlatAppearance.BorderSize=0
$more14.UseVisualStyleBackColor=$false
$more14.Font=$bioLabelFont
$more14.Anchor='Left'
$more14.Cursor=[Windows.Forms.Cursors]::Hand
$more14.Margin=[Windows.Forms.Padding]::new(0,2,10,2)
$more14.Visible=$false
$honors.Controls.Add($seasonHonor)
$honors.Controls.Add($more14)
$honors.Controls.SetChildIndex($seasonHonor,0)
$honors.Controls.SetChildIndex($more14,1)
$awardPeriod.Anchor='Left'
$awardPeriod.Margin=[Windows.Forms.Padding]::new(7,3,5,3)
$awardPeriod.Padding=[Windows.Forms.Padding]::new(5,0,0,0)
$awardPeriod.Add_Paint({
    param($label217,$paint217)
    if ($seasonHonor.Visible) {
        $pen217=[Drawing.Pen]::new([Drawing.Color]::FromArgb(85,$label217.ForeColor))
        try { $paint217.Graphics.DrawLine($pen217,0,2,0,($label217.Height-3)) } finally { $pen217.Dispose() }
    }
})
$script:expanded14=$false
function Show-SeasonAwards14 {
    $info14=$seasonHonor.Tag
    if (!$info14) { $seasonHonor.Visible=$false; $more14.Visible=$false; return }
    $seasonHonor.Text=if ($script:expanded14) { $info14.Full } else { $info14.Short }
    $seasonHonor.Visible=$true
    $more14.Visible=($info14.Extra -gt 0)
    $more14.Text=if ($script:expanded14) { 'Show less' } else { "+$($info14.Extra) more ›" }
    $more14.AccessibleName=if ($script:expanded14) { 'Collapse season honors' } else { 'Show all season honors' }
}
$more14.Add_Click({
    $script:expanded14=!$script:expanded14
    Show-SeasonAwards14
    Resize-CardHeader
    $form.PerformLayout()
    Set-GridPins
})
# Keep live labels in bioArea so visibility and tooltips survive layout changes.
$plates110=@()
foreach ($kind110 in 'Season snapshot','Player profile','Career value') {
    $plate110=[InfoSurface202]::new()
    $plate110.AccessibleName=$kind110
    $plate110.Visible=$false
    $bioArea.Controls.Add($plate110)
    $plate110.SendToBack()
    $plates110+=$plate110
}
$profileTitle110=[InfoTitle202]::new()
$valueTitle110=[InfoTitle202]::new()
$profileTitle110.Text='PLAYER PROFILE'
$valueFont110=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.83),[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
foreach ($title110 in @($profileTitle110,$valueTitle110)) {
    $title110.Font=$bioLabelFont
    $title110.Padding=[Windows.Forms.Padding]::new(10,2,8,6)
    $title110.Visible=$false
    $bioArea.Controls.Add($title110)
    $title110.BringToFront()
}
$highlightCaption.Padding=$profileTitle110.Padding
$numberHistory.Padding=[Windows.Forms.Padding]::new(4,3,4,3)
$honors.Padding=[Windows.Forms.Padding]::new(6,4,6,4)
# Reuse the same controls across player changes and live refreshes.
$metricFont13=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*3.08),'Bold','Pixel')
$metricPools13=@{}
foreach ($kind13 in 'season','career') {
    $pool13=@()
    for ($i13=0;$i13 -lt 9;$i13++) {
        $item13=[InfoMetric202]::new()
        $item13.Visible=$false
        $item13.UseMnemonic=$false
        $item13.TextAlign='MiddleCenter'
        $bioArea.Controls.Add($item13)
        $item13.BringToFront()
        $pool13+=$item13
    }
    $metricPools13[$kind13]=$pool13
}
$highlightCaption.Font=$bioLabelFont
$panelTitle17=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.55),'Bold','Pixel')
foreach ($heading17 in @($highlightCaption,$profileTitle110,$valueTitle110)) {
    $heading17.Padding=[Windows.Forms.Padding]::new(20,1,8,7)
    $heading17.Font=$panelTitle17
}
$seasonHighlight.Padding=[Windows.Forms.Padding]::new(10,3,10,2)
$physicalRow.Padding=[Windows.Forms.Padding]::new(10,2,10,1)
$datesRow.Padding=$physicalRow.Padding
$featured221.Padding=[Windows.Forms.Padding]::new(10,5,10,3)
$storyLine.Padding=[Windows.Forms.Padding]::new(10,3,10,2)
$script:profileOpen206=$false
function Get-StoryPosition222([int]$position,[int]$step,[int]$count) {
    if ($count -lt 2) { return 0 }
    return (($position + $step + $count) % $count)
}
function Format-Story222($context) {
    if (!$context -or !$context.Lines.Count) { return '' }
    if ($context.Lines.Count -eq 1) { return ('{0}  ·  {1}' -f $context.Year,$context.Lines[0]) }
    return ('{0}  ·  Story {1} of {2}  ·  Click for next story ›' -f $context.Year,($context.Position+1),$context.Lines.Count)
}
function Show-Story222($caption222) {
    $ctx222=$featured221.Tag
    $multi222=$ctx222 -and $ctx222.Lines.Count -gt 1
    $storyNav222.Text=if ($multi222) { $caption222 } else { '' }
    $storyNav222.Visible=[bool]$multi222
    $featured221.Text=if ($multi222) { $ctx222.Lines[$ctx222.Position] } else { [string]$caption222 }
    $featured221.Visible=[bool]$featured221.Text
}
function Move-Story222([int]$step) {
    $context=$featured221.Tag
    if (!$featured221.Visible -or !$context -or $context.Lines.Count -lt 2) { return }
    $context.Position=Get-StoryPosition222 $context.Position $step $context.Lines.Count
    $profileTitle110.Tag.Featured=Format-Story222 $context
    Show-Story222 $profileTitle110.Tag.Featured
    Resize-CardHeader
    $form.PerformLayout()
    if ($script:gridReady) { Set-GridPins }
}
$storyClick222={
    param($sender222,$event222)
    if ($event222.Button -eq 'Left') { Move-Story222 1 }
    elseif ($event222.Button -eq 'Right') { Move-Story222 -1 }
}
$featured221.Add_MouseClick($storyClick222)
$storyNav222.Add_MouseClick($storyClick222)
function Show-Profile206 {
    $data206=$profileTitle110.Tag
    if (!$data206) { return }
    Show-Story222 $data206.Featured
    $storyLine.Text=if ($script:profileOpen206) { $data206.All } elseif ($data206.Featured) { '' } else { $data206.First }
    $storyLine.Visible=[bool]$storyLine.Text
    $collegeRow.Visible=($data206.School -and ($script:profileOpen206 -or (!$data206.Featured -and !$data206.First)))
}
$profileTitle110.Add_Click({
    if (!$profileTitle110.Tag -or !$profileTitle110.Tag.More) { return }
    $script:profileOpen206=!$script:profileOpen206
    Show-Profile206
    Resize-CardHeader
    $form.PerformLayout()
    if ($script:gridReady) { Set-GridPins }
})
function Place-CardMetrics13($source13,$left13,$top13,$width13) {
    $items13=@()
    $isWar13=$source13 -eq $warLine
    if ($isWar13) {
        $cells13=$metricPools13['career']
        $tooltip13=$seasonTips.GetToolTip($warLine)
        $raw13=([string]$warLine.Tag) -replace '^(Career through \d{4}|Full career)\s+',''
        foreach ($piece13 in ($raw13 -split '\s+·\s+')) {
            if ($piece13 -match '^(Pitching bWAR|bWAR|dWAR) ([-+0-9.]+\*?)$') {
                $items13+=@{Number=$Matches[2];Title=$Matches[1];Detail=''}
            } elseif ($piece13 -match '^Best( recorded)? ([bd]WAR) ([-+0-9.]+) \((.+)\)$') {
                $peak13=if ($Matches[1]) { 'Recorded peak' } else { 'Peak '+$Matches[2] }
                $items13+=@{Number=$Matches[3];Title=$peak13;Detail=$Matches[4]}
            } else { return 0 }
        }
    } else {
        $cells13=$metricPools13['season']
        $tooltip13=$leagueSummary.Text
        $names13=@{H='Hits';'2B'='Doubles';'3B'='Triples';TB='Total bases';HR='Home runs';SO='Strikeouts';W='Wins';IP='Innings';G='Games';SB='Steals';BB='Walks';SV='Saves';AB='At-bats';R='Runs';SHO='Shutouts';CG='Complete games'}
        foreach ($piece13 in $leagueSummary.Tag) {
            if ($piece13 -match '^(.+?) ([^ ]+) \(([^()]+)\)$') {
                $title13=$Matches[2]
                if ($names13.ContainsKey($title13)) { $title13=$names13[$title13] }
                $items13+=@{Number=$Matches[3];Title=$title13;Detail=$Matches[1]}
            } else { return 0 }
        }
    }
    if (!$items13.Count -or $items13.Count -gt 3) { return 0 }
    $step13=[int][Math]::Floor(($width13-24)/$items13.Count)
    $fonts13=@($metricFont13,$bioLabelFont,$facts.Font)
    $heights13=@(0,0,0)
    for ($col13=0;$col13 -lt $items13.Count;$col13++) {
        $entry13=$items13[$col13]
        $lines13=@($entry13.Number,$entry13.Title,$entry13.Detail)
        for ($row13=0;$row13 -lt 3;$row13++) {
            $cell13=$cells13[3*$col13+$row13]
            $cell13.Font=$fonts13[$row13]
            $cell13.Text=$lines13[$row13]
            if (!$cell13.Text) { continue }
            if ($row13 -eq 0 -and $cell13.PreferredWidth -gt $step13) { return 0 }
            $need13=$cell13.GetPreferredSize([Drawing.Size]::new($step13,0)).Height
            $heights13[$row13]=[Math]::Max([int]$heights13[$row13],[int]$need13)
        }
    }
    $y13=$top13
    for ($row13=0;$row13 -lt 3;$row13++) {
        for ($col13=0;$col13 -lt $items13.Count;$col13++) {
            $cell13=$cells13[3*$col13+$row13]
            if (!$cell13.Text) { continue }
            $cell13.Divider=($col13 -gt 0)
            $cell13.BackColor=$source13.BackColor
            $cell13.ForeColor=if ($row13 -eq 0 -and !$isWar13) { $seasonHighlight.ForeColor } else { $source13.ForeColor }
            if (!$isWar13 -and $row13 -eq 2 -and $cell13.Text -match ' (?:#1|T-1)$') {
                $cell13.BackColor=Mix-Club191 $source13.BackColor ([Drawing.Color]::FromArgb(245,185,44)) 0.22
                $cell13.ForeColor=$script:theme19.Text
            }
            $cell13.SetBounds(($left13+12+$col13*$step13),$y13,$step13,($heights13[$row13]+1))
            $seasonTips.SetToolTip($cell13,$tooltip13)
            $cell13.Visible=$true
        }
        $y13+=$heights13[$row13]+1
    }
    $source13.SetBounds(0,0,0,0)
    return ($y13-$top13+1)
}
$headerText.Controls.Add($bioArea)
$headerText.Controls.Add($identityBar)
$nameBand = New-Object Windows.Forms.Panel
$nameBand.Dock = 'Top'
$numberLabel = New-Object Windows.Forms.Panel
$numberLabel.Dock = 'Left'
$positionBadge = New-Object Windows.Forms.Label
$positionBadge.Dock = 'Right'
$positionBadge.TextAlign = 'MiddleCenter'
$positionBadge.Font = [Drawing.Font]::new('Segoe UI',[single]($fontPixels * 1.75),'Bold','Pixel')
$positionBadge.Visible = $false
$numberLabel.Add_Paint({
    param($sender,$e)
    if (!$sender.Tag) { return }
    $g = $e.Graphics
    $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $diameter = [int]([Math]::Min($sender.Width,$sender.Height) * 0.81)
    if ($diameter -lt 8) { return }
    $top = [int](($sender.Height-$diameter)/2)
    $rect = [Drawing.Rectangle]::new([int](($sender.Width-$diameter)/2),$top,$diameter,$diameter)
    $fill = $script:jerseyFill
    $brush = [Drawing.SolidBrush]::new($fill)
    $digits = [Drawing.Drawing2D.GraphicsPath]::new()
    $transform = [Drawing.Drawing2D.Matrix]::new()
    $ink = [Drawing.SolidBrush]::new($sender.ForeColor)
    try {
        $g.FillEllipse($brush,$rect)
        [ClubBanner20]::Ring($g,$rect,$status.ForeColor)
        $digits.AddString([string]$sender.Tag,$sender.Font.FontFamily,[int][Drawing.FontStyle]::Bold,[single]100,[Drawing.PointF]::Empty,[Drawing.StringFormat]::GenericDefault)
        $bounds = $digits.GetBounds()
        if ($bounds.Width -le 0 -or $bounds.Height -le 0) { return }
        # Keep the entire ink rectangle inside 82 percent of the badge radius.
        $diagonal = [Math]::Sqrt($bounds.Width*$bounds.Width + $bounds.Height*$bounds.Height)
        $scale = [single][Math]::Min(0.82*$diameter/$diagonal,0.54*$diameter/$bounds.Height)
        $transform.Translate([single]($rect.X+$diameter/2),[single]($rect.Y+$diameter/2))
        $transform.Scale($scale,$scale)
        $transform.Translate([single](-$bounds.X-$bounds.Width/2),[single](-$bounds.Y-$bounds.Height/2))
        $digits.Transform($transform)
        $g.FillPath($ink,$digits)
    } finally {
        $ink.Dispose()
        $transform.Dispose()
        $digits.Dispose()
        $brush.Dispose()
    }
})
$numberLabel.Font = [Drawing.Font]::new('Segoe UI',[single]($fontPixels * 2.8),'Bold','Pixel')
$nameBand.Controls.Add($status)
$status.Dock = 'Fill'
$nameBand.Controls.Add($positionBadge)
$nameBand.Controls.Add($numberLabel)
$headerText.Controls.Add($nameBand)
$nameBand.Height = [int]($numberLabel.Font.Height * 1.32) + 8
$seasonAwards=New-Object Windows.Forms.FlowLayoutPanel
$seasonAwards.WrapContents=$false
$seasonAwards.AutoScroll=$true
$seasonAwards.Visible=$false
# Draw once at high resolution so both sizes use the same gold artwork.
$grid.Add_CellPainting({
    param($sender,$e)
    if ($e.RowIndex -lt 0 -or $e.ColumnIndex -lt 0) { return }
    $cell=$sender.Rows[$e.RowIndex].Cells[$e.ColumnIndex]
    if ($cell.Tag -ne 'WorldSeriesChampion') { return }
    $e.Paint($e.ClipBounds,$e.PaintParts)
    $bounds=$e.CellBounds
    $side=[Math]::Min($e.CellStyle.Padding.Right-2,$bounds.Height-4)
    $textBounds=$cell.ContentBounds
    $x=$bounds.Left+$textBounds.Right+2
    $y=$bounds.Top+[int](($bounds.Height-$side)/2)
    if ($side -gt 0) { $e.Graphics.DrawImage($champCup,[Drawing.Rectangle]::new($x,$y,$side,$side)) }
    $e.Handled=$true
})
$seasonIcons=[ordered]@{}
$cardHints=[CardHints]::new($grid,$fontPixels)
$seasonTips=$cardHints.Tips
$seasonTips.SetToolTip($storyNav222,'Click or press F6 for the next story. Right-click or press Shift+F6 to go back.')
foreach ($tabKey in $buttons.Keys) {
    $seasonTips.SetToolTip($buttons[$tabKey],"Open $($buttons[$tabKey].Text)")
}
$script:navDriver=[CareerNavigation]::new($grid)
$script:zoomLevels=@(80,90,100,110,125,150)
$script:zoomIndex=2
$script:zoomFile=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'APC Career Card\grid-size.txt'
try {
    $savedZoom=[int][IO.File]::ReadAllText($script:zoomFile)
    if ($savedZoom -in $script:zoomLevels) { $script:zoomIndex=[array]::IndexOf($script:zoomLevels,$savedZoom) }
} catch {}
$script:zoomFonts=@{}
$script:gridReady=$false
function Set-GridPins {
    if (!$script:gridReady -or !$grid.Columns.Count -or $grid.ClientSize.Width -lt 10) { return }
    $cols=@($grid.Columns | Where-Object Visible | Sort-Object DisplayIndex)
    $maxPin=[int]($grid.ClientSize.Width*0.55)
    if ($script:mode -in 'milestones','honors','award voting' -and !$script:measuring230) {
        $script:measuring230=$true
        try {
            foreach ($detail230 in $cols) {
                if ($detail230.AutoSizeMode -eq 'Fill') {
                    $detail230.MinimumWidth=8*$script:statBodyFont.Height
                    if ($detail230.Tag -ne $detail230.Width) {
                        $detail230.Tag=$detail230.Width
                        $grid.AutoResizeRows()
                    }
                }
            }
        } finally { $script:measuring230=$false }
    }
    $pinCount=0
    foreach ($col in $cols) {
        if ($col.Name -notin 'Date','Season','Age','Team','Opp','Lg','Round','bWAR','Years','Seasons' -or $col.Width -gt $maxPin) { break }
        $maxPin-=$col.Width
        $pinCount++
    }
    for ($n=$cols.Count-1;$n -ge $pinCount;$n--) {
        if ($cols[$n].Frozen) { $cols[$n].Frozen=$false }
    }
    for ($n=0;$n -lt $pinCount;$n++) {
        if (!$cols[$n].Frozen) { $cols[$n].Frozen=$true }
    }
}
function Set-GridZoom([int]$idx,[bool]$save) {
    $script:zoomIndex=[Math]::Max(0,[Math]::Min(5,$idx))
    $pct=$script:zoomLevels[$script:zoomIndex]
    if (!$script:zoomFonts.ContainsKey($pct)) {
        $pixels=[single]($fontPixels*$pct/100)
        $script:zoomFonts[$pct]=@([Drawing.Font]::new('Arial',$pixels,'Regular','Pixel'),[Drawing.Font]::new('Arial',$pixels,'Bold','Pixel'))
    }
    $script:statBodyFont=$script:zoomFonts[$pct][0]
    $script:statBoldFont=$script:zoomFonts[$pct][1]
    if ($txPanel.Visible) { Show-Timeline210 }
    $sizeReadout.Text="$pct%"
    $sizeReadout.AccessibleName="Table text $pct percent. Reset to 100 percent (Ctrl + 0)."
    $minusSize.Enabled=$idx -gt 0
    $plusSize.Enabled=$idx -lt 5
    $oldTop=$grid.FirstDisplayedScrollingRowIndex
    $grid.Font=$script:statBodyFont
    $grid.DefaultCellStyle.Font=$script:statBodyFont
    $grid.ColumnHeadersDefaultCellStyle.Font=$script:statBoldFont
    $grid.RowTemplate.Height=$script:statBodyFont.Height+8
    foreach ($col in $grid.Columns) { $col.HeaderCell.Style.Font=$script:statBoldFont }
    foreach ($line in $grid.Rows) {
        if ($line.HasDefaultCellStyle -and $line.DefaultCellStyle.Font) { $line.DefaultCellStyle.Font=$script:statBoldFont }
        foreach ($cell in $line.Cells) {
            if (!$cell.HasStyle) { continue }
            if ($cell.Style.Font) { $cell.Style.Font=$script:statBoldFont }
            if ($cell.Tag -eq 'WorldSeriesChampion') { $cell.Style.Padding=[Windows.Forms.Padding]::new(4,4,($script:statBodyFont.Height+4),4) }
        }
    }
    if ($grid.Columns.Count) {
        $grid.AutoResizeColumns()
        $grid.AutoResizeRows()
        Set-GridPins
        if ($oldTop -ge 0) { $script:navDriver.DownTo($oldTop) }
    }
    $grid.RefreshTools()
    if ($save) {
        try {
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($script:zoomFile))
            [IO.File]::WriteAllText($script:zoomFile,[string]$pct)
        } catch { $seasonTips.SetToolTip($sizeReadout,'Text size changed for this session only. Could not save preferences.') }
    }
}
$gridTools=New-Object Windows.Forms.FlowLayoutPanel
$gridTools.AutoSize=$true
$gridTools.AutoSizeMode='GrowAndShrink'
$gridTools.WrapContents=$false
$gridTools.Margin=[Windows.Forms.Padding]::new(8,2,0,0)
$gridTools.BackColor=$script:theme19.ToolBar
$gridTools.Font=$toolsFont16
function New-GridTool($caption,$hint,$handler) {
    $tool=New-Object Windows.Forms.Button
    $tool.AutoSize=$true
    $tool.Font=$toolsFont16
    $tool.AutoSizeMode='GrowAndShrink'
    $tool.FlatStyle='Flat'
    $tool.FlatAppearance.BorderSize=0
    $tool.ForeColor=$script:theme19.ToolInk
    $tool.Margin=[Windows.Forms.Padding]::new(1)
    $tool.Padding=[Windows.Forms.Padding]::new(7,5,7,5)
    $tool.Text=$caption
    $tool.AccessibleName=$hint
    $seasonTips.SetToolTip($tool,$hint)
    $tool.Add_Click($handler)
    $gridTools.Controls.Add($tool)
    return $tool
}
$prevStats=New-GridTool '◀ Prev' 'Previous columns  ·  Shift + wheel' { $script:navDriver.Page(-1) }
$nextStats=New-GridTool 'Next ▶' 'Next columns  ·  Shift + wheel' { $script:navDriver.Page(1) }
$minusSize=New-GridTool 'A−' 'Decrease table text size' { Set-GridZoom ($script:zoomIndex-1) $true }
$sizeReadout=New-GridTool '100%' 'Reset table text size to 100%' { Set-GridZoom 2 $true }
$plusSize=New-GridTool 'A+' 'Increase table text size' { Set-GridZoom ($script:zoomIndex+1) $true }
$script:modes208=@('Expanded','Balanced','Compact','Stats Focus')
$script:file208=Join-Path ([IO.Path]::GetDirectoryName($script:zoomFile)) 'display-density.txt'
$script:density208='Balanced'
$script:return208='Balanced'
try {
    $saved208=[IO.File]::ReadAllText($script:file208).Trim().Split([char]'|')
    if ($saved208[0] -cin $script:modes208) {
        $script:density208=$saved208[0]
        if ($saved208.Count -gt 1 -and $saved208[1] -cin @('Expanded','Balanced','Compact')) { $script:return208=$saved208[1] }
    }
} catch {}
$script:compactCard=($script:density208 -in @('Compact','Stats Focus'))
$script:focusCard=($script:density208 -eq 'Stats Focus')
$script:restoreWindow208=$false
$script:pinEnabled=$true
$script:collapsed209=$false
function Update-PinnedTotal {
    $chosen=$null
    if ($script:pinEnabled -and $script:gridReady -and $script:statView -and $script:statFooters.Count) {
        $chosen=$script:statFooters[$script:statFooters.Count-1]
        if ($script:mode -eq 'fielding') {
            $pool=@($script:statFooters | Where-Object { $_.Cells['Pos'].Value -ne 'OF' })
            if (!$pool.Count) { $pool=@($script:statFooters) }
            $high=-1.0
            foreach ($r in $pool) {
                $ip=0.0
                [void][double]::TryParse([string]$r.Cells['Inn'].Value,[Globalization.NumberStyles]::AllowDecimalPoint,[cultureinfo]::InvariantCulture,[ref]$ip)
                $weight=$ip*100000+[int]$r.Cells['G'].Value
                if ($r.Cells['dWAR'].Value) { $weight+=1e12 }
                if ($weight -gt $high) { $chosen=$r; $high=$weight }
            }
        }
    }
    $grid.PinTotal($chosen)
}
function Set-CardDisplay([bool]$compact) {
    $script:compactCard=$compact
    $hideArt209=$compact -or $script:collapsed209
    $toggle209.Text=if ($script:collapsed209) { 'Show details' } else { 'Hide details' }
    $toggle209.Enabled=!$script:focusCard
    $live.Visible=(!$script:focusCard -and $script:boardAvailable15)
    $numberHistory.Visible=(!$hideArt209 -and $null -ne $numberHistory.Tag -and $numberHistory.Controls.Count -gt 1)
    $compactButton.Text="$($script:density208) ▼" 
    $focusButton.Text=if ($script:focusCard) { 'Exit focus' } else { 'Stats Focus' }
    $focusButton.BackColor=if ($script:focusCard) { $script:theme19.Focus } else { $gridTools.BackColor }
    $header.SuspendLayout()
    try {
        $portrait.Visible=!$hideArt209 -and ($null -ne $portrait.Image)
        $logo.Visible=!$hideArt209 -and ($null -ne $logo.Image)
        $uniform.Visible=!$hideArt209 -and $showUniform.Checked -and ($null -ne $uniform.Image)
    } finally { $header.ResumeLayout($true) }
    if ($script:gridReady) {
        Resize-CardHeader
        $form.PerformLayout()
        Set-GridPins
        $grid.RefreshTools()
    }
}
function Set-Density208([string]$mode208) {
    if ($mode208 -notin $script:modes208 -or $mode208 -eq $script:density208) { return }
    $enter208=($mode208 -eq 'Stats Focus')
    $exit208=$script:focusCard
    if ($enter208) {
        $script:return208=$script:density208
        $script:priorState=$form.WindowState
        $script:priorBounds=if ($form.WindowState -eq 'Normal') { $form.Bounds } else { $form.RestoreBounds }
        $script:restoreWindow208=($form.WindowState -eq 'Normal')
    }
    $script:collapsed209=$false
    $script:density208=$mode208
    $script:focusCard=$enter208
    $script:compactCard=($mode208 -in @('Compact','Stats Focus'))
    if ($script:gridReady) {
        $script:profileOpen206=($mode208 -eq 'Expanded')
        $script:expanded14=($mode208 -eq 'Expanded')
        Show-Profile206
        Show-SeasonAwards14
    }
    if ($enter208) { $form.WindowState='Maximized' }
    elseif ($exit208 -and $script:restoreWindow208) {
        $form.WindowState='Normal'
        $form.Bounds=$script:priorBounds
        $script:restoreWindow208=$false
    }
    Set-CardDisplay $script:compactCard
    try {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($script:file208))
        [IO.File]::WriteAllText($script:file208,($mode208+'|'+$script:return208))
        $seasonTips.SetToolTip($compactButton,'Display density · saved for future sessions')
    } catch {
        $seasonTips.SetToolTip($compactButton,'Display density changed for this session only. Could not save preferences.')
    }
}
function Switch-StatsFocus {
    if ($script:focusCard) { Set-Density208 $script:return208 }
    else { Set-Density208 'Stats Focus' }
}
$compactButton=New-GridTool "$($script:density208) ▼" 'Display density · Expanded, Balanced, Compact or Stats Focus' {
    foreach ($item208 in $densityMenu208.Items) { $item208.Checked=($item208.Text -eq $script:density208) }
    Set-Popup271 $densityMenu208
    $densityMenu208.Show($compactButton,0,$compactButton.Height)
}
$focusButton=New-GridTool 'Stats Focus' 'Maximize the stats view. Escape restores the previous view.' { Switch-StatsFocus }
if ($script:focusCard) { $focusButton.Text='Exit focus' }
function Switch-Details209 {
    if ($script:focusCard -or !$script:gridReady) { return }
    $row209=$grid.FirstDisplayedScrollingRowIndex
    $script:collapsed209=!$script:collapsed209
    Set-CardDisplay $script:compactCard
    if ($row209 -ge 0 -and $grid.Visible) { $script:navDriver.DownTo($row209) }
}
$toggle209=New-GridTool 'Hide details' 'Show or hide player details temporarily (F4). Keep the replay scoreboard.' { Switch-Details209 }
$toggle209.Enabled=$false
$pinButton=New-GridTool 'Unpin totals' 'Toggle sticky career totals for long tables' {
    $script:pinEnabled=!$script:pinEnabled
    $pinButton.Text=if ($script:pinEnabled) { 'Unpin totals' } else { 'Pin totals' }
    Update-PinnedTotal
}
function New-InsightState242($selection,$items,$previous,$source) {
    $seen=@{}
    $lines=@(foreach ($item in $items) {
        if ($item.Text -and !$seen.ContainsKey($item.Text)) {
            $seen[$item.Text]=$true
            $item
        }
    })
    if (!$lines.Count) { return }
    $pos=0
    $manual=$false
    if ($previous -and $previous.Manual -and $previous.Selection -eq $selection) {
        $wanted=$previous.Lines[$previous.Position].Topic
        for ($i=0;$i -lt $lines.Count;$i++) {
            if ($lines[$i].Topic -eq $wanted) { $pos=$i; $manual=$true; break }
        }
    }
    return @{Selection=$selection;Lines=$lines;Position=$pos;Manual=$manual;Source=$source}
}
function Format-Insight242($state,[int]$step=0) {
    if (!$state) { return '' }
    $count=$state.Lines.Count
    if ($count -eq 1) { return $state.Lines[0].Text }
    if ($step) {
        $state.Position=($state.Position+$step+$count)%$count
        $state.Manual=$true
    }
    return ('Replay Insight {0} of {1} · Click for next insight ›   {2}' -f ($state.Position+1),$count,$state.Lines[$state.Position].Text)
}
function Show-Insight242([int]$step=0) {
    $state=$insightLine.Tag
    $insightLine.Text=Format-Insight242 $state $step
    $insightLine.Visible=[bool]$state
    $multi=$state -and $state.Lines.Count -gt 1
    $insightLine.Cursor=if ($multi) { [Windows.Forms.Cursors]::Hand } else { [Windows.Forms.Cursors]::Default }
    $tip=$insightLine.Text
    if ($multi) { $tip+=[Environment]::NewLine+'Click or F7 for next. Right-click or Shift+F7 for previous.' }
    if ($state) { $tip+=[Environment]::NewLine+$state.Source }
    $seasonTips.SetToolTip($insightLine,$tip)
}
$insightLine.Add_MouseClick({
    param($sender,$evt)
    if (!$sender.Tag -or $sender.Tag.Lines.Count -lt 2) { return }
    if ($evt.Button -eq 'Left') { Show-Insight242 1 }
    elseif ($evt.Button -eq 'Right') { Show-Insight242 -1 }
})

function Get-Key274([string]$key274,[bool]$ctrl274,[bool]$shift274,[bool]$alt274) {
    if ($alt274) { return }
    if (!$ctrl274) {
        if (!$shift274 -and $key274 -eq 'F1') { return 'Help' }
        return
    }
    if ($key274 -eq 'Oemplus' -or $key274 -eq 'Add') { return 'Larger' }
    if ($shift274) {
        if ($key274 -eq 'V') { return 'Views' }
        return
    }
    switch ($key274) {
        'Oemcomma' { return 'Settings' }
        'OemMinus' { return 'Smaller' }
        'Subtract' { return 'Smaller' }
        'D0' { return 'Reset' }
        'NumPad0' { return 'Reset' }
    }
}
function Get-PathLabel274([string]$path274) {
    if (!$path274) { return 'APC data folder · None selected' }
    if ($path274.Length -gt 38) { $path274=$path274.Substring(0,10)+'…'+$path274.Substring($path274.Length-25) }
    return 'APC · '+$path274.Replace('&','&&')
}
function Open-Menu274($button274,$menu274) {
    if (!$button274.Visible -or !$button274.Enabled) { return }
    $button274.PerformClick()
    if ($menu274.Visible) {
        foreach ($item274 in $menu274.Items) {
            if ($item274.Available -and $item274.Enabled -and $item274 -is [Windows.Forms.ToolStripMenuItem]) {
                $item274.Select()
                break
            }
        }
    }
}
function Show-Keys274 {
    $guide274=[Windows.Forms.Form]::new()
    try {
        $guide274.Text='Keyboard shortcuts'
        $guide274.StartPosition='CenterParent'
        $guide274.AutoScaleMode='None'
        $guide274.Font=Get-DialogFont271 Bio
        $area274=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $unit274=$guide274.Font.Height
        $guide274.ClientSize=[Drawing.Size]::new([int][Math]::Min(32.0*$unit274,0.88*$area274.Width),[int][Math]::Min(23.0*$unit274,0.78*$area274.Height))
        $guide274.Padding=[Windows.Forms.Padding]::new(12)
        $close274=[Windows.Forms.Button]::new()
        $close274.Text='Close'
        $close274.Dock='Bottom'
        $close274.Height=2*$unit274
        $close274.DialogResult='Cancel'
        $guide274.CancelButton=$close274
        $body274=[Windows.Forms.TextBox]::new()
        $body274.AccessibleName='Helper keyboard shortcuts and APC folder'
        $body274.ReadOnly=$true
        $body274.Multiline=$true
        $body274.ScrollBars='Vertical'
        $body274.Dock='Fill'
        $folder274=if ($script:apcRoot) { $script:apcRoot } else { 'None selected' }
        $body274.Lines=[string[]]@(
            'With the helper active','',
            'Ctrl + comma    Open Settings',
            'Ctrl + Shift + V    Open View Options',
            'F1    Show this guide',
            'Esc    Close a menu or leave Stats Focus','',
            'Table text',
            'Ctrl + plus or equals    Increase',
            'Ctrl + minus    Decrease',
            'Ctrl + 0    Reset to 100%','',
            'Player card',
            'F4    Hide or show player details',
            'F6    Next historical story',
            'F7    Next replay insight',
            'Shift + F6 or F7    Previous story or insight','',
            'APC data folder',$folder274)
        $body274.Select(0,0)
        $guide274.Controls.Add($body274)
        $guide274.Controls.Add($close274)
        Set-Dialog19 $guide274
        $guide274.ActiveControl=$body274
        [void]$guide274.ShowDialog($form)
    } finally { $guide274.Dispose() }
}
$form.KeyPreview=$true
$form.Add_KeyDown({
    param($sender,$e)
    $action274=Get-Key274 ([string]$e.KeyCode) $e.Control $e.Shift $e.Alt
    if ($action274) {
        $e.SuppressKeyPress=$true
        switch ($action274) {
            'Help' { Show-Keys274 }
            'Larger' { if ($script:zoomIndex -lt 5) { Set-GridZoom ($script:zoomIndex+1) $true } }
            'Smaller' { if ($script:zoomIndex -gt 0) { Set-GridZoom ($script:zoomIndex-1) $true } }
            'Reset' { Set-GridZoom 2 $true }
            'Settings' { Open-Menu274 $settings19 $apcMenu }
            'Views' { Open-Menu274 $viewButton16 $viewMenu16 }
        }
        return
    }
    if ($e.KeyCode -eq 'F7' -and $insightLine.Visible -and $insightLine.Tag -and $insightLine.Tag.Lines.Count -gt 1 -and
        ($e.Modifiers -eq [Windows.Forms.Keys]::None -or $e.Modifiers -eq [Windows.Forms.Keys]::Shift)) {
        $e.SuppressKeyPress=$true
        if ($e.Shift) { Show-Insight242 -1 } else { Show-Insight242 1 }
        return
    }
    if ($e.KeyCode -eq 'F6' -and $featured221.Visible -and $featured221.Tag -and $featured221.Tag.Lines.Count -gt 1 -and
        ($e.Modifiers -eq [Windows.Forms.Keys]::None -or $e.Modifiers -eq [Windows.Forms.Keys]::Shift)) {
        $e.SuppressKeyPress=$true
        if ($e.Shift) { Move-Story222 -1 } else { Move-Story222 1 }
        return
    }
    if ($e.KeyCode -eq 'F4' -and $e.Modifiers -eq [Windows.Forms.Keys]::None -and $script:gridReady -and !$script:focusCard) {
        $e.SuppressKeyPress=$true
        Switch-Details209
        return
    }
    if ($script:focusCard -and $e.KeyCode -eq 'Escape') {
        $e.SuppressKeyPress=$true
        Switch-StatsFocus
    }
})
$nav.Controls.Add($gridTools)
# Wrap between navigation/zoom, display mode, scrolling and menu groups.
function New-ToolGroup16 {
    $group16=[Windows.Forms.FlowLayoutPanel]::new()
    $group16.AutoSize=$true
    $group16.AutoSizeMode='GrowAndShrink'
    $group16.WrapContents=$false
    $group16.Margin=[Windows.Forms.Padding]::new(8,2,0,2)
    $group16.BackColor=$script:theme19.ToolBar
    $group16.Font=$toolsFont16
    $nav.Controls.Add($group16)
    return $group16
}
$display16=New-ToolGroup16
foreach ($action16 in @($compactButton,$toggle209,$focusButton,$pinButton)) { $display16.Controls.Add($action16) }
$minusSize.Margin=[Windows.Forms.Padding]::new(4,1,1,1)
$rowTools=New-Object Windows.Forms.FlowLayoutPanel
$rowTools.AutoSize=$true
$rowTools.AutoSizeMode='GrowAndShrink'
$rowTools.WrapContents=$false
$rowTools.Margin=[Windows.Forms.Padding]::new(8,2,0,2)
$rowTools.BackColor=$gridTools.BackColor
$rowTools.Font=$gridTools.Font
$upPage=New-GridTool '▲' 'Page up' { $script:navDriver.DownTo($grid.FirstDisplayedScrollingRowIndex-[Math]::Max(1,$grid.PageRows()-1)) }
$rowTools.Controls.Add($upPage)
$rowSlide=New-Object Windows.Forms.TrackBar
$rowSlide.AccessibleName='Scroll through statistic rows'
$rowSlide.AutoSize=$false
$rowSlide.Size=[Drawing.Size]::new(132,28)
$rowSlide.Anchor='Left'
$rowSlide.Margin=[Windows.Forms.Padding]::new(0,2,0,2)
$rowSlide.TickStyle='None'
$rowSlide.BackColor=$rowTools.BackColor
$rowSlide.Enabled=$false
$seasonTips.SetToolTip($rowSlide,'Drag left for earlier rows or right for later rows')
$rowTools.Controls.Add($rowSlide)
$downPage=New-GridTool '▼' 'Page down' { $script:navDriver.DownTo($grid.FirstDisplayedScrollingRowIndex+[Math]::Max(1,$grid.PageRows()-1)) }
$rowTools.Controls.Add($downPage)
$nav.Controls.Add($rowTools)
# Opt-in batting columns. Always calculate from counts, including on career rows.
function Get-Weighted263($r263,$l263,$park263) {
    if (!$l263 -or $r263[2] -eq 'Total' -or $r263[0] -notmatch '^\d{4}$') { return }
    foreach ($i263 in 5,7,8,9,10,14,22,23,24,25) {
        if ([string]$r263[$i263] -notmatch '^\d+$') { return }
    }
    $u263=[double]$r263[14]-$r263[25]
    $s263=[double]$r263[7]-$r263[8]-$r263[9]-$r263[10]
    $den263=[double]$r263[5]+$u263+$r263[22]+$r263[24]
    if ($den263 -le 0 -or $s263 -lt 0 -or $u263 -lt 0 -or [double]$r263[7] -gt [double]$r263[5]) { return }
    $pa263=$den263+$r263[25]+$r263[23]
    $ev263=@($u263,$r263[22],$s263,$r263[8],$r263[9],$r263[10])
    $w263=0.0
    for ($i263=0; $i263 -lt 6; $i263++) {
        $w263+=[double]$l263['weights'][$i263]*$ev263[$i263]
    }
    $w263/=$den263
    $above263=($w263-[double]$l263['avg'])/[double]$l263['scale']*$pa263
    $base263=$pa263*[double]$l263['rpa']
    $fmt263=[cultureinfo]::InvariantCulture
    $result263=@{
        wOBA=$w263.ToString('.000',$fmt263)
        wRAA=$above263.ToString('0.0',$fmt263)
        wRC=($above263+$base263).ToString('0.0',$fmt263)
    }
    if ([string]$park263 -match '^[1-9]\d*$' -and $base263 -gt 0) {
        $result263['wRC+']=(200+100*$above263/$base263-[double]$park263).ToString('0',$fmt263)
    }
    return $result263
}

$script:batTips250=[ordered]@{
    'wOBA'='Estimated weighted on-base average. Gives extra credit for extra-base hits. Excludes intentional walks.'
    'wRAA'='Estimated weighted runs above average. Zero is the league average.'
    'wRC'='Estimated weighted runs created. Includes the league baseline for the same estimated plate appearances.'
    'wRC+'='Estimated weighted runs created plus. Adjusted for league and park. 100 is average. Higher is better.'
    'OPS+'='Estimated OPS+ adjusted for league and park. 100 is average. Higher is better. Historical team stints only.'
    'PA'='Plate appearances. Uses APC PA when available. Otherwise estimated as AB + BB + HBP + SH + SF, excluding interference.'
    'ISO'='Isolated power. Extra bases per at-bat (2B + 2 x 3B + 3 x HR) / AB.'
    'BABIP'='Batting average on balls in play. (H - HR) / (AB - SO - HR + SF).'
    'BB%'='Walks divided by plate appearances. Uses estimated PA when APC PA is unavailable.'
    'K%'='Strikeouts divided by plate appearances. Uses estimated PA when APC PA is unavailable.'
    'BB/K'='Walks per strikeout. BB / SO.'
    'XBH'='Extra-base hits. Doubles + triples + home runs.'
    'SB%'='Successful steals as a percentage of attempts. SB / (SB + CS).'
    'AB/HR'='At-bats per home run. AB / HR.'
    'XBH%'='Percentage of hits that went for extra bases. XBH / H.'
    'RC'='Basic Runs Created. (H + BB) x TB / (AB + BB).'
    'SecA'='Secondary average. (TB - H + BB + SB - CS) / AB.'
    'PowerSpd'='Power-speed number. 2 x HR x SB / (HR + SB).'
    'TA'='Total average. (TB + BB + HBP + SB) / (AB - H + CS + GIDP).'
}
function Get-BatMetrics250($source250) {
    $n=@{}
    foreach ($k in 'AB','H','2B','3B','HR','BB','SO','HBP','SH','SF','SB','CS','GIDP','PA') {
        if ([string]$source250[$k] -match '^\d+$') { $n[$k]=[double]$source250[$k] }
    }
    $out250=@{}
    $fmt=[Globalization.CultureInfo]::InvariantCulture
    $ab=$n.AB
    $hits=$n.H
    $hr=$n.HR
    $bb=$n.BB
    $so=$n.SO
    $sb=$n.SB
    $cs=$n.CS
    $pa=$n.PA
    if ($null -eq $pa -and $null -ne $ab -and $null -ne $bb -and $null -ne $n.HBP -and $null -ne $n.SH -and $null -ne $n.SF) {
        $pa=$ab+$bb+$n.HBP+$n.SH+$n.SF
    }
    if ($null -ne $pa) { $out250.PA=[int]$pa }
    if ($pa -gt 0 -and $null -ne $bb) { $out250.'BB%'=($bb/$pa).ToString('0.0%',$fmt) }
    if ($pa -gt 0 -and $null -ne $so) { $out250.'K%'=($so/$pa).ToString('0.0%',$fmt) }
    if ($so -gt 0 -and $null -ne $bb) { $out250.'BB/K'=($bb/$so).ToString('0.00',$fmt) }
    if ($hr -gt 0 -and $ab -gt 0) { $out250.'AB/HR'=($ab/$hr).ToString('0.0',$fmt) }
    if ($null -ne $sb -and $null -ne $cs -and ($sb+$cs) -gt 0) {
        $out250.'SB%'=($sb/($sb+$cs)).ToString('0.0%',$fmt)
    }
    if ($null -ne $hr -and $null -ne $sb -and ($hr+$sb) -gt 0) {
        $out250.PowerSpd=(2.0*$hr*$sb/($hr+$sb)).ToString('0.0',$fmt)
    }
    if ($null -eq $hits -or $null -eq $hr -or $hits -lt $hr -or $hits -gt $ab) { return $out250 }
    if ($null -ne $so -and $null -ne $n.SF) {
        $bip=$ab-$so-$hr+$n.SF
        if ($bip -gt 0 -and ($hits-$hr) -le $bip) { $out250.BABIP=(($hits-$hr)/$bip).ToString('.000',$fmt) }
    }
    if ($null -eq $n.'2B' -or $null -eq $n.'3B') { return $out250 }
    $xbh=$n.'2B'+$n.'3B'+$hr
    if ($xbh -gt $hits) { return $out250 }
    $extra=$xbh+$n.'3B'+2*$hr
    $tb=$hits+$extra
    $out250.XBH=[int]$xbh
    if ($hits -gt 0) { $out250.'XBH%'=($xbh/$hits).ToString('0.0%',$fmt) }
    if ($ab -gt 0) { $out250.ISO=($extra/$ab).ToString('.000',$fmt) }
    if ($null -eq $bb) { return $out250 }
    if (($ab+$bb) -gt 0) { $out250.RC=(($hits+$bb)*$tb/($ab+$bb)).ToString('0.0',$fmt) }
    if ($null -ne $sb -and $null -ne $cs) {
        if ($ab -gt 0) { $out250.SecA=(($extra+$bb+$sb-$cs)/$ab).ToString('.000',$fmt) }
        if ($null -ne $n.HBP -and $null -ne $n.GIDP) {
            $outs250=$ab-$hits+$cs+$n.GIDP
            if ($outs250 -gt 0) { $out250.TA=(($tb+$bb+$n.HBP+$sb)/$outs250).ToString('.000',$fmt) }
        }
    }
    return $out250
}
function Get-BatLayout250($preset,$original,$custom,$teamView) {
    if ($preset -eq 'Custom') { return $custom }
    if ($preset -ne 'Advanced') { return $original }
    $core='Season Age Team Lg Years Seasons bWAR G BA OBP SLG OPS ISO BB/K XBH SB%' -split ' '
    if (!$teamView) { $core+=@('OPS+','wOBA','PA','BABIP','BB%','K%') }
    return $core
}
function Set-Index262($target262,$base262) {
    if ($base262.Tag -is [int]) {
        $target262.Value=$base262.Tag
        $target262.ToolTipText=$base262.ToolTipText
    } else {
        $target262.Value=$null
        $target262.ToolTipText='Requires a historical team stint, complete rates and a park factor. ERA+ also requires a positive ERA.'
    }
}

function Add-BatMetrics250 {
    if ($grid.Columns.Contains('ISO')) { return }
    $inputs250=@('AB','H','2B','3B','HR','BB','SO','HBP','SH','SF','SB','CS','GIDP') | Where-Object { $grid.Columns.Contains($_) }
    foreach ($name250 in $script:batNames250) {
        [void]$grid.Columns.Add($name250,$name250)
        $col250=$grid.Columns[$name250]
        $col250.Visible=$false
        $col250.SortMode='Programmatic'
        $col250.HeaderCell.Style.Font=$script:statBoldFont
        $col250.ToolTipText=$script:batTips250[$name250]
        if ($name250 -in 'wOBA','wRAA','wRC','wRC+') {
            $col250.HeaderText=$name250+' est.'
        }
        if ($name250 -eq 'OPS+') {
            $col250.HeaderText='OPS+ est.'
            $col250.DisplayIndex=$grid.Columns['OPS'].DisplayIndex+1
            $grid.Columns['wOBA'].DisplayIndex=$col250.DisplayIndex+1
        }
    }
    foreach ($line250 in $grid.Rows) {
        $counts250=@{}
        foreach ($input250 in $inputs250) { $counts250[$input250]=$line250.Cells[$input250].Value }
        if ($null -ne $line250.Cells['AB'].Tag -and $line250.Cells['AB'].Tag -is [int]) {
            $counts250.PA=$line250.Cells['AB'].Tag
        }
        $values250=Get-BatMetrics250 $counts250
        foreach ($metric250 in $script:batNames250) {
            $cell250=$line250.Cells[$metric250]
            if ($metric250 -in 'wOBA','wRAA','wRC','wRC+') {
                $values263=$line250.Cells['Lg'].Tag
                if ($values263 -is [hashtable] -and $values263.ContainsKey($metric250)) {
                    $cell250.Value=$values263[$metric250]
                    $cell250.ToolTipText=$script:batTips250[$metric250]+[Environment]::NewLine+$values263.Note
                } else {
                    $cell250.ToolTipText='Requires a 1955–2025 AL or NL historical stint and complete batting counts. wRC+ also requires a park factor.'
                }
                continue
            }
            if ($metric250 -eq 'OPS+') {
                Set-Index262 $cell250 $line250.Cells['OPS']
                continue
            }
            $cell250.Value=$values250[$metric250]
            if ($null -eq $cell250.Value) { $cell250.ToolTipText='Unavailable because a required count is missing or the denominator is zero.' }
            elseif ($metric250 -eq 'PA') {
                $cell250.ToolTipText=if ($counts250.ContainsKey('PA')) { 'Plate appearances from the live APC card.' } else { 'Estimated PA from AB + BB + HBP + SH + SF. Interference is unavailable.' }
            }
        }
    }
}

$script:pitchTips251=[ordered]@{
    'ERA+'='Estimated ERA+ adjusted for league and park. 100 is average. Higher is better. Historical team stints only.'
    'K-BB%'='Strikeout rate minus walk rate. (SO - BB) / BF, calculated before rounding.'
    'HR%'='Home runs allowed per 100 batters faced. HR / BF.'
    'ERA-FIP'='Displayed ERA minus displayed FIP. A negative value means ERA was lower. Requires both figures.'
    'IP/GS'='Average innings per start, in decimal innings. Only shown when every appearance was a start.'
    'H%'='Hits allowed per 100 batters faced. H / BF uses all batters faced, unlike batting average against.'
    'HBP%'='Hit batters per 100 batters faced. HBP / BF.'
    'CG%'='Complete games as a percentage of games started. CG / GS.'
}
function Get-PitchMetrics251($source251) {
    $n=@{}
    foreach ($key in 'SO','BB','H','HR','HBP','BF','G','GS','CG') {
        if ([string]$source251[$key] -match '^\d+$') { $n[$key]=[double]$source251[$key] }
    }
    $result251=@{}
    $fmt=[Globalization.CultureInfo]::InvariantCulture
    if ($n.BF -gt 0) {
        foreach ($key in 'HR','H','HBP') {
            if ($n.ContainsKey($key) -and $n[$key] -le $n.BF) {
                $result251[$key+'%']=($n[$key]/$n.BF).ToString('0.0%',$fmt)
            }
        }
        if ($n.ContainsKey('SO') -and $n.ContainsKey('BB') -and ($n.SO+$n.BB) -le $n.BF) {
            $result251['K-BB%']=(($n.SO-$n.BB)/$n.BF).ToString('0.0%',$fmt)
        }
    }
    if ($n.GS -gt 0) {
        if ($n.ContainsKey('CG') -and $n.CG -le $n.GS) {
            $result251['CG%']=($n.CG/$n.GS).ToString('0.0%',$fmt)
        }
        if ($n.G -eq $n.GS) {
            $outs251=Get-ComparisonOuts $source251.IP
            if ($null -ne $outs251) { $result251['IP/GS']=($outs251/(3.0*$n.GS)).ToString('0.00',$fmt) }
        }
    }
    if ([string]$source251.ERA -match '^\d*\.?\d+$' -and [string]$source251.FIP -match '^-?\d*\.?\d+$') {
        $result251['ERA-FIP']=([decimal]$source251.ERA-[decimal]$source251.FIP).ToString('0.00',$fmt)
    }
    return $result251
}
function Get-PitchLayout251($preset,$original,$custom,$teamView=$false) {
    if ($preset -eq 'Custom') { return $custom }
    if ($preset -ne 'Advanced') { return $original }
    $core='Season Age Team Lg Years Seasons bWAR G GS IP ERA FIP WHIP BF K% BB% K-BB% HR% ERA-FIP IP/GS' -split ' '
    if (!$teamView) { $core+='ERA+' }
    return $core
}
function Add-PitchMetrics251 {
    $inputs251=@('G','GS','CG','IP','SO','BB','BF','H','HR','HBP','ERA','FIP') | Where-Object { $grid.Columns.Contains($_) }
    foreach ($name251 in $script:pitchNames251) {
        [void]$grid.Columns.Add($name251,$name251)
        $col251=$grid.Columns[$name251]
        $col251.Visible=$false
        $col251.SortMode='Programmatic'
        $col251.HeaderCell.Style.Font=$script:statBoldFont
        $col251.ToolTipText=$script:pitchTips251[$name251]
        if ($name251 -eq 'ERA+') {
            $col251.HeaderText='ERA+ est.'
            $col251.DisplayIndex=$grid.Columns['ERA'].DisplayIndex+1
        }
    }
    foreach ($line251 in $grid.Rows) {
        $counts251=@{}
        foreach ($field251 in $inputs251) { $counts251[$field251]=$line251.Cells[$field251].Value }
        $values251=Get-PitchMetrics251 $counts251
        foreach ($name251 in $script:pitchNames251) {
            $cell251=$line251.Cells[$name251]
            if ($name251 -eq 'ERA+') {
                Set-Index262 $cell251 $line251.Cells['ERA']
                continue
            }
            $cell251.Value=$values251[$name251]
            if ($null -eq $cell251.Value) {
                $cell251.ToolTipText=if ($name251 -eq 'IP/GS') { 'Requires innings and a start in every appearance. Relief innings cannot be separated.' }
                    elseif ($name251 -eq 'ERA-FIP') { 'ERA and FIP must both be available. APC replay rows lack FIP.' }
                    else { 'Missing counts or no qualifying opportunities.' }
            }
        }
    }
}

$script:fieldTips252=[ordered]@{
    'E/1K'='Errors per 1,000 chances. 1,000 x E / (PO + A + E). Lower is better.'
    'PO/9'='Putouts per nine defensive innings at this position.'
    'A/9'='Assists per nine defensive innings at this position.'
    'DP/9'='Double plays participated in per nine defensive innings at this position.'
    'SB/9'='Stolen bases allowed per nine innings caught.'
    'Att/9'='Steal attempts per nine innings caught. Uses SB + CS.'
    'PB/9'='Passed balls per nine innings caught.'
}
function Get-FieldMetrics252($source252) {
    $n=@{}
    foreach ($key in 'PO','A','E','DP','SB','CS','PB') {
        if ([string]$source252[$key] -match '^\d+$') { $n[$key]=[double]$source252[$key] }
    }
    $values252=@{}
    $fmt=[Globalization.CultureInfo]::InvariantCulture
    if ($n.ContainsKey('PO') -and $n.ContainsKey('A') -and $n.ContainsKey('E')) {
        $chances=$n.PO+$n.A+$n.E
        if ($chances -gt 0) { $values252['E/1K']=(1000.0*$n.E/$chances).ToString('0.00',$fmt) }
    }
    # Baseball notation uses .1 and .2 for outs. Nine innings are 27 outs.
    $outs252=Get-ComparisonOuts $source252.Inn
    if ($outs252 -gt 0) {
        $stats252=@('PO','A','DP')
        if ($source252.Pos -eq 'C') {
            $stats252+=@('SB','PB','Att')
            if ($n.ContainsKey('SB') -and $n.ContainsKey('CS')) { $n.Att=$n.SB+$n.CS }
        }
        foreach ($key in $stats252) {
            if ($n.ContainsKey($key)) { $values252[$key+'/9']=(27.0*$n[$key]/$outs252).ToString('0.00',$fmt) }
        }
    }
    return $values252
}
function Get-FieldLayout252($preset,$original,$custom) {
    if ($preset -eq 'Custom') { return $custom }
    if ($preset -ne 'Advanced') { return $original }
    return @('Season','Age','Team','Lg','Years','Seasons','Pos','dWAR','G','Inn','Ch','Fld%','Lg Fld%','RF/9','E/1K','PO/9','A/9','DP/9','CS%','SB/9')
}
function Add-FieldMetrics252 {
    $inputs252=@('Pos','Inn','PO','A','E','DP','SB','CS','PB') | Where-Object { $grid.Columns.Contains($_) }
    foreach ($name252 in $script:fieldNames252) {
        [void]$grid.Columns.Add($name252,$name252)
        $col252=$grid.Columns[$name252]
        $col252.Visible=$false
        $col252.SortMode='Programmatic'
        $col252.HeaderCell.Style.Font=$script:statBoldFont
        $col252.ToolTipText=$script:fieldTips252[$name252]
    }
    foreach ($line252 in $grid.Rows) {
        $counts252=@{}
        foreach ($field252 in $inputs252) { $counts252[$field252]=$line252.Cells[$field252].Value }
        $result252=Get-FieldMetrics252 $counts252
        foreach ($name252 in $script:fieldNames252) {
            $cell252=$line252.Cells[$name252]
            $cell252.Value=$result252[$name252]
            if ($null -eq $cell252.Value) {
                $cell252.ToolTipText=if ($name252 -eq 'E/1K') { 'Requires recorded putouts, assists and errors with at least one chance.' }
                elseif ($name252 -in 'SB/9','PB/9','Att/9' -and $counts252.Pos -ne 'C') { 'Catcher rows only.' }
                else { 'Requires recorded innings and the relevant fielding counts.' }
            }
        }
    }
}

function Set-StatLayout($preset,[bool]$persist) {
    $wanted=switch ($preset) {
        'Standard' { 'Season Age Team Lg Round Years Seasons Pos G GS W L SV ERA IP H R ER HR BB SO AB RBI SB BA OBP SLG OPS Inn PO A E Fld%' -split ' ' }
        'Advanced' { 'Season Age Team Lg Round Years Seasons Pos G AB IP Inn bWAR dWAR ERA FIP WHIP H9 HR9 BB9 SO9 SO/BB K% BB% BAA BF BA OBP SLG OPS TB 2B 3B BB SO SB CS CS% PB RF/9 RF/G Fld% Awards' -split ' '; 'Lg Fld%' }
        'Custom' { $script:userColumns }
        default { $script:availableStats }
    }
    $added252=$false
    if ($script:mode -eq 'fielding') {
        if ($preset -eq 'All Stats') { $wanted=$script:originalField252 }
        $wanted=@(Get-FieldLayout252 $preset $wanted $script:userColumns)
        if (!$grid.Columns.Contains('E/1K') -and @($wanted | Where-Object { $_ -in $script:fieldNames252 }).Count) {
            Add-FieldMetrics252
            $added252=$true
        }
    }
    $added251=$false
    if ($script:mode -eq 'pitching') {
        if ($preset -eq 'All Stats') { $wanted=$script:originalPitch251 }
        $wanted=@(Get-PitchLayout251 $preset $wanted $script:userColumns $byTeam.Checked)
        if (!$grid.Columns.Contains('K-BB%') -and @($wanted | Where-Object { $_ -in $script:pitchNames251 }).Count) {
            Add-PitchMetrics251
            $added251=$true
        }
    }
    $added250=$false
    if ($script:mode -eq 'batting') {
        if ($preset -eq 'All Stats') { $wanted=$script:originalBat250 }
        $wanted=@(Get-BatLayout250 $preset $wanted $script:userColumns $byTeam.Checked)
        if (!$grid.Columns.Contains('ISO') -and @($wanted | Where-Object { $_ -in $script:batNames250 }).Count) {
            Add-BatMetrics250
            $added250=$true
        }
    }
    if ($preset -eq 'Standard' -and $script:mode -eq 'postseason') { $wanted=@($wanted)+@('Awards') }
    $grid.CurrentCell=$null
    foreach ($c in $grid.Columns) {
        $c.Visible=($c.Name -in $script:availableStats -and ($c.Name -in $wanted -or $c.Name -in $script:alwaysStats))
    }
    $layoutButton.Text="$preset ▼"
    $script:layoutName=$preset
    $sort=$script:gridSorts[$script:statView]
    if ($added252 -and $sort -and $sort.Column -in $script:fieldNames252 -and $grid.Columns[$sort.Column].Visible) { Apply-StatOrder }
    if ($added251 -and $sort -and $sort.Column -in $script:pitchNames251 -and $grid.Columns[$sort.Column].Visible) { Apply-StatOrder }
    if ($added250 -and $sort -and $sort.Column -in $script:batNames250 -and $grid.Columns[$sort.Column].Visible) { Apply-StatOrder }
    if ($sort -and (!$grid.Columns.Contains($sort.Column) -or !$grid.Columns[$sort.Column].Visible)) {
        $script:gridSorts.Remove($script:statView)
        Apply-StatOrder
    }
    if ($persist) {
        try {
            [void][IO.Directory]::CreateDirectory((Split-Path $script:layoutPath))
            [IO.File]::WriteAllLines($script:layoutPath,[string[]](@($preset)+$script:userColumns))
        } catch { [void][Windows.Forms.MessageBox]::Show('View applied. Could not save your settings.') }
        $grid.AutoResizeColumns()
        Set-GridPins
        $grid.HorizontalScrollingOffset=0
        Resize-CardHeader
        $grid.Invalidate()
    }
}
function Initialize-StatLayout {
    $script:availableStats=@($grid.Columns | Where-Object Visible | ForEach-Object Name)
    if ($script:mode -eq 'batting') {
        $script:originalBat250=$script:availableStats
        $script:batNames250=@($script:batTips250.Keys | Where-Object {
            !$byTeam.Checked -or $_ -notin 'PA','BABIP','BB%','K%','TA','OPS+','wOBA','wRAA','wRC','wRC+'
        })
        $script:availableStats=$script:availableStats+$script:batNames250
    }
    if ($script:mode -eq 'pitching') {
        $script:originalPitch251=$script:availableStats
        $script:pitchNames251=@($script:pitchTips251.Keys | Where-Object {
            !$byTeam.Checked -or $_ -notin 'CG%','HBP%','ERA+'
        })
        $script:availableStats=$script:availableStats+$script:pitchNames251
    }
    if ($script:mode -eq 'fielding') {
        $script:originalField252=$script:availableStats
        $script:fieldNames252=@($script:fieldTips252.Keys | Where-Object {
            'PB' -in $script:originalField252 -or $_ -notin 'SB/9','Att/9','PB/9'
        })
        $script:availableStats=$script:availableStats+$script:fieldNames252
    }
    $script:layoutPath=Join-Path (Split-Path $script:zoomFile) ('layout-'+($script:statView -replace '[^a-zA-Z]','-')+'.txt')
    $saved=@()
    try { $saved=@([IO.File]::ReadAllLines($script:layoutPath)) } catch {}
    $script:userColumns=@($saved | Select-Object -Skip 1)
    $script:hadCustom=$script:userColumns.Count -gt 0
    $choice='All Stats'
    if ($saved.Count -and $saved[0] -in 'Standard','Advanced','All Stats','Custom') { $choice=$saved[0] }
    Set-StatLayout $choice $false
}
function Get-Glossary253($kind) {
    $d=@{
        Age='Player age for the season.'; Lg='League.'; G='Games played.'; GS='Games started.'
        bWAR='Baseball-Reference wins above replacement.'; dWAR='Defensive wins above replacement.'
        AB='At-bats.'; R='Runs scored.'; H='Hits.'; '2B'='Doubles.'; '3B'='Triples.'; HR='Home runs.'
        RBI='Runs batted in.'; BB='Walks, including intentional walks.'; IBB='Intentional walks.'
        SO='Strikeouts.'; HBP='Hit by pitch.'; SH='Sacrifice hits (bunts).'; SF='Sacrifice flies.'
        SB='Stolen bases.'; CS='Caught stealing.'; GIDP='Grounded into double plays.'
        BA='Batting average. H / AB.'; OBP='On-base percentage. (H + BB + HBP) / (AB + BB + HBP + SF).'
        SLG='Slugging percentage. Total bases divided by at-bats.'; OPS='On-base percentage plus slugging percentage.'
        TB='Total bases. Singles + 2 x doubles + 3 x triples + 4 x home runs.'; Awards='Honors for this season.'
    }
    if ($kind -eq 'pitching') {
        $other=@{
            W='Wins.'; L='Losses.'; 'W-L%'='Winning percentage. Wins divided by decisions.'
            ERA='Earned run average. Earned runs per nine innings.'; FIP='Fielding independent pitching. Estimates run prevention using strikeouts, walks, hit batters and home runs.'
            G='Pitching appearances.'; GF='Games finished.'; CG='Complete games.'; SHO='Shutouts.'; SV='Saves.'
            IP='Innings pitched. .1 means one out and .2 means two outs.'; R='Runs allowed.'; ER='Earned runs allowed.'
            H='Hits allowed.'; HR='Home runs allowed.'; BB='Walks allowed.'; HBP='Hit batters.'; BK='Balks.'; WP='Wild pitches.'
            BF='Batters faced.'; WHIP='Walks plus hits per inning pitched.'; BAA='Batting average against.'
            H9='Hits allowed per nine innings.'; HR9='Home runs allowed per nine innings.'
            BB9='Walks allowed per nine innings.'; SO9='Strikeouts per nine innings.'
            'SO/BB'='Strikeouts per walk.'; 'K%'='Strikeouts divided by batters faced.'; 'BB%'='Walks divided by batters faced.'
        }
        $extra=$script:pitchTips251
    } elseif ($kind -eq 'fielding') {
        $other=@{
            Inn='Defensive innings at this position. .1 means one out and .2 means two outs.'
            Ch='Total chances. Putouts + assists + errors.'; PO='Putouts.'; A='Assists.'; E='Errors.'; DP='Double plays participated in.'
            'Fld%'='Fielding percentage. (PO + A) / (PO + A + E).'; 'Lg Fld%'='League fielding percentage at this position in this season.'
            'RF/9'='Range factor. Putouts plus assists per nine defensive innings.'; 'RF/G'='Range factor. Putouts plus assists per game.'
            SB='Stolen bases allowed as catcher.'; CS='Runners caught stealing.'; 'CS%'='Caught stealing percentage. CS / (SB + CS).'; PB='Passed balls.'
        }
        $extra=$script:fieldTips252
    } else {
        $other=@{}
        $extra=$script:batTips250
    }
    foreach ($table in @($other,$extra)) {
        foreach ($key in $table.Keys) { $d[$key]=$table[$key] }
    }
    return $d
}
function Find-Columns253($names,$dictionary,[string]$query) {
    $query=$query.Trim()
    foreach ($key in $names) {
        $description="$key $($dictionary[$key])"
        if (!$query -or $description.IndexOf($query,[StringComparison]::OrdinalIgnoreCase) -ge 0) { $key }
    }
}
function Get-Chosen253($names,$flags) {
    foreach ($key in $names) { if ($flags[$key]) { $key } }
}
function Update-Count253($state) {
    $total=@(Get-Chosen253 $state.Names $state.Flags).Count
    $state.CountLabel.Text="$total selected"
    $state.Apply.Enabled=($total -gt 0)
}
function Update-List253($state) {
    $box=$state.List
    $state.Busy=$true
    $box.BeginUpdate()
    try {
        $box.Items.Clear()
        foreach ($key in @(Find-Columns253 $state.Names $state.Dictionary $state.Query.Text)) {
            [void]$box.Items.Add($key,[bool]$state.Flags[$key])
        }
        if ($box.Items.Count) { $box.SelectedIndex=0 }
        else { $state.Help.Text='No matching columns. Clear the search to see all choices.' }
    } finally {
        $box.EndUpdate()
        $state.Busy=$false
    }
    Update-Count253 $state
}
function Show-StatChooser {
    $dlg=[Windows.Forms.Form]::new()
    try {
        $viewAtOpen=$script:statView
        $mode253=if ($script:mode -eq 'postseason') { $script:discipline } else { $script:mode }
        $dlg.Text="Choose columns - $mode253"
        $dlg.StartPosition='CenterParent'
        $dlg.AutoScaleMode='None'
        $dlg.Font=Get-DialogFont271 Chooser
        $u=$dlg.Font.Height
        $area253=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $dw=[int][Math]::Min(26*$u,$area253.Width*0.9)
        $dh=[int][Math]::Min(25*$u,$area253.Height*0.88)
        $dlg.ClientSize=[Drawing.Size]::new($dw,$dh)
        $dlg.FormBorderStyle='FixedDialog'
        $dlg.MaximizeBox=$false
        $query253=[Windows.Forms.TextBox]::new()
        $query253.Font=$dlg.Font
        $query253.AccessibleName='Find a statistic by abbreviation or definition'
        $query253.SetBounds(10,([int](1.6*$u)),($dw-20),2*$u)
        $prompt253=[Windows.Forms.Label]::new()
        $prompt253.Text='Find a stat or definition'
        $prompt253.SetBounds(10,4,($dw-20),([int](1.4*$u)))
        $list=[Windows.Forms.CheckedListBox]::new()
        $list.Font=$dlg.Font
        $list.IntegralHeight=$false
        $list.AccessibleName='Optional statistics'
        $bottom253=$dh-2*$u
        $helpHeight253=[int][Math]::Min(5*$u,$dh*0.24)
        $helpY253=$bottom253-$helpHeight253-8
        $list.SetBounds(10,(4*$u),($dw-20),($helpY253-4*$u-6))
        $list.CheckOnClick=$true
        $help253=[Windows.Forms.TextBox]::new()
        $help253.Multiline=$true
        $help253.ReadOnly=$true
        $help253.ScrollBars='Vertical'
        $help253.AccessibleName='Statistic definition'
        $help253.SetBounds(10,$helpY253,($dw-20),$helpHeight253)
        $counter253=[Windows.Forms.Label]::new()
        $counter253.SetBounds(10,$bottom253,($dw-10*$u-12),([int](1.6*$u)))
        $counter253.TextAlign='MiddleLeft'
        $ok=[Windows.Forms.Button]::new()
        $ok.Text='Apply'
        $ok.DialogResult='OK'
        $ok.SetBounds(($dw-10*$u),$bottom253,(5*$u-10),[int]($u*1.6))
        $cancel=[Windows.Forms.Button]::new()
        $cancel.Text='Cancel'
        $cancel.DialogResult='Cancel'
        $cancel.SetBounds(($dw-5*$u),$bottom253,(5*$u-10),[int]($u*1.6))
        $state253=@{
            Names=@($script:availableStats | Where-Object { $_ -notin $script:alwaysStats })
            Flags=@{}; Dictionary=(Get-Glossary253 $mode253); List=$list; Query=$query253
            CountLabel=$counter253; Apply=$ok; Help=$help253; Busy=$false
        }
        foreach ($name in $state253.Names) {
            $state253.Flags[$name]=$grid.Columns.Contains($name) -and $grid.Columns[$name].Visible
            if (!$state253.Dictionary[$name]) { $state253.Dictionary[$name]="Column from the $mode253 table." }
        }
        $list.Tag=$state253
        $query253.Tag=$state253
        $list.Add_SelectedIndexChanged({
            param($sender253,$evt253)
            if ($sender253.SelectedIndex -lt 0) { return }
            $s253=$sender253.Tag
            $key253=[string]$sender253.SelectedItem
            $s253.Help.Text="$key253  -  $($s253.Dictionary[$key253])"
        })
        $list.Add_ItemCheck({
            param($sender253,$evt253)
            $s253=$sender253.Tag
            if ($s253.Busy) { return }
            $s253.Flags[[string]$sender253.Items[$evt253.Index]]=($evt253.NewValue -eq [Windows.Forms.CheckState]::Checked)
            Update-Count253 $s253
        })
        $query253.Add_TextChanged({ param($sender253,$evt253) Update-List253 $sender253.Tag })
        $dlg.Controls.AddRange([Windows.Forms.Control[]]@($query253,$list,$help253,$ok,$cancel,$prompt253,$counter253))
        $dlg.AcceptButton=$ok
        $dlg.CancelButton=$cancel
        Set-Dialog19 $dlg
        Update-List253 $state253
        $dlg.ActiveControl=$query253
        if ($dlg.ShowDialog($form) -eq 'OK' -and $viewAtOpen -eq $script:statView) {
            $script:userColumns=@($script:userColumns | Where-Object { $_ -notin $state253.Names })+@(Get-Chosen253 $state253.Names $state253.Flags)
            if ($script:mode -eq 'fielding' -and 'PB' -notin $script:availableStats -and !$script:hadCustom) { $script:userColumns+=@('PB','SB','CS','CS%') }
            $script:hadCustom=$true
            $script:userColumns+=@('Season','Team')
            $script:userColumns=@($script:userColumns | Select-Object -Unique)
            Set-StatLayout 'Custom' $true
        }
    } finally { $dlg.Dispose() }
}
$script:alwaysStats='Season','Team','Opp','Years','Seasons','Pos','Round'
$layoutMenu=[Windows.Forms.ContextMenuStrip]::new()
$layoutMenu.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.45),'Regular','Pixel')
$layoutMenu.ShowCheckMargin=$true
$layoutMenu.ShowImageMargin=$false
$menuGap=[int]($fontPixels*0.42)
$densityMenu208=[Windows.Forms.ContextMenuStrip]::new()
$densityMenu208.Font=$layoutMenu.Font
$densityMenu208.ShowCheckMargin=$true
$densityMenu208.ShowImageMargin=$false
$densityMenu208.AccessibleName='Display density'
foreach ($modeName208 in $script:modes208) {
    $choice208=[Windows.Forms.ToolStripMenuItem]::new()
    $choice208.Text=$modeName208
    $choice208.Font=$layoutMenu.Font
    $choice208.Padding=[Windows.Forms.Padding]::new($menuGap,$menuGap,($menuGap*2),$menuGap)
    $choice208.Add_Click({ param($sender208,$event208) Set-Density208 $sender208.Text })
    [void]$densityMenu208.Items.Add($choice208)
}
$form.Add_FormClosed({ $densityMenu208.Dispose() })
foreach ($caption in 'All Stats','Standard','Advanced','Custom','Choose columns…') {
    $item=$layoutMenu.Items.Add($caption)
    $item.Font=$layoutMenu.Font
    $item.Padding=[Windows.Forms.Padding]::new($menuGap,$menuGap,($menuGap*2),$menuGap)
    $item.Add_Click({
        if (!$script:statView) { return }
        if ($this.Text -like 'Choose*') { Show-StatChooser } else { Set-StatLayout $this.Text $true }
    })
}
$layoutButton=New-GridTool 'All Stats ▼' 'Choose a layout or open Choose columns to search stat definitions.' {
    if (!$script:statView) { return }
    foreach ($entry in $layoutMenu.Items) { $entry.Checked=$entry.Text -eq $script:layoutName }
    $layoutMenu.Items[3].Enabled=$script:hadCustom
    Set-Popup271 $layoutMenu
    $layoutMenu.Show($layoutButton,0,$layoutButton.Height)
}
$layoutButton.Font=$navFont16
$layoutButton.Visible=$false
$menus16=New-ToolGroup16
$menus16.Controls.Add($layoutButton)
$splitButton285=New-GridTool 'Splits' 'Compare splits, streaks and game highlights' {
    $ctx285=$script:splitContext285
    if (!$ctx285 -or $script:mode -ne 'game logs') { return }
    $area285=[Windows.Forms.Screen]::FromControl($form).WorkingArea
    $win285=[SplitWindow285]::new([string]$ctx285.Name,[string[][]]$ctx285.Rows,[bool]$ctx285.Pitch,$script:statBodyFont,$script:statBoldFont,(Get-DialogFont271 Bio),$script:theme19.Active,$area285,[bool]$ctx285.Reliable,[string]$ctx285.Note)
    try { [void]$win285.ShowDialog($form) } finally { $win285.Dispose() }
}
$splitButton285.Visible=$false
$menus16.Controls.Add($splitButton285)
$viewMenu16=[Windows.Forms.ContextMenuStrip]::new()
$viewMenu16.Font=$layoutMenu.Font
$viewMenu16.ShowImageMargin=$false
$viewMenu16.ShowCheckMargin=$true
$viewMenu16.AccessibleName='View options'
$art215=[Windows.Forms.CheckBox]::new()
$art215.Text='Use trophy artwork'
$art215.Checked=$true
$art215.Add_CheckedChanged({ Update-Card })
$form.Add_FormClosed({ $art215.Dispose() })
$showTitles213=[Windows.Forms.CheckBox]::new()
$showTitles213.Text='Show statistical title icons'
$showTitles213.Checked=$true
$showTitles213.Add_CheckedChanged({ Update-Card })
$form.Add_FormClosed({ $showTitles213.Dispose() })
$historical220=[Windows.Forms.CheckBox]::new()
$historical220.Text='Historical stories'
$historical220.Checked=$true
$historical220.Enabled=($null -ne $script:storyBook220)
$script:storyPref220=Join-Path $env:LOCALAPPDATA 'APC Career Card\historical-stories.txt'
try { $historical220.Checked=([IO.File]::ReadAllText($script:storyPref220).Trim() -ne 'off') } catch {}
$historical220.Add_CheckedChanged({
    try {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($script:storyPref220))
        $choice220=if ($historical220.Checked) { 'on' } else { 'off' }
        [IO.File]::WriteAllText($script:storyPref220,$choice220)
    } catch { Write-Warning 'Cannot save historical story preference.' }
    $script:lastKey=''
    try { Update-Card } catch { Clear-Card "Waiting for APC: $($_.Exception.Message)" }
})
$form.Add_FormClosed({ $historical220.Dispose() })
foreach ($setting16 in @($replay,$replayOnly,$showStory,$scope,$byTeam,$historical220,$showNick,$showUniform,$showTitles213,$art215)) {
    if ($setting16 -eq $scope -or $setting16 -eq $historical220) {
        [void]$viewMenu16.Items.Add([Windows.Forms.ToolStripSeparator]::new())
    }
    $choice16=[Windows.Forms.ToolStripMenuItem]::new()
    $choice16.Tag=$setting16
    $choice16.Font=$viewMenu16.Font
    $choice16.Padding=[Windows.Forms.Padding]::new($menuGap,$menuGap,($menuGap*2),$menuGap)
    $choice16.Add_Click({
        param($sender16,$event16)
        $target16=$sender16.Tag
        if ($target16.Enabled -and $target16.Visible) { $target16.Checked=!$target16.Checked }
    })
    [void]$viewMenu16.Items.Add($choice16)
}
$expand284=[Windows.Forms.ToolStripMenuItem]::new('Extra season totals')
$expand284.CheckOnClick=$true
$expand284.Add_Click({
    if ($script:mode -eq 'game logs') {
        $script:lastKey=''
        Update-Card
    }
})
[void]$viewMenu16.Items.Add($expand284)
$progressMenu290=[Windows.Forms.ToolStripMenuItem]::new('Compare replay progress...')
$progressMenu290.Add_Click({ Show-Progress290 })
[void]$viewMenu16.Items.Add($progressMenu290)
$targetMenu292=[Windows.Forms.ToolStripMenuItem]::new('Replay milestones...')
$targetMenu292.Add_Click({ Show-Targets292 })
[void]$viewMenu16.Items.Add($targetMenu292)
$trendsMenu293=[Windows.Forms.ToolStripMenuItem]::new('Performance trends...')
$trendsMenu293.Add_Click({ Show-Trends293 })
[void]$viewMenu16.Items.Add($trendsMenu293)
$auditMenu295=[Windows.Forms.ToolStripMenuItem]::new('Replay data check...')
$auditMenu295.Add_Click({ Show-Audit295 })
[void]$viewMenu16.Items.Add($auditMenu295)
$warMenu2101=[Windows.Forms.ToolStripMenuItem]::new('Replay WAR...')
$warMenu2101.Add_Click({ Show-War2102 })
[void]$viewMenu16.Items.Add($warMenu2101)
$leaders2107=[Windows.Forms.ToolStripMenuItem]::new('Replay WAR leaderboards...')
$leaders2107.Add_Click({ Show-Leaders2107 })
[void]$viewMenu16.Items.Add($leaders2107)
$gameMenu280=[Windows.Forms.ToolStripMenuItem]::new('Starts and decisions...')
$gameMenu280.Add_Click({ Show-Games280 })
[void]$viewMenu16.Items.Add($gameMenu280)
$viewButton16=New-GridTool 'View Options ▼' 'View Options · Replay, career filters and player details (Ctrl + Shift + V)' {
    $gap274=$null
    $prior274=$false
    foreach ($entry16 in $viewMenu16.Items) {
        if ($entry16 -is [Windows.Forms.ToolStripSeparator]) {
            $entry16.Available=$false
            $gap274=$entry16
            continue
        }
        if ($entry16 -eq $expand284) {
            $entry16.Available=($script:mode -eq 'game logs')
            continue
        }
        if ($entry16 -eq $progressMenu290 -or $entry16 -eq $targetMenu292 -or $entry16 -eq $trendsMenu293) {
            $entry16.Available=($script:mode -in 'batting','pitching')
            continue
        }
        if ($entry16 -eq $warMenu2101) {
            $entry16.Available=($script:mode -in 'batting','pitching','fielding')
            continue
        }
        if ($entry16 -eq $auditMenu295 -or $entry16 -eq $leaders2107) { continue }
        if ($entry16 -eq $gameMenu280) {
            $entry16.Enabled=[bool]$script:nickPlayerId
            continue
        }
        $source16=$entry16.Tag
        if ($source16.Visible) {
            if ($prior274 -and $gap274) { $gap274.Available=$true }
            $prior274=$true
            $gap274=$null
        }
        $entry16.AccessibleName=$source16.Text
        $entry16.Text=$source16.Text
        $entry16.Checked=$source16.Checked
        $entry16.Enabled=$source16.Enabled
        $entry16.Available=$source16.Visible
    }
    Set-Popup271 $viewMenu16 ViewOptions
    $viewMenu16.Show($viewButton16,0,$viewButton16.Height)
}
$viewButton16.Font=$navFont16
$menus16.Controls.Add($viewButton16)
$form.Add_FormClosed({ $viewMenu16.Dispose(); $options.Dispose() })
$apcMenu=[Windows.Forms.ContextMenuStrip]::new()
$apcMenu.AccessibleName='Settings'
$appearance274=$apcMenu.Items.Add('&Appearance…')
$appearance274.ToolTipText='Choose a theme and WAR shading.'
$appearance274.Add_Click({ Show-Appearance19 })
$zoom274=[Windows.Forms.ToolStripMenuItem]::new('&Table text size')
[void]$apcMenu.Items.Add($zoom274)
for ($n274=0;$n274 -lt $script:zoomLevels.Count;$n274++) {
    $item274=$zoom274.DropDownItems.Add("$($script:zoomLevels[$n274])%")
    $item274.Tag=$n274
    $item274.Add_Click({ param($sender274,$args274) Set-GridZoom ([int]$sender274.Tag) $true })
}
[void]$apcMenu.Items.Add('-')
$apcLocation=$apcMenu.Items.Add('APC data folder')
$apcLocation.Enabled=$false
$apcMenu.Items.Add('&Locate APC data folder…').Add_Click({ Edit-ApcFolder $false })
$auto274=$apcMenu.Items.Add('Use automatic &detection')
$auto274.ToolTipText='Remove the saved folder preference and search for APC data.'
$auto274.Add_Click({ Edit-ApcFolder $true })
[void]$apcMenu.Items.Add('-')
$guide275=$apcMenu.Items.Add('Setup and &troubleshooting…')
$guide275.Add_Click({
    try {
        $file275=Join-Path $PSScriptRoot 'Read Me.txt'
        if (![IO.File]::Exists($file275)) { throw 'Read Me.txt is missing.' }
        Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\notepad.exe') -ArgumentList ('"'+$file275+'"') -ErrorAction Stop
    } catch { [void][Windows.Forms.MessageBox]::Show($form,'Open Read Me.txt in the extracted helper folder.','Setup and troubleshooting') }
})
$keys274=$apcMenu.Items.Add('&Keyboard shortcuts…')
$keys274.ShortcutKeyDisplayString='F1'
$keys274.Add_Click({ Show-Keys274 })
$settings19=New-GridTool 'Settings' 'Settings · Appearance, table text size, APC folder and shortcuts (Ctrl + comma)' {
    $apcLocation.Text=Get-PathLabel274 $script:apcRoot
    $apcLocation.AccessibleName="APC data folder $script:apcRoot"
    $zoom274.Text="&Table text size · $($script:zoomLevels[$script:zoomIndex])%"
    foreach ($entry274 in $zoom274.DropDownItems) {
        $entry274.Checked=([int]$entry274.Tag -eq $script:zoomIndex)
    }
    Set-Popup271 $apcMenu
    Set-Popup271 $zoom274.DropDown
    $apcMenu.Show($settings19,0,$settings19.Height)
}
$settings19.Font=$navFont16
$form.Add_FormClosed({ $apcMenu.Dispose() })
$menus16.Controls.Add($settings19)
foreach ($section219 in @($minusSize,$toggle209,$focusButton,$pinButton,$viewButton16,$settings19)) {
    [Navigation219]::Divider($section219)
}
$sizeReadout.Font=$navFont16
$sizeReadout.Padding=[Windows.Forms.Padding]::new(5,4,5,4)
$nav.FirstTool=$gridTools

$grid.ConnectSlider($rowSlide)

Set-GridZoom $script:zoomIndex $false
$form.Add_ResizeEnd({ Set-GridPins })
$grid.Add_SizeChanged({ if ($script:gridReady -and $form.WindowState -ne 'Minimized') { Set-GridPins } })

$seasonIconSide=[int][Math]::Min(64,$nameBand.Height-5)
foreach ($awardName in (@($awardControls.Keys) + @('World Series champion'))) {
    if ($awardName -eq 'World Series Winner') { continue }
    $imageBox=[HeaderAward217]::new()
    $imageBox.Size=[Drawing.Size]::new($seasonIconSide,$seasonIconSide)
    $imageBox.SizeMode='Zoom'
    $imageBox.Image=if ($awardName -eq 'World Series champion') { $champCup } else { $awardControls[$awardName].Icon.Image }
    $imageBox.Margin=[Windows.Forms.Padding]::new(0,2,6,2)
    $imageBox.Cursor=[Windows.Forms.Cursors]::Hand
    if ($awardName -eq 'World Series champion') { $imageBox.Cursor=[Windows.Forms.Cursors]::Default } else { $imageBox.Add_Click($openHonors) }
    $seasonAwards.Controls.Add($imageBox)
    $seasonIcons[$awardName]=$imageBox
}
$status.Controls.Add($seasonAwards)
$nickChip=New-Object Windows.Forms.Label
$nickChip.Visible=$false
$nickChip.UseMnemonic=$false
$nickChip.TextAlign='MiddleLeft'
$nickChip.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.62),'Italic','Pixel')
$status.Controls.Add($nickChip)
function Place-SeasonAwards {
    $start=$status.PreferredWidth+8
    $nickRoom=$status.ClientSize.Width-$start-([int]$script:seasonIconCount*($seasonIconSide+6))
    if ($nickChip.Text -and ($nickChip.PreferredWidth+24 -le $nickRoom)) {
        $nickWidth=$nickChip.PreferredWidth+6
        $nickChip.SetBounds(($start+5),0,$nickWidth,$status.ClientSize.Height)
        $nickChip.Visible=$true
        $start+=$nickWidth+18
    } else { $nickChip.Visible=$false }
    if (!$script:seasonIconCount) { $seasonAwards.Visible=$false; return }
    $room=$status.ClientSize.Width-$start
    $width=[Math]::Min(([int][Math]::Floor($room/($seasonIconSide+6)))*($seasonIconSide+6),$script:seasonIconCount*($seasonIconSide+6))
    if ($width -lt $seasonIconSide) { $seasonAwards.Visible=$false; return }
    $seasonAwards.SetBounds($start,[Math]::Max(0,[int](($status.Height-$seasonIconSide-4)/2)),$width,$status.Height)
    $seasonAwards.Visible=$true
}
$status.Add_SizeChanged({ Place-SeasonAwards })
$status.Add_TextChanged({ Place-SeasonAwards })
# Fit the entire original card and crest in the available header height.
if (!('CareerCardArtwork' -as [type])) {
    Add-Type -ReferencedAssemblies System.Windows.Forms,System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Windows.Forms;
public sealed class CareerCardArtwork : PictureBox {
    public bool CenterArtwork { get; set; }
    public bool CardFrame { get; set; }
    public CareerCardArtwork() { ResizeRedraw = true; DoubleBuffered = true; }
    protected override void OnPaint(PaintEventArgs e) {
        if (Image == null) return;
        int width = ClientSize.Width - Padding.Horizontal;
        int height = ClientSize.Height - Padding.Vertical;
        if (width <= 0 || height <= 0) return;
        double scale = Math.Min((double)width / Image.Width, (double)height / Image.Height);
        int w = Math.Max(1, (int)Math.Round(Image.Width * scale));
        int h = Math.Max(1, (int)Math.Round(Image.Height * scale));
        int x=Padding.Left+(width-w)/2;
        int y=Padding.Top+(CenterArtwork ? (height-h)/2 : 0);
        Graphics g=e.Graphics;
        var state=g.Save();
        try {
            if(CardFrame && x>=3 && y>=3){
                using(var edge=new Pen(Color.FromArgb(70,ForeColor)))
                    g.DrawRectangle(edge,x-2,y-2,w+3,h+3);
                using(var shadow=new Pen(Color.FromArgb(24,Color.Black),2f))
                    g.DrawLine(shadow,x-1,y+h+3,x+w+1,y+h+3);
            }
            g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode=System.Drawing.Drawing2D.PixelOffsetMode.Half;
            using(var attr=new System.Drawing.Imaging.ImageAttributes()){
                attr.SetWrapMode(System.Drawing.Drawing2D.WrapMode.TileFlipXY);
                g.DrawImage(Image,new Rectangle(x,y,w,h),0,0,Image.Width,Image.Height,GraphicsUnit.Pixel,attr);
            }
        } finally { g.Restore(state); }
    }
}
'@
}
$portrait = New-Object CareerCardArtwork
$portrait.Dock = 'Left'
$portrait.CenterArtwork=$true
$portrait.CardFrame=$true
$portrait.SizeMode = 'Zoom'
$portrait.BackColor = $script:theme19.Canvas
$portrait.Visible = $false
$header = New-Object Windows.Forms.Panel
$header.Dock = 'Top'
$header.Height = $status.Height
$baseHeaderHeight = $status.Height + $identityBar.Height
# Two identity lines share a single number badge and club background.
$bannerFont199=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*3.55),[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
$status.Font=$bannerFont199
$status.UseMnemonic=$false
$bio.AutoEllipsis=$true
$banner199=[ClubBanner20]::new()
$inset20=[int]($fontPixels*0.32)
$banner199.Padding=[Windows.Forms.Padding]::new((2*$inset20),$inset20,(2*$inset20),$inset20)
$banner199.Dock='Top'
$lines199=[Windows.Forms.Panel]::new()
$lines199.Dock='Fill'
$lines199.Controls.Add($identityBar)
$lines199.Controls.Add($nameBand)
$banner199.Controls.Add($lines199)
$banner199.Controls.Add($numberLabel)
$banner199.Height=$nameBand.Height+$identityBar.Height+$banner199.Padding.Vertical
$headerText.Controls.Add($banner199)
$numberLabel.Width=[int]($fontPixels*7.85)
$positionBadge.AutoEllipsis=$true
$positionBadge.UseMnemonic=$false
$nickChip.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.86),[Drawing.FontStyle]::Italic,[Drawing.GraphicsUnit]::Pixel)
$bio.Font = [Drawing.Font]::new('Segoe UI',[single]($fontPixels * 1.55),'Bold','Pixel')
$seasonHighlight.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.72),'Bold','Pixel')
$bio.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*2.12),'Bold','Pixel')
$identityBar.BackColor=$script:theme19.Identity
$bio.BackColor=$identityBar.BackColor
$bio.ForeColor=$script:theme19.IdentityInk
$bio.UseMnemonic=$false
$ageChip=New-Object Windows.Forms.Label
$ageChip.Font=[Drawing.Font]::new('Segoe UI',[single]($fontPixels*1.85),'Bold','Pixel')
$ageChip.TextAlign='MiddleCenter'
$ageChip.Dock='Left'
$ageChip.BackColor=[Drawing.Color]::FromArgb(20,51,85)
$ageChip.ForeColor=[Drawing.Color]::White
$identityBar.Controls.Add($ageChip)
$identityBar.Controls.SetChildIndex($bio,0)
$highlightCaption.Font=$panelTitle17
$highlightCaption.ForeColor=$script:theme19.Gold
$seasonHonor.BackColor=$script:theme19.SeasonHonors
$seasonHonor.ForeColor=$script:theme19.Mint
$awardPeriod.Font=$bioLabelFont
$awardPeriod.ForeColor=$seasonHonor.ForeColor
$leagueSummary.ForeColor=$script:theme19.Rank
$warLine.Padding=[Windows.Forms.Padding]::new(10,6,8,6)
foreach ($linkButton in @($details,$web)) { $linkButton.Font=$facts.Font }
$identityBar.Height=[Math]::Max($actions.PreferredSize.Height+6,$bio.Font.Height+16)
$identityBar.Height = [Math]::Max($identityBar.Height,$bio.Font.Height + 16)
$summary.Font = $facts.Font
$summary.Height = $summary.Font.Height + 12
$honors.Font = [Drawing.Font]::new('Segoe UI Symbol',[single]($fontPixels * 1.25),'Bold','Pixel')
$honors.Height = $honors.Font.Height + 20
$portrait.Width = 4 * [int]($baseHeaderHeight * 0.78)
$portrait.Padding=[Windows.Forms.Padding]::new([int]($fontPixels*0.55))
$portrait.AccessibleName='Player photograph or baseball card'
$logo = New-Object CareerCardArtwork
$logo.Dock = 'Right'
$logo.CenterArtwork=$true
$logo.SizeMode = 'Zoom'
$logo.Width = 2 * $baseHeaderHeight
$logo.Padding = [Windows.Forms.Padding]::new([int]($fontPixels*0.60))
$logo.AccessibleName='Team logo'
$logo.BackColor = $script:theme19.Canvas
$logo.Visible = $false
$header.Controls.Add($logo)
$header.Controls.Add($headerText)
$header.Controls.Add($portrait)
$logo.SendToBack()
$form.Controls.Add($header)
function Set-Identity199 {
    foreach ($panel199 in @($banner199,$lines199,$nameBand,$identityBar,$actions,$bio,$ageChip,$positionBadge,$seasonAwards,$nickChip)) {
        $panel199.BackColor=$status.BackColor
        $panel199.ForeColor=$status.ForeColor
    }
    $ageChip.TextAlign='MiddleLeft'
    $ageChip.Padding=[Windows.Forms.Padding]::new(12,0,0,0)
    $ageChip.Width=$ageChip.PreferredWidth+[int]$fontPixels
    $seasonTips.SetToolTip($positionBadge,$positionBadge.Text)
    $seasonTips.SetToolTip($status,$status.Text)
    $actions.Padding=[Windows.Forms.Padding]::new(0,0,8,0)
    foreach ($button199 in @($details,$web)) {
        $button199.FlatStyle='Flat'
        $button199.UseVisualStyleBackColor=$false
        $button199.BackColor=Mix-Club191 $status.BackColor $status.ForeColor 0.08
        $button199.ForeColor=$status.ForeColor
        $button199.FlatAppearance.BorderColor=Mix-Club191 $status.BackColor $status.ForeColor 0.35
        $button199.FlatAppearance.MouseOverBackColor=Mix-Club191 $status.BackColor $status.ForeColor 0.22
        $button199.FlatAppearance.MouseDownBackColor=Mix-Club191 $status.BackColor $status.ForeColor 0.29
    }
    $portrait.ForeColor=$form.ForeColor
    $banner199.Paper=$script:theme19.Canvas
    $banner199.Invalidate($true)
    foreach ($layer20 in @($lines199,$nameBand,$identityBar,$actions,$positionBadge,$bio,$ageChip)) {
        $layer20.BackColor=[Drawing.Color]::Transparent
    }
}
function Size-Identity199 {
    $space199=$header.ClientSize.Width
    if ($space199 -lt 100) { return }
    $reserved199=[int]($fontPixels*50)
    if ($uniform.Visible) { $space199-=$uniform.Width }
    $photo199=if ($portrait.Visible) { [int][Math]::Min(3.28*$baseHeaderHeight,0.15*$space199) } else { 0 }
    $crest199=if ($logo.Visible) { [int][Math]::Min(3.62*$baseHeaderHeight,0.157*$space199) } else { 0 }
    # Favor two or three columns when a small reduction in art width prevents stacking.
    $reserve209=[int][Math]::Ceiling(($space199*0.18))
    foreach ($threshold209 in 117,82) {
        $wanted209=[int][Math]::Ceiling(($threshold209*$fontPixels))+$headerText.Padding.Horizontal+2
        if ($space199-$wanted209 -ge [Math]::Max(100,$reserve209)) {
            $reserved199=$wanted209
            break
        }
    }
    $budget199=[Math]::Max(0,($space199-$reserved199))
    $art199=$photo199+$crest199
    if ($art199 -gt $budget199) {
        $ratio199=[Math]::Max(0.42,$budget199/[double]$art199)
        $photo199=[int]($photo199*$ratio199)
        $crest199=[int]($crest199*$ratio199)
    }
    if ($portrait.Visible) { $portrait.Width=[Math]::Max(48,$photo199) }
    if ($logo.Visible) { $logo.Width=[Math]::Max(48,$crest199) }
    $room199=$space199-$photo199-$crest199-$headerText.Padding.Horizontal-$banner199.Padding.Horizontal
    if ($numberLabel.Visible) { $room199-=$numberLabel.Width }
    if ($positionBadge.Visible) {
        $positionBadge.Width=[Math]::Min(($positionBadge.PreferredWidth+22),[Math]::Max(80,[int]($room199*0.38)))
        $room199-=$positionBadge.Width
    }
    $name199=[Windows.Forms.TextRenderer]::MeasureText($status.Text,$bannerFont199).Width+32
    $status.Font=if (($name199 + $script:seasonIconCount*($seasonIconSide+6)) -gt $room199) { $statFont } else { $bannerFont199 }
    Place-SeasonAwards
}
function Resize-ReplayBoard12 {
    if (!$live.Visible) { return }
    $available12=$live.ClientSize.Width-$live.Padding.Horizontal
    if ($available12 -lt 100) { return }
    foreach ($board12 in $replayTables.Values) {
        if (!$board12.Panel.Visible) { continue }
        $stripHeight12=if ($sampleStrip.Visible) { $sampleStrip.Height } else { $replayTitle.Height }
        $height12=$live.Padding.Vertical+$stripHeight12+$board12.Panel.Height+2
        if ($available12 -lt $board12.Panel.MinimumSize.Width) {
            $height12+=[Windows.Forms.SystemInformation]::HorizontalScrollBarHeight
        }
        if ($insightLine.Visible) {
            # Reserve exactly one line even when Windows reports a larger wrapped height.
            $insightLine.Height=$insightLine.Font.Height+$insightLine.Padding.Vertical+6
            $height12+=$insightLine.Height
        }
        $live.Height=$height12
        break
    }
}
function Resize-CardHeader {
    if ($script:inHeaderLayout -or $headerText.ClientSize.Width -lt 100) { return }
    $script:inHeaderLayout=$true
    try {
        Size-Identity199
        Resize-ReplayBoard12
        $width=[Math]::Max(1,$headerText.ClientSize.Width-$headerText.Padding.Horizontal)
        $top=0
        $identityBar.Height=[Math]::Max([Math]::Max($details.PreferredSize.Height,$web.PreferredSize.Height)+4,$bio.Font.Height+8)
        $teamSpace=[Math]::Max(80,($width-$banner199.Padding.Horizontal-$ageChip.Width-$actions.Width-([int]$numberLabel.Visible*$numberLabel.Width)-24))
        if ($bio.Text -and $bio.PreferredWidth -gt $teamSpace) {
            $teamHeight=[Windows.Forms.TextRenderer]::MeasureText($bio.Text,$bio.Font,[Drawing.Size]::new($teamSpace,10000),[Windows.Forms.TextFormatFlags]::WordBreak).Height
            $identityBar.Height=[Math]::Max($identityBar.Height,[Math]::Min(2*$bio.Font.Height+16,$teamHeight+12))
        }
        $banner199.Height=$nameBand.Height+$identityBar.Height+$banner199.Padding.Vertical
        foreach ($plate110 in $plates110) { $plate110.Visible=$false }
        foreach ($pool13 in $metricPools13.Values) { foreach ($item13 in $pool13) { $item13.Visible=$false } }
        $profileTitle110.Visible=$false
        $valueTitle110.Visible=$false
        if ($script:compactCard -or $script:collapsed209) {
            $bioArea.Height=0
            if ($script:focusCard -or $script:collapsed209) {
                $historyBand207.Height=0
                $header.Height=$banner199.Height+$headerText.Padding.Vertical
                return
            }
        } else {
        $gap=[int][Math]::Max(4.0,0.46*$fontPixels)
        $wide=$width -ge 82*$fontPixels
        $triptych=$wide -and $width -ge 117*$fontPixels -and $warLine.Visible -and $highlightCaption.Visible
        $profileTitle110.Visible=$true
        $canExpand206=$profileTitle110.Tag -and $profileTitle110.Tag.More
        $profileTitle110.Text=if (!$canExpand206) { 'PLAYER PROFILE' } elseif ($script:profileOpen206) { 'PLAYER PROFILE    − Less' } else { 'PLAYER PROFILE    + More' }
        $profileTitle110.Cursor=if ($canExpand206) { [Windows.Forms.Cursors]::Hand } else { [Windows.Forms.Cursors]::Default }
        $profileTitle110.BackColor=$script:theme19.Canvas
        $profileTitle110.ForeColor=$script:theme19.BlueInk
        $valueTitle110.Visible=$warLine.Visible
        $valueTitle110.BackColor=$script:theme19.History
        $valueTitle110.ForeColor=$script:theme19.HistoryInk
        foreach ($head217 in @($highlightCaption,$profileTitle110,$valueTitle110)) {
            $head217.Accent217=Mix-Club191 $status.BackColor $head217.ForeColor 0.42
            $head217.Invalidate()
        }
        $seasonHighlight.BackColor=Mix-Club191 $script:theme19.Highlight $script:theme19.Canvas 0.23
        $highlightCaption.BackColor=$seasonHighlight.BackColor
        $leagueSummary.BackColor=$seasonHighlight.BackColor
        $warLine.BackColor=Mix-Club191 $script:theme19.History $script:theme19.Canvas 0.18
        $valueTitle110.BackColor=$warLine.BackColor
        $plates110[0].BackColor=$seasonHighlight.BackColor
        $plates110[1].BackColor=$script:theme19.Canvas
        $plates110[2].BackColor=$warLine.BackColor
        foreach ($surface202 in $plates110) { $surface202.ForeColor=$script:theme19.Text }
        $inset202=[int][Math]::Max(4.0,0.45*$fontPixels)
        $bioArea.BackColor=$script:theme19.Canvas
        $physicalRow.BackColor=$script:theme19.Canvas
        $datesRow.BackColor=$script:theme19.Canvas
        $collegeRow.BackColor=$script:theme19.Canvas
        foreach ($award110 in $awardControls.Values) {
            $award110.Panel.BackColor=$script:theme19.Canvas
            $award110.Panel.ForeColor=$script:theme19.Text
            $award110.Icon.BackColor=$script:theme19.Canvas
            $award110.Caption.BackColor=$script:theme19.Canvas
            $award110.Caption.ForeColor=$script:theme19.Text
        }
        if ($warLine.Visible) {
            # Use the existing formatted values, including partial coverage and tied peaks.
            $body110=([string]$warLine.Tag) -replace '^(Career through \d{4}|Full career)\s+',''
            $warLine.Text=$body110 -replace '\s+·\s+',([Environment]::NewLine)
            $warLine.Font=$valueFont110
        }
        $leftWidth=if ($triptych) { [int](0.32*($width-2*$gap)) } elseif ($wide) { [int](0.42*($width-$gap)) } else { $width }
        $rightWidth=if ($triptych) { [int](0.25*($width-2*$gap)) } else { $leftWidth }
        $leftBottom=0
        $bottom110=0
        $blocks110=if ($triptych) { 'stats','profile','value','awards' } else { 'stats','value','profile','awards' }
        foreach ($block in $blocks110) {
            $x=0
            $span=$width
            $plateIndex110=-1
            $top=$bottom110
            if ($block -eq 'stats') {
                if (!$highlightCaption.Visible) { continue }
                $plateIndex110=0
                $span=$leftWidth
                $parts=@($highlightCaption,$leagueSummary,$seasonHighlight)
            } elseif ($block -eq 'value') {
                if (!$warLine.Visible) { continue }
                $plateIndex110=2
                $span=$rightWidth
                if ($triptych) { $x=$width-$span; $top=0 }
                $parts=@($valueTitle110,$warLine)
            } elseif ($block -eq 'profile') {
                $plateIndex110=1
                if ($wide -and $leftBottom -gt 0) { $top=0; $x=$leftWidth+$gap }
                $span=$width-$x
                if ($triptych) { $span-=$rightWidth+$gap }
                $parts=@($profileTitle110,$physicalRow,$datesRow,$facts,$summary,$storyNav222,$featured221,$storyLine,$collegeRow)
            } else {
                if ($triptych) {
                    foreach ($plate110 in $plates110) { $plate110.Height=$bottom110-2*$gap }
                    $visible217=@($metricPools13['career'] | Where-Object { $_.Visible })
                    if ($visible217.Count) {
                        $end217=($visible217 | Measure-Object -Property Bottom -Maximum).Maximum
                        $shift217=[int][Math]::Floor([Math]::Max(0.0,($plates110[2].Bottom-$gap-$end217)/2.0))
                        foreach ($v217 in $visible217) { $v217.Top+=$shift217 }
                    }
                }
                $parts=@()
            }
            if ($plateIndex110 -ge 0) {
                $top+=$gap
                $start110=$top
                $outerX202=$x
                $outerWidth202=$span
                $x+=$inset202
                $span-=2*$inset202
                $top+=$gap
            }
            foreach ($label in $parts) {
                if (!$label.Visible) { continue }
                if ($label -eq $leagueSummary -or $label -eq $warLine) {
                    $used13=Place-CardMetrics13 $label $x $top $span
                    if ($used13 -gt 0) { $top+=$used13; continue }
                }
                $label.Width=$span
                if ($label -eq $collegeRow) {
                    $available=$span-$collegeRow.Padding.Horizontal-$collegeCaption.PreferredWidth-8
                    $collegeDescription.MaximumSize=[Drawing.Size]::new([Math]::Max(40,$available),0)
                }
                if ($label -eq $physicalRow -or $label -eq $datesRow) {
                    foreach ($pair in $label.Controls) {
                        $capWidth=$pair.Controls[0].PreferredWidth
                        $pair.Controls[1].MaximumSize=[Drawing.Size]::new([Math]::Max(40,($span-$capWidth-48)),0)
                    }
                }
                $height=$label.GetPreferredSize([Drawing.Size]::new($span,0)).Height
                $label.SetBounds($x,$top,$span,$height)
                $top+=$height
            }
            if ($plateIndex110 -ge 0) {
                $top+=$gap
                $plate110=$plates110[$plateIndex110]
                $plate110.SetBounds($outerX202,$start110,$outerWidth202,($top-$start110))
                $plate110.Visible=$true
                $top+=$gap
                if ($block -ne 'profile') { $leftBottom=$top }
            }
            $bottom110=[Math]::Max([int]$top,[int]$bottom110)
        }
        $bioArea.Height=$bottom110

        }
    # Measure the existing controls, independent of their previous row widths.
    $bandWidth207=[Math]::Max(1,($headerText.ClientSize.Width-$headerText.Padding.Horizontal))
    $historyBand207.BackColor=$script:theme19.Canvas
    $honorH207=0
    $uniformH207=0
    $honorNeed207=0
    $joint207=$false
    $uniformW207=$bandWidth207
    $gap207=[int][Math]::Max(4.0,$fontPixels*0.4)
    if ($honors.Visible) {
        $honors.Padding=[Windows.Forms.Padding]::new(6,4,6,4)
        $seasonHonor.MaximumSize=[Drawing.Size]::new([Math]::Max(100,($bandWidth207-$honors.Padding.Horizontal-24)),0)
        $more14.FlatAppearance.BorderColor=$script:theme19.Border
        $more14.BackColor=Mix-Club191 $script:theme19.Canvas $script:theme19.Text 0.06
        $more14.FlatAppearance.MouseOverBackColor=Mix-Club191 $script:theme19.Canvas $script:theme19.Text 0.14
        $more14.ForeColor=$script:theme19.Text
        $honorNeed207=$honors.Padding.Horizontal+8
        foreach ($part207 in $honors.Controls) {
            if (!$part207.Visible) { continue }
            $honorNeed207+=$part207.GetPreferredSize([Drawing.Size]::Empty).Width+$part207.Margin.Horizontal
        }
        $honorH207=$honors.GetPreferredSize([Drawing.Size]::new($bandWidth207,0)).Height+4
    }
    if ($numberHistory.Visible) {
        $last207=$numberHistory.Controls.Count-1
        if ($last207 -ge 2 -and $numberHistory.Controls[$last207] -is [Windows.Forms.Label]) {
            $end207=$numberHistory.Controls[$last207]
            $title207=$numberHistory.Controls[0]
            $same207=$honors.Visible -and $awardPeriod.Visible -and ($awardPeriod.Text -eq $end207.Text)
            $periodW207=$end207.Width+20
            $full207=$numberHistory.Padding.Horizontal+$title207.Width+$title207.Margin.Horizontal+6
            $small207=$full207
            foreach ($tile207 in $numberHistory.Controls) {
                if ($tile207 -is [CareerNumberBadge]) {
                    $full207+=$tile207.TileWidth203($true)+$tile207.Margin.Horizontal
                    $small207+=$tile207.TileWidth203($false)+$tile207.Margin.Horizontal
                }
            }
            $space207=$bandWidth207-$honorNeed207-$gap207
            if (!$same207) { $space207-=$periodW207 }
            $joint207=$honors.Visible -and !$script:expanded14 -and ($space207 -ge $small207)
            $end207.Visible=!($joint207 -and $same207)
            if ($joint207) { $uniformW207=$bandWidth207-$honorNeed207-$gap207 }
            $room207=$uniformW207
            if ($end207.Visible) { $room207-=$periodW207 }
            $wide207=($full207 -le $room207)
            foreach ($tile207 in $numberHistory.Controls) {
                if ($tile207 -is [CareerNumberBadge]) { $tile207.Width=$tile207.TileWidth203($wide207) }
            }
            $used207=if ($wide207) { $full207 } else { $small207 }
            $end207.Margin=[Windows.Forms.Padding]::new([Math]::Max(8,($room207-$used207+8)),2,10,2)
        }
        $uniformH207=$numberHistory.GetPreferredSize([Drawing.Size]::new($uniformW207,0)).Height+3
    }
    if ($joint207) {
        $row207=[Math]::Max([int]$honorH207,[int]$uniformH207)
        $pad207=4+[int][Math]::Floor(($row207-$honorH207)/2)
        $honors.Padding=[Windows.Forms.Padding]::new(6,$pad207,6,4)
        $honors.SetBounds(0,0,$honorNeed207,$row207)
        $numberHistory.SetBounds(($honorNeed207+$gap207),0,$uniformW207,$row207)
        $historyBand207.Height=$row207
    } else {
        $honors.SetBounds(0,0,$bandWidth207,$honorH207)
        $numberHistory.SetBounds(0,$honorH207,$bandWidth207,$uniformH207)
        $historyBand207.Height=$honorH207+$uniformH207
    }
    $textHeight=$historyBand207.Height+$bioArea.Height+$banner199.Height+$headerText.Padding.Vertical
    # Artwork already uses aspect-fit within the docked header's client area.
    $header.Height=$textHeight
    } finally { $script:inHeaderLayout=$false }
}
# Measure after WinForms finishes docking images at the new width.
$headerText.Add_SizeChanged({
    $widthNow=$headerText.ClientSize.Width
    if ($widthNow -eq $script:lastHeaderWidth) { return }
    $script:lastHeaderWidth=$widthNow
    if ($script:headerMeasurePending -or !$form.IsHandleCreated) { return }
    $script:headerMeasurePending=$true
    [void]$form.BeginInvoke([Action]{
        $script:headerMeasurePending=$false
        if (!$form.IsDisposed -and $bio.Visible) {
            Resize-CardHeader
            $header.PerformLayout()
        }
    })
})

$uniform = New-Object CareerCardArtwork
$uniform.Dock='Right'
$uniform.SizeMode='Zoom'
$uniform.Width=$logo.Width
$uniform.Padding=[Windows.Forms.Padding]::new(6)
$uniform.BackColor=$script:theme19.Canvas
$uniform.AccessibleName='Home uniform'
$uniform.Visible=$false
$header.Controls.Add($uniform)
$uniform.SendToBack()

function Find-HomeUniform($base,$save,$assetSave,$year,$aliases,$playerName) {
    $names=@($aliases | Where-Object { $_ } | ForEach-Object { ($_ -replace '[^\p{L}\p{Nd}]','').ToLowerInvariant() } | Select-Object -Unique)
    $who=($playerName -replace '[^\p{L}\p{Nd}]','').ToLowerInvariant()
    $hits=@{}
    foreach ($dir in 'Uniforms','TeamUniforms','Team Uniforms','Jerseys','PlayerUniforms') {
        $root=Join-Path $base $dir
        foreach ($scopeName in (@($save,$assetSave,"MLB-$year","$year",'') | Select-Object -Unique)) {
            $parent=if ($scopeName) { Join-Path $root $scopeName } else { $root }
            foreach ($sub in 'Home','') {
                $path=if ($sub) { Join-Path $parent $sub } else { $parent }
                if (![IO.Directory]::Exists($path)) { continue }
                foreach ($file in [IO.Directory]::EnumerateFiles($path)) {
                    if ([IO.Path]::GetExtension($file) -notmatch '^\.(png|jpe?g|bmp|gif)$') { continue }
                    $stem=[IO.Path]::GetFileNameWithoutExtension($file).ToLowerInvariant()
                    if ($stem -match 'away|road|alternate|throwback') { continue }
                    $years=@([regex]::Matches($stem,'(?<!\d)(?:18|19|20)\d{2}(?!\d)') | ForEach-Object { [int]$_.Value })
                    if ($years.Count -gt 2 -or ($years.Count -and ($year -lt $years[0] -or $year -gt $years[-1]))) { continue }
                    $key=($stem -replace '(?:18|19|20)\d{2}|uniform|jersey|home|[^\p{L}\p{Nd}]','')
                    $personal=$false
                    if ($names -notcontains $key) {
                        if (!$who -or !(($names | Where-Object { $key -in @("$who$_","$_$who") }) -or ($key -eq $who -and $scopeName -eq $save))) { continue }
                        $personal=$true
                    }
                    $score=20*[int]$personal+8*[int]($scopeName -eq $save)+4*[int]($years.Count -gt 0)+2*[int]($sub -eq 'Home' -or $stem -match 'home')+[int][bool]$scopeName
                    if (!$hits.ContainsKey($file) -or $score -gt $hits[$file]) { $hits[$file]=$score }
                }
            }
        }
    }
    $ranked=@($hits.GetEnumerator() | Sort-Object Value -Descending)
    if ($ranked.Count -eq 1 -or ($ranked.Count -gt 1 -and $ranked[0].Value -gt $ranked[1].Value)) { return $ranked[0].Key }
}
function Clear-Brand {
    $script:era192=$null
    $script:rawPrimary192=$null
    $script:rawAccent192=$null
    $oldUniform=$uniform.Image
    $uniform.Image=$null
    $uniform.Visible=$false
    if ($oldUniform) { $oldUniform.Dispose() }
    $live.Tag = [Drawing.Color]::FromArgb(75,100,88)
    $img = $logo.Image
    $logo.Image = $null
    $logo.Visible = $false
    if ($img) { $img.Dispose() }
    $status.BackColor = [Drawing.Color]::FromArgb(14,42,77)
    $status.ForeColor = [Drawing.Color]::White
    $headerText.BackColor = $script:theme19.Canvas
    $headerText.Padding = [Windows.Forms.Padding]::Empty
}
function Get-TeamCode($code) {
    $aliases = @{ NYY='NYA'; NYM='NYN'; LAD='LAN'; LAA='LAA'; SFG='SFN'; SF='SFN'; SD='SDN'; SDP='SDN'; CHC='CHN'; CHW='CHA'; CWS='CHA'; STL='SLN'; KC='KCA'; KCR='KCA'; TB='TBA'; TBR='TBA'; WSH='WAS'; WSN='WAS' }
    if ($aliases.ContainsKey($code)) { return $aliases[$code] }
    return $code.ToUpperInvariant()
}
function Find-TeamOffset($data,$year,$codes,$recordIds,$requireClub) {
    if (!$data -or $data.Length % 1000) { return -1 }
    $hits = @(for ($at=0; $at -lt $data.Length; $at+=1000) {
        if ([BitConverter]::ToUInt16($data,$at+50) -ne $year) { continue }
        $code = [Text.Encoding]::ASCII.GetString($data,$at+64,3).Trim([char]0,[char]32)
        if (!$code) { continue }
        if ($requireClub -and (Get-TeamCode $code) -notin $codes) { continue }
        if ($recordIds) {
            for ($slot=0; $slot -lt 50; $slot++) {
                $num = [string][BitConverter]::ToUInt16($data,$at+101+2*$slot)
                if ($recordIds.ContainsKey($num)) { $at; break }
            }
        } elseif ((Get-TeamCode $code) -in $codes) { $at }
    })
    if ($hits.Count -eq 1) { return $hits[0] }
    return -1
}
function Set-TeamBrand($folder,$year,$codes,$records,$requireClub,$playerName) {
    Clear-Brand
    try {
        $saveDir = [IO.DirectoryInfo]::new($folder)
        $seasons = $saveDir.Parent.FullName
        $base = $script:apcRoot
        $active = [IO.File]::ReadAllBytes((Join-Path $folder 'Teamdata'))
        $at = Find-TeamOffset $active $year $codes $records $requireClub
        if ($at -lt 0 -and $requireClub) { $at = Find-TeamOffset $active $year $codes $null }
        $data = $active
        $assetSave = $saveDir.Name
        if ($at -lt 0 -and $codes.Count -eq 1) {
            foreach ($sub in @("MLB-$year","BB$year","$year","BB$year.zip")) {
                $src = Join-Path $seasons $sub
                if ([IO.Directory]::Exists($src)) {
                    $file = Join-Path $src 'Teamdata'
                    if (![IO.File]::Exists($file)) { continue }
                    $data = [IO.File]::ReadAllBytes($file)
                } elseif ([IO.File]::Exists($src) -and $sub.EndsWith('.zip')) {
                    $zip = [IO.Compression.ZipFile]::OpenRead($src)
                    try {
                        $entry = $zip.Entries | Where-Object { $_.Name -ieq 'Teamdata' } | Select-Object -First 1
                        if (!$entry) { continue }
                        $ms = New-Object IO.MemoryStream
                        $stream = $entry.Open()
                        try { $stream.CopyTo($ms); $data = $ms.ToArray() } finally { $stream.Dispose(); $ms.Dispose() }
                    } finally { $zip.Dispose() }
                } else { continue }
                $at = Find-TeamOffset $data $year $codes $null
                if ($at -ge 0) { $assetSave = [IO.Path]::GetFileNameWithoutExtension($sub); break }
            }
        }
        if ($at -lt 0) { return }
        $fill = [Drawing.Color]::FromArgb($data[$at+60],$data[$at+61],$data[$at+62])
        $accent = [Drawing.Color]::FromArgb($data[$at+56],$data[$at+57],$data[$at+58])
        $status.BackColor = $fill
        $lum = 0.0
        $weights = @(0.2126,0.7152,0.0722)
        $channels = @($fill.R,$fill.G,$fill.B)
        for ($i=0;$i -lt 3;$i++) {
            $v = $channels[$i]/255.0
            if ($v -le 0.04045) { $v /= 12.92 } else { $v = [Math]::Pow(($v+0.055)/1.055,2.4) }
            $lum += $weights[$i]*$v
        }
        $status.ForeColor = if ($lum -gt 0.179) { [Drawing.Color]::Black } else { [Drawing.Color]::White }
        $headerText.BackColor = $script:theme19.Canvas
        $live.Tag = $accent
        $headerText.Padding = [Windows.Forms.Padding]::new(4,0,0,3)
        $name = [Text.Encoding]::Default.GetString($data,$at+67,20).Trim([char]0,[char]32)
        $city=[Text.Encoding]::Default.GetString($data,$at,15).Trim([char]0,[char]32)
        $club=[Text.Encoding]::Default.GetString($data,$at+15,15).Trim([char]0,[char]32)
        $code=[Text.Encoding]::Default.GetString($data,$at+64,3).Trim([char]0,[char]32)
        $script:rawPrimary192=$fill
        $script:rawAccent192=$accent
        $script:era192=Find-ClubEra192 $code $year $city
        $aliases=@($code,(Get-TeamCode $code),"$city $club")
        if ($club -and $club -ne $city) { $aliases+=$club }
        try {
            $kit=$null
            if ([object]::ReferenceEquals($data,$active)) {
                $manager=Join-Path $folder 'BBManager'
                if ([IO.File]::Exists($manager)) {
                    $inputFile=[IO.File]::Open($manager,'Open','Read','ReadWrite')
                    try {
                        $offset=[long]($at/1000)*20000+19779
                        if ($inputFile.Length -ge $offset+30) {
                            $inputFile.Position=$offset
                            $field=New-Object byte[] 30
                            if ($inputFile.Read($field,0,30) -eq 30) {
                                $assigned=[Text.Encoding]::Default.GetString($field).Trim([char]0,[char]32)
                                if ($assigned -match '^[^\\/:*?"<>|\x00-\x1f]+\.(png|jpe?g|gif|bmp)$') {
                                    $root=Join-Path $base 'Uniforms'
                                    foreach ($directory in @((Join-Path $root $saveDir.Name),$root)) {
                                        $candidate=Join-Path $directory $assigned
                                        if ([IO.File]::Exists($candidate)) { $kit=$candidate; break }
                                    }
                                }
                            }
                        }
                    } finally { $inputFile.Dispose() }
                }
            }
            if (!$kit) { $kit=Find-HomeUniform $base $saveDir.Name $assetSave $year $aliases $playerName }
            if ($kit) {
                $srcImage=[Drawing.Image]::FromFile($kit)
                try { $uniform.Image=[Drawing.Bitmap]::new($srcImage) } finally { $srcImage.Dispose() }
                $uniform.Visible=$showUniform.Checked
            }
        } catch { $uniform.Visible=$false }
        if ($name -notmatch '^.+\.(jpg|jpeg|png|gif|bmp)$' -or [IO.Path]::GetFileName($name) -ne $name) { return }
        foreach ($dir in @('TeamLogos','Logos','Team Logos')) {
            $root = Join-Path $base $dir
            foreach ($parent in @((Join-Path $root $assetSave),$root)) {
                $path = Join-Path $parent $name
                if (![IO.File]::Exists($path)) { continue }
                try {
                    $img = [Drawing.Image]::FromFile($path)
                    try { $logo.Image = [Drawing.Bitmap]::new($img) } finally { $img.Dispose() }
                    $logo.Visible = $true
                    return
                } catch { continue }
            }
        }
    } catch { return }
}
# Cross-era roster assignment affects the logo only. Keep any existing
# historical image until the assigned asset has decoded successfully.
function Set-CrossEraLogo194($save194,$year194,$records194) {
    try {
        if (!$records194 -or $records194.Count -ne 1) { return }
        $id194=[int](@($records194.Keys)[0])
        if ($id194 -le 0) { return }
        $dir194=[IO.DirectoryInfo]::new($save194)
        $bytes194=[IO.File]::ReadAllBytes((Join-Path $save194 'Teamdata'))
        if (!$bytes194.Length -or ($bytes194.Length % 1000)) { return }
        $match194=-1
        for ($i194=0;$i194 -lt $bytes194.Length;$i194+=1000) {
            $abbr194=[Text.Encoding]::ASCII.GetString($bytes194,$i194+64,3).Trim([char]0,[char]32)
            if (!$abbr194) { continue }
            for ($j194=0;$j194 -lt 50;$j194++) {
                if ([BitConverter]::ToUInt16($bytes194,$i194+101+2*$j194) -ne $id194) { continue }
                if ($match194 -ge 0) { return }
                $match194=$i194
                break
            }
        }
        if ($match194 -lt 0 -or [BitConverter]::ToUInt16($bytes194,$match194+50) -eq $year194) { return }
        $file194=[Text.Encoding]::Default.GetString($bytes194,$match194+67,20).Split([char]0)[0].Trim()
        if ($file194 -notmatch '^[^\\/:*?"<>|\x00-\x1f]+\.(png|jpe?g|gif|bmp)$') { return }
        foreach ($local194 in @($true,$false)) {
            foreach ($folder194 in 'TeamLogos','Logos','Team Logos') {
                $root194=Join-Path $script:apcRoot $folder194
                if ($local194) { $root194=Join-Path $root194 $dir194.Name }
                $path194=Join-Path $root194 $file194
                if (![IO.File]::Exists($path194)) { continue }
                try {
                    $src194=[Drawing.Image]::FromFile($path194)
                    try { $copy194=[Drawing.Bitmap]::new($src194) } finally { $src194.Dispose() }
                } catch { continue }
                $old194=$logo.Image
                $logo.Image=$copy194
                $logo.Visible=$true
                if ($old194) { $old194.Dispose() }
                return
            }
        }
    } catch { return }
}
function Clear-Portrait {
    $previous = $portrait.Image
    $portrait.Image = $null
    $portrait.Visible = $false
    if ($previous) { $previous.Dispose() }
}

$photoIndexes = @{}
function Get-PhotoIndex($directory) {
    $stamp = [IO.Directory]::GetLastWriteTimeUtc($directory)
    $cached = $photoIndexes[$directory]
    if ($cached -and $cached.Stamp -eq $stamp) { return $cached.Files }
    $files = @{}
    foreach ($path in [IO.Directory]::EnumerateFiles($directory)) {
        if ([IO.Path]::GetExtension($path) -notin '.jpg','.jpeg','.png','.bmp') { continue }
        $key = Convert-NameKey ([IO.Path]::GetFileNameWithoutExtension($path))
        if ($files.ContainsKey($key)) { $files[$key] = $null } else { $files[$key] = $path }
    }
    $photoIndexes[$directory] = @{ Stamp = $stamp; Files = $files }
    return $files
}

function Show-PhotoFile($path) {
    try {
        $sourceImage = [Drawing.Image]::FromFile($path)
        try { $portrait.Image = [Drawing.Bitmap]::new($sourceImage) }
        finally { $sourceImage.Dispose() }
        $portrait.Visible = $true
        return $true
    } catch { return $false }
}
function Set-PlayerPortrait($folder,$year,$player,$id,$multipleYears,$multiplePeople,$recordMap) {
    Clear-Portrait
    $root = Join-Path $script:apcRoot 'PlayerPhotos'
    $save = [IO.Path]::GetFileName($folder.TrimEnd([char]92,[char]47))
    $recordFiles = @($recordMap.Values |
        Where-Object { $_ -match '^[^\\/:*?"<>|]+\.(jpg|jpeg|bmp|png|gif)$' } | Sort-Object -Unique)
    if ($recordFiles.Count -eq 1 -and (!$multiplePeople -or $recordMap.Count -eq 1)) {
        $fileName = $recordFiles[0]
        foreach ($parent in @((Join-Path $root $save),$root)) {
            $assignedPath = Join-Path $parent $fileName
            if ([IO.File]::Exists($assignedPath) -and (Show-PhotoFile $assignedPath)) { return }
        }
    }
    $directories = @()
    if (!$multipleYears) { $directories += $save }
    $directories += @("MLB-$year","BB$year","$year")
    $keys = @((Convert-NameKey $id))
    if (!$multiplePeople) { $keys += Convert-NameKey $player }
    foreach ($subdir in ($directories | Select-Object -Unique)) {
        $directory = Join-Path $root $subdir
        if (![IO.Directory]::Exists($directory)) { continue }
        try { $files = Get-PhotoIndex $directory } catch { continue }
        foreach ($key in $keys) {
            $path = $files[$key]
            if (!$path) { continue }
            if (Show-PhotoFile $path) { return }
        }
    }
}
function Show-HeadingWait($token,$player) {
    if ($script:verifiedWindow -eq $token -and $script:lastKey) { return }
    if ($script:waitingWindow -ne $token) {
        Clear-Card "Loading $player…"
        $script:waitingWindow=$token
        $script:waitStart=[DateTime]::UtcNow
    } elseif (([DateTime]::UtcNow-$script:waitStart).TotalSeconds -ge 4) {
        $status.Text="Move this window to reveal the team name on the APC card."
    }
}
function Clear-Card($message) {
    $insightLine.Tag=$null
    $script:nickPlayerId=''
    $nickChip.Text=''
    $nickChip.Visible=$false
    $seasonTips.SetToolTip($nickChip,'')
    $seasonTips.SetToolTip($status,'')
    $grid.PinTotal($null)
    $script:gridReady=$false
    $layoutButton.Visible=$false
    $splitButton285.Visible=$false
    $script:trend293=$null
    $script:targets292=$null
    $script:progress290=$null
    $script:pending122=$null
    $script:war2102=$null
    $script:splitContext285=$null
    $txPanel.Visible=$false
    $grid.Visible=$true
    if ($null -ne $script:heatLegend198) { $heatLegend198.Visible=$false }
    $script:statView=$null
    foreach ($pool13 in $metricPools13.Values) { foreach ($item13 in $pool13) { $item13.Visible=$false } }
    $leagueSummary.Visible=$false
    $warLine.Visible=$false
    $seasonHighlight.Visible=$false
    $script:seasonIconCount=0
    $seasonAwards.Visible=$false
    $script:verifiedWindow=''
    $script:waitingWindow=''
    $grid.ColumnHeadersVisible=$false
    $script:verifiedReplay = $null
    $script:jerseyKey = $null
    if ($grid.Rows.Count) { $grid.Rows.Clear() }
    $script:lastKey = ''
    Clear-Portrait
    Clear-Brand
    if ($script:identity) { Sync-Club191 }
    $script:boardAvailable15=$false
    $live.Visible = $false
    $replay.Visible = $false
    $replayOnly.Visible=$false
    $showStory.Visible=$false
    foreach ($part in @($physicalRow,$datesRow,$highlightCaption,$seasonHonor)) { $part.Visible=$false }
    $storyNav222.Visible=$false
    $featured221.Visible=$false
    $featured221.Text=''
    $featured221.Tag=$null
    $seasonTips.SetToolTip($featured221,'')
    $storyLine.Visible = $false
    $collegeRow.Visible = $false
    $positionBadge.Visible = $false
    $facts.Visible = $false
    $numberLabel.Visible = $false
    foreach ($plate110 in $plates110) { $plate110.Visible=$false }
    $profileTitle110.Visible=$false
    $valueTitle110.Visible=$false
    $bioArea.Height=0
    $banner199.Height=$nameBand.Height+$banner199.Padding.Vertical
    $header.Height = $banner199.Height
    $script:identity = ''
    $byTeam.Visible=$false
    $switchPost.Visible=$false
    foreach ($button in $buttons.Values) { $button.Visible = $false }
    $scope.Visible = $false
    $bio.Text = ''
    $identityBar.Visible = $false
    $summary.Visible = $false
    $numberHistory.Visible=$false
    $numberHistory.Tag=$null
    $historyBand207.Height=0
    $toggle209.Enabled=$false
    $more14.Visible=$false
    $seasonHonor.Tag=$null
    $honors.Visible = $false
    $details.Visible = $false
    $web.Visible = $false
    $status.Font=$statFont
    $seasonTips.SetToolTip($status,'')
    $status.Text = $message
}
function Convert-NameKey([string]$name) {
    $name.Normalize([Text.NormalizationForm]::FormD).ToLowerInvariant() -replace '[^\p{L}\p{Nd}]',''
}
# Only propose a senior candidate when a separate junior is indexed.
# The caller still requires the historical APC stat line to agree.
function Get-Senior276($name276,$year276,$index276) {
    if ($name276 -notmatch '(?i)^(.+?)[ ,]+(?:sr\.?|senior)\s*$') { return }
    $base276=Convert-NameKey $Matches[1]
    $key276="$year276|$base276"
    $jrKey276=$key276+'jr'
    if (!$index276.ContainsKey($key276) -or !$index276.ContainsKey($jrKey276)) { return }
    $both276=$index276[$key276]
    $jr276=$index276[$jrKey276]
    if ($both276.Count -ne 2 -or $jr276.Count -ne 1) { return }
    $other276=@(foreach ($c276 in $both276) {
        if ($c276[0] -ne $jr276[0][0]) { ,$c276 }
    })
    if ($other276.Count -eq 1) { return ,$other276[0] }
}

# Prepare the existing roster index on an isolated runspace. Never wait for it on a card lookup.
function Start-Roster126 {
    if ($script:rosterJob126 -or $script:recordStamp -or $script:rosterAttempt126) { return }
    $worker126=$null
    try {
        $dir126=Read-ApcSeason $script:apcRoot
        if (!$dir126 -or ![IO.File]::Exists([IO.Path]::Combine($dir126,'BBPLAYER'))) { return }
        $script:rosterAttempt126=$true
        $source126='param($folder126); $ErrorActionPreference="Stop"'+"`n"
        foreach ($fn126 in 'Convert-NameKey','Get-PlayerYears') {
            $source126+="function $fn126 {`n$((Get-Command $fn126).Definition)`n}`n"
        }
        $worker126=[PowerShell]::Create()
        [void]$worker126.AddScript($source126+'[void](Get-PlayerYears $folder126 ""); @{Stamp=$script:recordStamp;Bytes=$script:replayBytes;Names=$script:recordYears}').AddArgument($dir126)
        $script:rosterJob126=@{Worker=$worker126;Handle=$worker126.BeginInvoke()}
        Write-LoadTime 'Roster preparation started'
    } catch {
        if ($worker126) { $worker126.Dispose() }
        Write-Verbose 'Roster preparation deferred'
    }
}
function Receive-Roster126 {
    $job126=$script:rosterJob126
    if (!$job126 -or !$job126.Handle.IsCompleted) { return }
    $script:rosterJob126=$null
    try {
        $result126=$job126.Worker.EndInvoke($job126.Handle)
        if ($script:recordStamp -or $job126.Worker.HadErrors -or $result126.Count -ne 1) { return }
        $row126=$result126[0]
        $dir126=Read-ApcSeason $script:apcRoot
        $file126=[IO.FileInfo]::new([IO.Path]::Combine($dir126,'BBPLAYER'))
        if (!$file126.Exists -or $row126.Stamp -ne "$($file126.FullName)|$($file126.Length)|$($file126.LastWriteTimeUtc.Ticks)") { return }
        $script:replayBytes=$row126.Bytes
        $script:recordYears=$row126.Names
        $script:recordStamp=$row126.Stamp
        Write-LoadTime 'Roster index ready'
    } catch { Write-Verbose 'Using on-demand roster lookup' }
    finally { $job126.Worker.Dispose() }
}

function Get-PlayerYears($folder,$key) {
    $file = Get-Item -LiteralPath (Join-Path $folder 'BBPLAYER') -ErrorAction Stop
    $stamp = "$($file.FullName)|$($file.Length)|$($file.LastWriteTimeUtc.Ticks)"
    if ($script:recordStamp -ne $stamp) {
        $bytes = [IO.File]::ReadAllBytes($file.FullName)
        $after=[IO.FileInfo]::new($file.FullName)
        if (!$bytes.Length -or $bytes.Length % 1200 -or $bytes.Length -ne $file.Length -or
            $after.Length -ne $bytes.Length -or $after.LastWriteTimeUtc.Ticks -ne $file.LastWriteTimeUtc.Ticks) {
            throw 'Roster is being updated. Retrying automatically.'
        }
        $names = @{}
        for ($i = 0; $i -lt $bytes.Length; $i += 1200) {
            $last = [Text.Encoding]::Default.GetString($bytes,$i,15).Trim([char]0,[char]32)
            $first = [Text.Encoding]::Default.GetString($bytes,$i+15,15).Trim([char]0,[char]32)
            $y = [BitConverter]::ToUInt16($bytes,$i+49)
            if (!$last -or $y -lt 1800 -or $y -gt 2199) { continue }
            $k = Convert-NameKey "$first $last"
            if (!$names.ContainsKey($k)) { $names[$k] = @{} }
            $yearKey = [string]$y
            if (!$names[$k].ContainsKey($yearKey)) { $names[$k][$yearKey] = @{} }
            $recordNumber = [int]($i / 1200) + 1
            $photoFile = [Text.Encoding]::Default.GetString($bytes,$i+1091,30).Split([char]0)[0].Trim()
            $names[$k][$yearKey][[string]$recordNumber] = $photoFile
        }
        $script:replayBytes = $bytes
        $script:recordYears = $names
        $script:recordStamp = $stamp
    }
    if ($script:recordYears.ContainsKey($key)) { $script:recordYears[$key].Keys }
}
. (Join-Path $PSScriptRoot 'CardHeading.ps1')
function Find-Roster273([byte[]]$data273,$numbers273,[string]$label273) {
    if (!$data273 -or $data273.Length % 1000) { return }
    $want273=Convert-NameKey $label273
    if (!$want273) { return }
    $aliases273=@{'newyorka'='NYA';'newyorkn'='NYN';'chicagoa'='CHA';'chicagon'='CHN';'losangelesn'='LAN';'losangelesa'='LAA'}
    $code273=$aliases273[$want273]
    if (!$code273 -and $want273 -match '^[a-z]{2,3}$') { $code273=Get-TeamCode $want273 }
    $allowed273=@{}
    foreach ($num273 in $numbers273) { if ([int]$num273 -gt 0) { $allowed273[[string]$num273]=$true } }
    $seen273=@{}
    for ($t273=0; $t273 -lt $data273.Length; $t273+=1000) {
        $city273=[Text.Encoding]::Default.GetString($data273,$t273,15).Split([char]0)[0].Trim()
        $nick273=[Text.Encoding]::Default.GetString($data273,$t273+15,15).Split([char]0)[0].Trim()
        $raw273=[Text.Encoding]::ASCII.GetString($data273,$t273+64,3).Trim([char]0,[char]32)
        $base273=$city273 -replace '\s*\([AN]\)$',''
        $labels273=@((Convert-NameKey $city273),(Convert-NameKey $nick273),(Convert-NameKey "$city273 $nick273"),(Convert-NameKey "$base273 $nick273"),(Convert-NameKey $base273))
        if ($want273 -notin $labels273 -and !($code273 -and $raw273 -and (Get-TeamCode $raw273) -eq $code273)) { continue }
        for ($slot273=0;$slot273 -lt 50;$slot273++) {
            $n273=[string][BitConverter]::ToUInt16($data273,$t273+101+2*$slot273)
            if ($allowed273.ContainsKey($n273)) { $seen273[$n273]=$true }
        }
    }
    return $seen273.Keys
}
function Get-ReplayRecord($folder,$numbers,$roster) {
    if ($numbers.Count -eq 1) { return [int]$numbers[0] }
    if (!$numbers.Count -or !$roster) { return }
    $teamFile126=[IO.FileInfo]::new([IO.Path]::Combine($folder,'Teamdata'))
    $match126="$($teamFile126.FullName)|$($teamFile126.Length)|$($teamFile126.LastWriteTimeUtc.Ticks)|$($numbers -join ',')|$roster"
    if ($null -ne $teamMatches126 -and $teamMatches126.ContainsKey($match126)) { return $teamMatches126[$match126] }
    $teams=[IO.File]::ReadAllBytes($teamFile126.FullName)
    $found=@(Find-Roster273 $teams $numbers $roster)
    if ($found.Count -eq 1) {
        if ($null -ne $teamMatches126) { $teamMatches126[$match126]=[int]$found[0] }
        return [int]$found[0]
    }
}
function Find-Season273($records273,$bytes273,$kind273,$text273) {
    $parts273=@($text273 -split '[|]')
    if ($kind273 -eq 'identityBat') {
        if ($parts273.Count -ne 24) { return }
        $slots273=0,2,3,6
    } elseif ($kind273 -eq 'identityPitch') {
        if ($parts273.Count -ne 28) { return }
        $slots273=0,1,3,4
    } else { return }
    foreach ($slot273 in $slots273) { if ($parts273[$slot273] -notmatch '^\d{1,4}$') { return } }
    $v273=@(foreach ($slot273 in $slots273) { [int]$parts273[$slot273] })
    $hits273=@()
    foreach ($num273 in $records273) {
        $at273=([int]$num273-1)*1200
        if ($at273 -lt 0 -or $at273+1200 -gt $bytes273.Length) { return }
        if ($kind273 -eq 'identityBat') {
            if (!$v273[0] -or !$v273[1] -or $v273[2] -gt $v273[1] -or $v273[3] -gt $v273[2]) { return }
            if ([BitConverter]::ToUInt16($bytes273,$at273+932) -eq $v273[1] -and [BitConverter]::ToUInt16($bytes273,$at273+937) -eq $v273[2]) { $hits273+=$num273 }
        } else {
            if (!$v273[2] -or $v273[3] -gt $v273[2] -or ($v273[0]+$v273[1]) -gt $v273[2]) { return }
            if ($bytes273[$at273+524] -eq $v273[0] -and $bytes273[$at273+525] -eq $v273[1] -and $bytes273[$at273+516] -eq $v273[2]) { $hits273+=$num273 }
        }
    }
    if ($hits273.Count -eq 1) { return [string]$hits273[0] }
}

function Test-SeasonLine273($row273,$season273,$fields273,$expected273) {
    return ([string]$row273[0] -eq [string]$season273 -and ($row273[$fields273] -join '|') -eq $expected273)
}

function Find-ReplayLines($number,$candidates) {
            $start = ($number-1)*1200
            foreach ($line in $candidates) {
                if ($script:mode -eq 'batting') {
                    if ($line[5] -eq [BitConverter]::ToUInt16($script:replayBytes,$start+932) -and $line[7] -eq [BitConverter]::ToUInt16($script:replayBytes,$start+937)) { ,$line }
                } elseif ($line[4] -eq $script:replayBytes[$start+524] -and $line[5] -eq $script:replayBytes[$start+525] -and $line[8] -eq $script:replayBytes[$start+516]) { ,$line }
            }
}
# The open card owns the live strip. Read other stints only from the saved
# name/year bucket, requiring a unique match in both directions.
function Merge-Replay2912($parts,$kind) {
    function Rate2912($num,$den,$fmt) {
        if ($den -gt 0) { return ($num/[double]$den).ToString($fmt,[cultureinfo]::InvariantCulture) }
    }
    $pitch=$kind -eq 'pitching'
    $keys=if ($pitch) { 'G GS CG W L SV H R ER HR BB SO BF'.Split() } else { 'G AB H 2B 3B HR R RBI BB IBB SO HBP SH SF SB CS GIDP'.Split() }
    $sum=@{}
    foreach ($k in $keys) {
        $sum[$k]=0
        foreach ($p in $parts) {
            if ($null -eq $p[$k]) { $sum[$k]=$null; break }
            $sum[$k]+=[int]$p[$k]
        }
    }
    if ($pitch) {
        $outs=0
        $ab=0
        $known=$true
        foreach ($p in $parts) {
            $o=Get-ComparisonOuts $p.IP
            if ($null -eq $o) { return }
            $outs+=$o
            if ($null -ne $p.OppAB) { $ab+=$p.OppAB; continue }
            # Live APC cards give rounded BAA. Use only a uniquely recoverable denominator.
            $limit=$p.BF-$p.BB-$p.HBP
            $matchAB=0
            if ($p.H -gt 0 -and $p.Against -and $limit -le 5000) {
                for ($j=$p.H;$j -le $limit;$j++) {
                    if ([math]::Abs($p.H/[double]$j-[double]$p.Against) -le 0.000500001) {
                        if ($matchAB) { $matchAB=0; break }
                        $matchAB=$j
                    }
                }
            }
            if (!$matchAB) { $known=$false } else { $ab+=$matchAB }
        }
        $sum.IP='{0}.{1}' -f [math]::Floor($outs/3),($outs%3)
        $sum.ERA=Rate2912 (27*$sum.ER) $outs '0.00'
        $sum.WHIP=Rate2912 (3*($sum.H+$sum.BB)) $outs '0.000'
        $sum.'W-L%'=Rate2912 $sum.W ($sum.W+$sum.L) '.000'
        $sum.'SO/BB'=Rate2912 $sum.SO $sum.BB '0.00'
        if ($known) { $sum.Against=Rate2912 $sum.H $ab '.000' }
        foreach ($k in 'H','HR','BB','SO') { $sum[$k+'9']=Rate2912 (27*$sum[$k]) $outs '0.0' }
    } else {
        $sum.TB=$sum.H+$sum.'2B'+2*$sum.'3B'+3*$sum.HR
        $den=$sum.AB+$sum.BB+$sum.HBP+$sum.SF
        $on=$sum.H+$sum.BB+$sum.HBP
        $sum.BA=Rate2912 $sum.H $sum.AB '.000'
        $sum.OBP=Rate2912 $on $den '.000'
        $sum.SLG=Rate2912 $sum.TB $sum.AB '.000'
        if ($den -and $sum.AB) { $sum.OPS=Rate2912 ($on/[double]$den+$sum.TB/[double]$sum.AB) 1 '.000' }
    }
    return $sum
}

function Test-Complete2912($stints,$rows,$yr) {
    if ($stints.Count -lt 2 -or $stints.ContainsKey('Total')) { return $false }
    $seen=@{}
    foreach ($r in $rows) {
        if ($r[0] -ne $yr) { continue }
        $code=[string]$r[2]
        if ($seen.ContainsKey($code)) { return $false }
        $seen[$code]=$true
        if ($code -ne 'Total' -and !$stints.ContainsKey($code)) { return $false }
    }
    return ($seen.ContainsKey('Total') -and $seen.Count -eq ($stints.Count+1))
}

function Get-OtherStints2911($records,$lines,$selected,$activeClub,$records2104=$null) {
    $found=@{}
    if (!$selected -or !$activeClub -or $activeClub -eq 'Total' -or $records.Count -lt 2) { return $found }
    $owners=@{}
    foreach ($key2911 in $records) {
        $rec2911=[int]$key2911
        if ($rec2911 -lt 1 -or $rec2911*1200 -gt $script:replayBytes.Length) { return @{} }
        $hits2911=@(Find-ReplayLines $rec2911 $lines)
        if ($hits2911.Count -ne 1) { continue }
        $line2911=$hits2911[0]
        $club2911=[string]$line2911[2]
        if (!$club2911 -or $club2911 -eq 'Total') { continue }
        if ($script:mode -eq 'pitching' -and !$line2911[8]) { continue }
        if ($script:mode -eq 'batting' -and !$line2911[5]) { continue }
        if ($owners.ContainsKey($club2911)) { $owners[$club2911]=0 }
        else { $owners[$club2911]=$rec2911 }
    }
    if ($owners[$activeClub] -ne [int]$selected) { return $found }
    foreach ($club2911 in $owners.Keys) {
        if ($club2911 -eq $activeClub -or !$owners[$club2911]) { continue }
        $saved2911=Get-ReplayStats $script:replayBytes $owners[$club2911] $script:mode
        if ($saved2911.G -gt 0) { $found[$club2911]=$saved2911; if ($null -ne $records2104) { $records2104[$club2911]=$owners[$club2911] } }
    }
    return $found
}

function Get-FieldingRows($club,$number,$outsFile) {
    $outs = $null
    if ($outsFile) {
        $stream = [IO.File]::Open($outsFile.FullName,'Open','Read','ReadWrite')
        try {
            $stream.Position = ([long]$number-1)*5000+4317
            $block = New-Object byte[] 18
            if ($stream.Read($block,0,18) -eq 18) { $outs = $block }
        } finally { $stream.Dispose() }
    }
    $positions = 'P','C','1B','2B','3B','SS','LF','CF','RF'
    $bytes = $script:replayBytes
    for ($p=0; $p -lt 9; $p++) {
        $at = ($number-1)*1200+726+$p*10
        $games = [int]$bytes[$at]
        if (!$games) { continue }
        $po = [BitConverter]::ToUInt16($bytes,$at+1)
        $assists = [BitConverter]::ToUInt16($bytes,$at+3)
        $errors = [int]$bytes[$at+5]
        $chances = $po+$assists+$errors
        $r = @{Season='Replay';Team=$club;Pos=$positions[$p];G=$games;GS=[int]$bytes[$at+9];PO=$po;A=$assists;E=$errors;DP=[int]$bytes[$at+6];Ch=$chances}
        if ($p -eq 1) {
            $base=($number-1)*1200
            # Adjacent PB counters: 1028 is historical, 1029 is replay.
            $r.PB=[int]$bytes[$base+1029]
            $r.SB=[int]$bytes[$base+1017]
            $r.CS=[BitConverter]::ToUInt16($bytes,$base+1012)
            $attempts=$r.SB+$r.CS
            if ($attempts) { $r['CS%']=(100.0*$r.CS/$attempts).ToString('0.0',[cultureinfo]::InvariantCulture) }
        }
        if ($chances) { $r['Fld%'] = (($po+$assists)/[double]$chances).ToString('.000',[cultureinfo]::InvariantCulture) }
        $r['RF/G'] = (($po+$assists)/[double]$games).ToString('0.00',[cultureinfo]::InvariantCulture)
        if ($null -ne $outs) {
            $n = [BitConverter]::ToUInt16($outs,2*$p)
            $r.Inn = '{0}.{1}' -f [Math]::Floor($n/3),($n%3)
            if ($n) { $r['RF/9'] = (27*($po+$assists)/[double]$n).ToString('0.00',[cultureinfo]::InvariantCulture) }
        }
        $r
    }
}
function Get-DisplayRows($rows,[bool]$fielding) {
    # Preserve the original split order within each season and subtotal level.
    $buckets=@{}
    $seasonOrder=[Collections.ArrayList]::new()
    foreach ($line in $rows) {
        $season=[string]$line[0]
        if (!$buckets.ContainsKey($season)) {
            $buckets[$season]=@{}
            [void]$seasonOrder.Add($season)
        }
        $level=0
        if ($line[2] -eq 'Total') { $level=2 }
        if ($fielding -and $line[4] -eq 'OF') { $level++ }
        if (!$buckets[$season].ContainsKey($level)) { $buckets[$season][$level]=[Collections.ArrayList]::new() }
        [void]$buckets[$season][$level].Add($line)
    }
    foreach ($season in $seasonOrder) {
        foreach ($level in 0..3) {
            foreach ($line in $buckets[$season][$level]) { ,$line }
        }
    }
}
function Update-VisibleWins122($stamp122) {
    $pending=$script:pending122
    $script:pending122=$null
    if (!$pending -or !$replay.Checked -or $pending.Key -ne $script:lastKey -or
        $pending.Mode -ne $script:mode -or ![object]::ReferenceEquals($pending.Ctx,$script:war2102)) { return }
    if ($pending.Stamp -ne $stamp122 -or (Get-AuditStamp295 $pending.Dir) -ne $stamp122) {
        $script:lastKey=''
        return
    }
    $ctx122=$pending.Ctx
    Set-ReplayWins2104 $ctx122 $pending.Dir $stamp122 $pending.Saved $pending.Records $pending.Fields
    if ($script:heat198 -gt 0 -and !$byTeam.Checked -and $script:mode -in 'batting','pitching' -and $grid.Columns.Contains('bWAR')) {
        foreach ($r122 in $grid.Rows) {
            if ($r122.DefaultCellStyle.BackColor -ne $script:theme19.Replay) { continue }
            $c122=$r122.Cells['bWAR']
            if ($null -eq $c122.Value) { continue }
            $v122=[double]$c122.Value
            $tier122=if ($v122 -lt 0) {0} elseif ($v122 -lt 2) {1} elseif ($v122 -lt 5) {2} elseif ($v122 -lt 8) {3} else {4}
            $c122.Style.BackColor=$script:strong198[$tier122]
            $c122.Style.Font=$script:statBoldFont
        }
    }
    $p122=$pending.Pace
    if ($p122) {
        $values122=Get-Values2104 $script:mode $ctx122.Stats $ctx122.Parts $ctx122.Records $script:cached2104.Model
        $ctx122.Pace2106=Get-Pace2106 $values122.bWAR $p122.Played $p122.Length $p122.Known $p122.Year $p122.Actual $p122.Rows $p122.Headers
        if ($ctx122.Pace2106 -and $pending.Selection) {
            $prev122=$insightLine.Tag
            $lines122=@()
            if ($prev122 -and $prev122.Selection -eq $pending.Selection) { $lines122=@($prev122.Lines) }
            $lines122+=@{Topic='warPace';Text=$ctx122.Pace2106.Text}
            $insightLine.Tag=New-InsightState242 $pending.Selection $lines122 $prev122 $pending.Source
            Show-Insight242
        }
    }
    Write-LoadTime 'WAR cells updated'
}

function Set-ReplayWins2104($ctx,$dir,$snapshot,$saved,$records,$fieldIds) {
    if (!$ctx -or !$snapshot -or !$replay.Checked) { return }
    $file=[IO.FileInfo]::new([IO.Path]::Combine($dir,'BBPLAYER'))
    if ($ctx.Stamp -ne "$($file.FullName)|$($file.Length)|$($file.LastWriteTimeUtc.Ticks)") { return }
    $model=Request-CardModel $dir $snapshot
    if (!$model.Ready) { return }
    $byClub=@{}
    if ($ctx.Defense) {
        foreach ($rid in $fieldIds.Keys) {
            $byClub[$fieldIds[$rid]]=Get-Values2104 fielding $null $null @($rid) $model
        }
    } else {
        foreach ($club in $saved.Keys) {
            $line=$saved[$club]
            if (!$line.G) { continue }
            $parts=@($line)
            $ids=@([int]$records[$club])
            if ($club -eq 'Total') { $parts=$ctx.Parts; $ids=$ctx.Records }
            $byClub[$club]=Get-Values2104 $script:mode $line $parts $ids $model
        }
    }
    foreach ($line in $grid.Rows) {
        if ($line.DefaultCellStyle.BackColor -ne $script:theme19.Replay) { continue }
        $club=[string]$line.Cells['Team'].Value
        $vals=$byClub[$club]
        if (!$vals) { continue }
        if ($ctx.Defense -and $line.Cells['Pos'].Value -ne $vals.Primary) { continue }
        foreach ($metric in 'bWAR','dWAR') {
            if (!$grid.Columns.Contains($metric)) { continue }
            $cell=$line.Cells[$metric]
            if (!$vals.ContainsKey($metric)) {
                $cell.ToolTipText='Incomplete saved replay data. See View Options > Replay WAR for available components.'
                continue
            }
            $cell.Value=Format-Wins2104 $vals[$metric]
            $what=if ($metric -eq 'dWAR') { 'Defense across all positions, including position adjustment' } elseif ($ctx.Pitch) { 'Pitching' } else { 'Offense plus defense, including dWAR' }
            $cell.ToolTipText="Experimental APCB saved replay estimate ($club). $what. Independent of Baseball-Reference. Excluded from career totals."
        }
    }
}
function Add-FieldingRow($values) {
    $index = $grid.Rows.Add()
    $r = $grid.Rows[$index]
    foreach ($k in $values.Keys) { $r.Cells[$k].Value = $values[$k] }
    $r.DefaultCellStyle.BackColor = $script:theme19.Replay
}
function Get-ReplayStats($bytes,$number,$mode) {
    $i = ($number-1)*1200
    function Word($offset) { [BitConverter]::ToUInt16($bytes,$i+$offset) }
    function ByteAt($offset) { [int]$bytes[$i+$offset] }
    function Rate($num,$den,$format) {
        if ($den) { return ($num/[double]$den).ToString($format,[Globalization.CultureInfo]::InvariantCulture) }
    }
    if ($mode -eq 'batting') { $a=81; $b=132 } else { $a=363; $b=414 }
    function SplitWord($j) { (Word ($a+$j)) + (Word ($b+$j)) }
    function SplitByte($j) { (ByteAt ($a+$j)) + (ByteAt ($b+$j)) }
    $s=@{HR=SplitByte 2; H=SplitWord 5; BB=SplitWord 7; SO=SplitWord 9}
    if ($mode -eq 'batting') {
        $s.G=Word 272; $s.AB=SplitWord 0; $s.R=ByteAt 274; $s.GIDP=ByteAt 280
        $s.'2B'=SplitByte 4; $s.'3B'=SplitByte 3; $s.RBI=SplitWord 11
        $s.SB=ByteAt 275; $s.CS=ByteAt 276; $s.IBB=SplitByte 13
        $s.HBP=SplitByte 14; $s.SH=SplitByte 15; $s.SF=SplitByte 16
        $s.TB=$s.H+$s.'2B'+2*$s.'3B'+3*$s.HR
        $s.BA=Rate $s.H $s.AB '.000'
        $den=$s.AB+$s.BB+$s.HBP+$s.SF
        $s.OBP=Rate ($s.H+$s.BB+$s.HBP) $den '.000'
        $s.SLG=Rate $s.TB $s.AB '.000'
        if ($den -and $s.AB) { $s.OPS=Rate (($s.H+$s.BB+$s.HBP)/[double]$den+$s.TB/[double]$s.AB) 1 '.000' }
    } else {
        $s.G=ByteAt 542; $s.GS=ByteAt 543; $s.CG=ByteAt 545
        $s.W=ByteAt 550; $s.L=ByteAt 551; $s.ER=Word 552; $s.R=Word 554
        $outs=Word 561
        $s.IP='{0}.{1}' -f [Math]::Floor($outs/3),($outs%3)
        $s.ERA=Rate (27*$s.ER) $outs '0.00'
        $s.WHIP=Rate (3*($s.BB+$s.H)) $outs '0.000'
        $s.'W-L%'=Rate $s.W ($s.W+$s.L) '.000'
        $s.SV=ByteAt 546
        $s.OppAB=SplitWord 0
        $s.Against=Rate $s.H $s.OppAB '.000'
        $s.BF=Word 559
        foreach ($p in @{H9='H';HR9='HR';BB9='BB';SO9='SO'}.GetEnumerator()) {
            $s[$p.Key]=Rate (27*$s[$p.Value]) $outs '0.0'
        }
        $s.'SO/BB'=Rate $s.SO $s.BB '0.00'
    }
    return $s
}

$rankArchive = Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/league-ranks.zip')
function Read-Peer264($archive264,$key264,$decoder264) {
    $item264=$archive264.GetEntry($key264)
    if (!$item264) { return }
    $reader264=[IO.StreamReader]::new($item264.Open())
    try { return $decoder264.DeserializeObject($reader264.ReadToEnd()) }
    finally { $reader264.Dispose() }
}
function Add-Peer264($cells264,$records264,$limits264,$group264,$mode264) {
    if (!$limits264 -or !$limits264.ContainsKey($group264)) { return }
    $context264=$group264.Replace('|',' ')
    $cut264=$limits264[$group264]
    $record264=if ($records264 -and $records264.ContainsKey($group264)) { $records264[$group264] }
    if ($mode264 -eq 'batting') {
        $label264='hitters'
        $unit264='estimated PA'
        $names264='BA','OBP','SLG','OPS','H','HR','R','RBI','SB','BB','2B'
    } elseif ($mode264 -eq 'pitching') {
        $label264='pitchers'
        $unit264='IP'
        $names264='W','IP','SO','ERA','WHIP','SO9','BB9','H9','HR9'
    } else { return }
    $status264=if ($record264) { 'Qualified' } else { 'Below minimum' }
    Add-ContextTip254 $cells264['Lg'] "Percentiles · $status264 · Minimum $cut264 $unit264 in this league"
    if (!$record264) { return }
    $pool264="$($record264['size']) qualified $label264"
    if ($record264['split']) { $pool264+=' · All stints in this league combined' }
    foreach ($name264 in $names264) {
        $cell264=$cells264[$name264]
        if (!$cell264 -or [string]::IsNullOrWhiteSpace([string]$cell264.Value) -or !$record264.ContainsKey($name264)) { continue }
        $value264=[int]$record264[$name264]
        $suffix264='th'
        if (($value264 % 100) -notin 11,12,13) {
            switch ($value264 % 10) { 1 { $suffix264='st' } 2 { $suffix264='nd' } 3 { $suffix264='rd' } }
        }
        $note264="$context264 · $value264$suffix264 percentile among $pool264"
        if ($name264 -in 'ERA','WHIP','BB9','H9','HR9') { $note264+=" · Lower $name264 ranks higher" }
        Add-ContextTip254 $cell264 $note264
    }
}

$peerBook264=Open-BufferedArchive (Join-Path $PSScriptRoot '../Data/percentiles.zip')
$peerLimits264=@{}
foreach ($kind264 in 'batting','pitching') {
    $peerLimits264[$kind264]=Read-Peer264 $peerBook264 $kind264 $json
}
$rankCache = @{}
$rankOrder270=[Collections.ArrayList]::new()
function Set-LeagueRanks($gridRow,$line,$groups,$mode) {
    $season = [string]$line[0]
    $lg = [string]$line[3]
    if ($line[2] -eq 'Total') {
        $keys = @($groups.Keys | Where-Object { $_.StartsWith("$season|") })
        if ($keys.Count -ne 1) { return }
        $lg = $keys[0].Split('|')[1]
    }
    $stints = $groups["$season|$lg"]
    if (!$stints) { return }
    $key = "$mode/$season"
    if (!$rankCache.ContainsKey($key)) {
        $entry = $rankArchive.GetEntry($key)
        if (!$entry) { return }
        if ($rankCache.Count -ge 40) {
            $rankCache.Remove($rankOrder270[0])
            $rankOrder270.RemoveAt(0)
        }
        $reader = [IO.StreamReader]::new($entry.Open())
        try { $rankCache[$key] = $json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
    }
    [void]$rankOrder270.Remove($key)
    [void]$rankOrder270.Add($key)
    $tables = $rankCache[$key]
    foreach ($column in $grid.Columns) {
        $stat = $column.Name
        $table = $tables["$lg|$stat"]
        if (!$table) { continue }
        $value = 0
        foreach ($stint in $stints) {
            $v = $stint[$column.Index]
            if ($null -eq $v -or [string]$v -eq '') { $value = 0; break }
            if ($stat -eq 'IP') {
                $parts = ([string]$v).Split('.')
                $value += 3*[int]$parts[0] + [int]$parts[1]
            } else { $value += [int]$v }
        }
        $rank = $table[[string]$value]
        if (!$rank) { continue }
        $cell = $gridRow.Cells[$column.Index]
        $tie = if ($rank[1] -gt 1) { " (tied with $([int]$rank[1]-1) other players)" }
        $cell.ToolTipText = "$season $lg · $stat · Rank #$($rank[0])$tie"
        if ($stints.Count -gt 1 -and $line[2] -ne 'Total') {
            $cell.ToolTipText += ' · Rank uses all team stints in this league'
        } elseif ($rank[0] -eq 1) { $cell.Style.Font = $script:statBoldFont }
    }
}
function Convert-LiveBattingRow($text) {
    $fields = 'G PA AB H 2B 3B HR R RBI BB IBB SO HBP SH SF SB CS SBpct GIDP BA OBP SLG OPS RC27'.Split()
    $tokens = @($text -split '\|')
    if ($tokens.Count -ne $fields.Count) { return }
    $stats = @{}
    for ($i=0; $i -lt $fields.Count; $i++) {
        $token=$tokens[$i]
        if ($i -lt 17 -or $i -eq 18) {
            if ($token -notmatch '^\d{1,4}$') { return }
            $stats[$fields[$i]]=[int]$token
        } elseif ($i -in 19..22) {
            if ($token -notmatch '^(?:[0-4])?\.\d{3}$') { return }
            $stats[$fields[$i]]=$token
        }
    }
    # APC may sum rounded rates or round their sum.
    if ([Math]::Abs([double]$stats.OPS - [double]$stats.OBP - [double]$stats.SLG) -gt 0.00101) { return }
    if ($stats.H -gt $stats.AB -or $stats.IBB -gt $stats.BB -or
        $stats.'2B'+$stats.'3B'+$stats.HR -gt $stats.H) { return }
    $stats.TB=$stats.H+$stats.'2B'+2*$stats.'3B'+3*$stats.HR
    $den=$stats.AB+$stats.BB+$stats.HBP+$stats.SF
    if ($stats.PA -lt $den+$stats.SH -or $stats.AB -eq 0 -or
        [Math]::Abs([double]$stats.BA-$stats.H/[double]$stats.AB) -gt 0.00051 -or
        [Math]::Abs([double]$stats.SLG-$stats.TB/[double]$stats.AB) -gt 0.00051 -or
        [Math]::Abs([double]$stats.OBP-($stats.H+$stats.BB+$stats.HBP)/[double]$den) -gt 0.00051) { return }
    return $stats
}
function Convert-LiveReplayRow($text,$mode) {
    if ($mode -eq 'batting') { return Convert-LiveBattingRow $text }
    $fields='W L ERA G GS CG SHO SV IP H R ER 2B 3B HR BB IBB SO HBP BK WP BF H9 HR9 BB9 SO9 WHIP Against'.Split()
    $tokens=@($text -split '\|')
    if ($tokens.Count -ne $fields.Count) { return }
    $stats=@{}
    for ($i=0; $i -lt $fields.Count; $i++) {
        $field=$fields[$i]
        $v=$tokens[$i]
        if ($field -eq 'IP') {
            if ($v -notmatch '^(\d{1,4})(?:\.([012]))?$') { return }
            $outs=3*[int]$Matches[1]+[int]$Matches[2]
            $stats.IP='{0}.{1}' -f [Math]::Floor($outs/3),($outs%3)
        } elseif ($field -eq 'ERA' -or $i -ge 22) {
            if ($v -in '','-','—') { $stats[$field]=$null; continue }
            if ($v -notmatch '^\d*\.\d{1,3}$') { return }
            $stats[$field]=$v
        } else {
            if ($v -notmatch '^\d{1,4}$') { return }
            $stats[$field]=[int]$v
        }
    }
    if ($stats.ER -gt $stats.R -or $stats.IBB -gt $stats.BB -or
        $stats.GS -gt $stats.G -or $stats.CG -gt $stats.GS -or
        $stats.SHO -gt $stats.CG -or $stats.H+$stats.BB+$stats.HBP -gt $stats.BF) { return }
    if ($outs) {
        if (!$stats.ERA -or !$stats.WHIP -or
            [Math]::Abs([double]$stats.ERA-27*$stats.ER/$outs) -gt .0051 -or
            [Math]::Abs([double]$stats.WHIP-3*($stats.H+$stats.BB)/$outs) -gt .00051) { return }
    }
    if ($stats.W+$stats.L) {
        $stats.'W-L%'=($stats.W/[double]($stats.W+$stats.L)).ToString('.000',[Globalization.CultureInfo]::InvariantCulture)
    }
    if ($stats.BB) {
        $stats.'SO/BB'=($stats.SO/[double]$stats.BB).ToString('0.00',[Globalization.CultureInfo]::InvariantCulture)
    }
    return $stats
}
if (!('CardOverlap' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class CardOverlap {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(Point point);
    [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr hwnd,uint flags);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr hwnd,out Rect rect);
    [DllImport("dwmapi.dll")] public static extern int DwmFlush();
    [StructLayout(LayoutKind.Sequential)] struct Point { public int X,Y; }
    [StructLayout(LayoutKind.Sequential)] struct Rect { public int L,T,R,B; }
    public static bool Covers(IntPtr helper,IntPtr card) {
        Rect r;
        if (!GetWindowRect(card,out r)) return false;
        foreach(int y in new int[]{5,27,30,33,36}) {
            for(int x=12;x<=84;x+=8) {
                var pt=new Point {X=r.L+(r.R-r.L)*x/100,Y=r.T+(r.B-r.T)*y/100};
                if(GetAncestor(WindowFromPoint(pt),2)==helper) return true;
            }
        }
        return false;
    }
}
'@
}
function Read-UncoveredIdentity {
    if ($script:peekToken -eq $windowToken -or !$form.Visible -or $form.Opacity -eq 0 -or
        ![CardOverlap]::Covers($form.Handle,[IntPtr]$cardWindow.Current.NativeWindowHandle)) { return }
    $script:peekToken=$windowToken
    $script:peekEvidence=@{}
    $opacity=$form.Opacity
    $savedStatus=$script:readStatus
    try {
        $form.Opacity=0
        [void][CardOverlap]::DwmFlush()
        $frames=@{}
        foreach ($kind in 'heading','identityBat','identityPitch') {
            try {
                $frames[$kind]=Get-CardHeading $cardWindow $game[0].Id -ReplayGrid:($kind -ne 'heading') -mode $kind -CaptureOnly
            } catch {}
        }
    } finally {
        $form.Opacity=$opacity
        $script:readStatus=$savedStatus
    }
    foreach ($kind in $frames.Keys) {
        if (!$frames[$kind]) { continue }
        try {
            $value=Get-CardHeading $cardWindow $game[0].Id -ReplayGrid:($kind -ne 'heading') -mode $kind -Frame $frames[$kind]
            if ($value) { $script:peekEvidence[$kind]=$value }
        } catch {} finally { $script:readStatus=$savedStatus }
    }
}
function Get-IdentityHeading {
    try { $text=Get-CardHeading $cardWindow $game[0].Id } catch { $text='' }
    if ($text -and (Convert-NameKey $text).Contains($nameKey) -and $text -match '[-–—]') { return $text }
    Read-UncoveredIdentity
    if ($script:peekEvidence['heading']) { return $script:peekEvidence['heading'] }
    return $text
}
function Get-ReplayMark241($kind,$rows,$fields,$season,$club,$current,$saved,$games,$length,$known,$stage,[switch]$All242) {
    if (!$current.G -or !$club) { return }
    # Keep one historical total per year. Never substitute a single stint.
    $history241=@{}
    $selected241=0
    $actual241=$null
    foreach ($r241 in $rows) {
        if ([string]$r241[0] -notmatch '^\d{4}$') { continue }
        $y241=[int]$r241[0]
        if ($y241 -gt [int]$season) { continue }
        if ($y241 -eq [int]$season) {
            $selected241++
            if ($r241[2] -eq $club) { $actual241=$r241 }
            if ($club -ne 'Total' -and $r241[2] -ne $club) { return }
            continue
        }
        if (!$history241.ContainsKey($y241) -or $r241[2] -eq 'Total') {
            $history241[$y241]=$r241
        } elseif ($history241[$y241][2] -ne 'Total') {
            # A split year without a combined row cannot establish a reliable high.
            $history241[$y241]=@('','','Incomplete')
        }
    }
    if (!$selected241 -or !$actual241) { return }
    $forecast=$known -and $stage -ge 2 -and $games -gt 0 -and $games -lt $length -and $saved.G -gt 0 -and $saved.G -le $games
    $ended=$known -and $games -gt 0 -and $games -eq $length
    if ($ended -and $saved.G) { $current=$saved }
    # Stat, label, proximity, minimum meaningful record, season targets, career targets.
    if ($kind -eq 'pitching') {
        $rules241=@(
            @('W','wins',1,8,@(15,20,25,30),@(100,150,200,250,300,350,400,500)),
            @('SO','strikeouts',5,75,@(100,150,200,250,300,350,400),@(500,1000,1500,2000,2500,3000,3500,4000,4500,5000,5500)),
            @('SV','saves',2,10,@(20,30,40,50,60),@(100,200,300,400,500,600))
        )
    } else {
        $rules241=@(
            @('HR','home runs',2,10,@(20,30,40,50,60,70),@(100,200,300,400,500,600,700)),
            @('RBI','RBI',5,50,@(100,125,150,175,200),@(500,1000,1500,2000)),
            @('H','hits',5,100,@(150,200,225,250),@(500,1000,1500,2000,2500,3000,3500,4000)),
            @('SB','stolen bases',3,15,@(30,40,50,60,80,100,120),@(100,200,300,400,500,600,700,800,900,1000,1200,1400)),
            @('R','runs',5,60,@(100,125,150),@(500,1000,1500,2000))
        )
    }
    $marks242=[Collections.ArrayList]::new()
    foreach ($rule241 in $rules241) {
        $key241,$label241,$near241,$floor241,$seasonMarks241,$careerMarks241=$rule241
        $idx241=[array]::IndexOf($fields,$key241)
        if ($idx241 -lt 0 -or [string]$current[$key241] -notmatch '^\d+$') { continue }
        $now241=[int]$current[$key241]
        if (!$now241) { continue }
        $sum241=0
        $best241=0
        $bestYear241=0
        $complete241=$true
        foreach ($past241 in $history241.Values) {
            if ($past241[2] -eq 'Incomplete' -or [string]$past241[$idx241] -notmatch '^\d+$') { $complete241=$false; break }
            $n241=[int]$past241[$idx241]
            $sum241+=$n241
            if ($n241 -gt $best241 -or ($n241 -eq $best241 -and [int]$past241[0] -gt $bestYear241)) {
                $best241=$n241
                $bestYear241=[int]$past241[0]
            }
        }
        foreach ($career241 in $true,$false) {
            $amount241=$now241
            $targets241=$seasonMarks241
            $scope241="Season replay"
            $detail241=''
            if ($career241) {
                if (!$complete241 -or !$sum241) { continue }
                $amount241+=$sum241
                $targets241=$careerMarks241
                $scope241='Career including replay'
                $detail241=" ($sum241 prior + $now241 replay)"
            }
            foreach ($mark241 in $targets241) {
                if ($career241 -and $sum241 -ge $mark241) { continue }
                $left241=$mark241-$amount241
                if ([Math]::Abs($left241) -gt $near241 -or ($ended -and $left241 -gt 0)) { continue }
                $priority241=if ($left241 -le 0) { 80 } else { 40 }
                if ($career241) { $priority241+=10 }
                if (!$left241) { $priority241+=15 }
                $priority241-=[Math]::Abs($left241)
                $score241=$priority241
                $message241="$scope241 · $amount241 $label241$detail241."
                if ($left241 -gt 0) { $message241+=" $left241 more to reach $mark241." }
                elseif ($left241 -lt 0) { $message241+=" Passed $mark241." }
                else { $message241+=" Milestone reached." }
                [void]$marks242.Add(@{Topic="target|$career241|$key241|$mark241";Text=$message241;Score=$score241;Order=$marks242.Count})
            }
        }
        if ([string]$actual241[$idx241] -match '^\d+$' -and [int]$actual241[$idx241] -ge $floor241) {
            $actualCount241=[int]$actual241[$idx241]
            if ($now241 -ge $actualCount241 -and ($now241-$actualCount241) -le 1) {
                $score241=65
                $matched241=if ($now241 -eq $actualCount241) { 'matches' } else { 'surpasses' }
                $message241="The replay total of $now241 $label241 $matched241 the actual $season total of $actualCount241."
                [void]$marks242.Add(@{Topic="actual|$key241";Text=$message241;Score=$score241;Order=$marks242.Count})
            }
        }
        if (!$complete241 -or $best241 -lt $floor241) { continue }
        $over241=$now241-$best241
        $prior241="the previous single-season high of $best241 ($bestYear241)"
        if ($over241 -ge 0 -and ($over241 -le $near241 -or $ended)) {
            $score241=85
            $verb241=if ($over241) { 'surpasses' } else { 'ties' }
            $message241="Personal best · The replay total of $now241 $label241 $verb241 $prior241."
            [void]$marks242.Add(@{Topic="record|$key241";Text=$message241;Score=$score241;Order=$marks242.Count})
        } elseif (!$ended -and $over241 -lt 0 -and -$over241 -le $near241) {
            $score241=45
            $message241="With $now241 $label241 in replay, $(-$over241) more would tie $prior241."
            [void]$marks242.Add(@{Topic="record|$key241";Text=$message241;Score=$score241;Order=$marks242.Count})
        } elseif ($forecast -and $over241 -lt 0) {
            $pace241=Get-ProjectedCount $key241 $saved $games $length
            if ($pace241 -match '^\d+$' -and [int]$pace241 -gt $best241) {
                $score241=20
                $message241="On pace for $pace241 $label241, which would surpass $prior241."
                [void]$marks242.Add(@{Topic="record|$key241";Text=$message241;Score=$score241;Order=$marks242.Count})
            }
        }
    }
    $ranked242=@($marks242 | Sort-Object @{Expression={$_.Score};Descending=$true},@{Expression={$_.Order}})
    if ($All242) { return $ranked242 }
    if ($ranked242.Count) { return $ranked242[0].Text }
    return ''
}

function Get-ReplayNarrative($kind,$current,$saved,$real,$played,$length,$known,$sample,$workDone,$baseline,$season,$extra242=$null) {
    $pitch=($kind -eq 'pitching')
    $unit=if ($pitch) { 'IP' } else { 'AB' }
    if (!$workDone) { return '' }
    if ([string]$baseline -notmatch '^\d+$' -or [double]$baseline -le 0) {
        return "No matching $season workload is available for this comparison."
    }
    $ready=($played -gt 0 -and $played -le $length -and $saved.G -gt 0 -and $saved.G -le $played)
    $final=$ready -and $known -and $played -eq $length
    $volume=if ($pitch) { Get-ComparisonOuts $saved.IP } else { $saved.AB }
    if ($final) { $current=$saved; $workDone=$volume }
    if ([double]$workDone -lt 30 -or ($ready -and !$sample -and !$final)) {
        if ($final) { return "The replay ended with just $($current[$unit]) $unit. The sample is too small for a reliable comparison." }
        return "Only $($current[$unit]) $unit so far. Give the replay more time before judging the season pace."
    }

    # Only extrapolate established saved totals on a verified schedule.
    # Never mix a live numerator with the saved workload.
    $canProject=$ready -and $known -and ($final -or $sample -ge 2) -and $volume -gt 0
    $lead=''
    $context=''
    $loadText=''
    if ($canProject) {
        $usage=[double]$length*$volume/$played/$baseline
        $usageGap=[Math]::Abs($usage-1)
        if ($usageGap -gt 0.10) {
            $how=if ($usage -gt 1) { 'more' } else { 'fewer' }
            $loadText=('{0:0.#}% {1} {2}' -f (100*$usageGap),$how,$unit)
        }
        $counts=if ($pitch) { 'SO','SV','W','BB' } else { 'HR','RBI','H','SB','BB','SO','R','2B' }
        $names=@{HR='home runs';RBI='RBI';H='hits';SB='steals';BB='walks';SO='strikeouts';R='runs';W='wins';SV='saves';'2B'='doubles'}
        if ($pitch) { $names.BB='walks allowed' }
        $best=0.0
        foreach ($stat in $counts) {
            if ([string]$real[$stat] -notmatch '^\d+$' -or [double]$real[$stat] -lt 5 -or [string]$saved[$stat] -notmatch '^\d+$') { continue }
            $target=Get-ProjectedCount $stat $saved $played $length
            if ($target -notmatch '^\d+$') { continue }
            $diff=[double]$target-[double]$real[$stat]
            $gap=[Math]::Abs($diff)
            if ($gap/[double]$real[$stat] -le 0.10 -or $gap -lt 2) { continue }
            $weight=if ($stat -in 'HR','SV' -or ($pitch -and $stat -eq 'SO')) { 2.0 } elseif ($stat -in 'RBI','W','H') { 1.25 } else { 0.8 }
            $score=$weight*$gap/[Math]::Sqrt([double]$real[$stat])
            if ($score -le $best) { continue }
            $best=$score
            $side=if ($diff -gt 0) { 'above' } else { 'below' }
            $label=$names[$stat]
            if ($target -eq '1' -and $stat -ne 'RBI') { $label=$label -replace 's( allowed)?$','$1' }
            $prefix=if ($final) { 'Finished with' } else { 'On pace for' }
            $lead="$prefix $target $label, $gap $side the $season total of $($real[$stat])."
            $context=''
            $verb=if ($final) { 'was' } else { 'is' }
            if ($stat -in 'W','SV') {
                if ($loadText) {
                    $loadLabel=if ($final) { 'Final workload' } else { 'Projected workload' }
                    $context="$loadLabel · $loadText than in $season."
                }
                continue
            }
            $change=[double]$saved[$stat]*$baseline/$volume/[double]$real[$stat]-1
            $by=if ($pitch) { 'per nine innings' } else { 'per 600 at-bats' }
            $direction=if ($change -gt 0) { 'higher' } else { 'lower' }
            $rateGap=('{0:0.#}% {1}' -f (100*[Math]::Abs($change)),$direction)
            if ($loadText -and [Math]::Abs($change) -le 0.10) {
                $context="With $loadText, the $stat rate $verb within 10% of the historical rate."
            } elseif ($loadText) {
                $join=if (($usage-1)*$change -lt 0) { 'despite' } else { 'alongside' }
                $context="The $stat rate $verb $rateGap $join $loadText."
            } else {
                $scale=if ($pitch) { 27.0 } else { 600.0 }
                $context=('{0} {1} · {2:0.0} in replay vs. {3:0.0} in {4}.' -f $stat,$by,($scale*$saved[$stat]/$volume),($scale*$real[$stat]/$baseline),$season)
            }
        }
        if ($lead -and $null -eq $extra242) { return "$lead $context".Trim() }
    }

    # Rate comparisons can use the live card even without a team schedule.
    $rates=if ($pitch) { 'ERA','WHIP','SO9','BB9' } else { 'OPS','BA','OBP','SLG' }
    $rateNames=@{ERA='ERA';WHIP='WHIP';SO9='Strikeouts per nine innings';BB9='Walks per nine innings';BA='Batting average';OPS='OPS';OBP='On-base percentage';SLG='Slugging percentage'}
    $top=-1.0
    $line=''
    foreach ($keyRate in $rates) {
        $v=[string]$current[$keyRate]; $refValue=[string]$real[$keyRate]
        if ($v -notmatch '^[0-9]*[.]?[0-9]+$' -or $refValue -notmatch '^[0-9]*[.]?[0-9]+$') { continue }
        $delta=[double]$v-[double]$refValue
        $dist=[Math]::Abs($delta)/$script:rateBands[$keyRate]
        if ($dist -le $top) { continue }
        $top=$dist
        $tense=if ($final) { 'finished at' } else { 'stands at' }
        $line="$($rateNames[$keyRate]) $tense $v compared with $refValue in $season."
        if ($dist -ge 1 -and !$pitch) {
            $points=[Math]::Round(1000*[Math]::Abs($delta))
            $side=if ($delta -gt 0) { 'above' } else { 'below' }
            $line="$($rateNames[$keyRate]) $tense $v, $points points $side the $season mark of $refValue."
        }
    }
    if ($lead) {
        if ($top -ge 1 -and $line -and !($pitch -and (($context -like 'SO per nine*' -and $line -like 'Strikeouts per nine*') -or ($context -like 'BB per nine*' -and $line -like 'Walks per nine*')))) {
            $extra242.Rate=$line
        }
        return "$lead $context".Trim()
    }
    if (!$ready) { return "$line Full-season totals need a verified team game count.".Trim() }
    if (!$known) { return "$line The table uses a $length-game benchmark because the schedule is unknown.".Trim() }
    if (!$final -and $sample -lt 2) { return "$line It is still early for a full-season forecast.".Trim() }
    if ($loadText) {
        $prefix=if ($final) { 'Finished with' } else { 'On pace for' }
        return "$prefix $loadText than in $season. $line".Trim()
    }
    return $line
}

function Get-TeamNote254($team254) {
    if (!$team254) { return '' }
    $parts254=@($team254['name'])
    if ($team254['park']) { $parts254+=$team254['park'] }
    if ($team254['W'] -and $team254['L']) { $parts254+="Record  $($team254['W'])-$($team254['L'])" }
    if ($team254['R'] -and $team254['RA']) { $parts254+="Runs  $($team254['R']) scored, $($team254['RA']) allowed" }
    if ($team254['BPF'] -and $team254['PPF']) {
        $parts254+="3-year park factors (100 neutral)"
        $parts254+="Batting  $($team254['BPF'])    Pitching  $($team254['PPF'])"
    }
    return ($parts254 -join [Environment]::NewLine)
}
function Get-PlayerNote254($pid254,$link254) {
    $parts254=@("Lahman  $pid254")
    if ($link254) {
        $labels254=@('Baseball-Reference','Retrosheet','Chadwick','MLB','FanGraphs')
        for ($i254=0;$i254 -lt 5;$i254++) {
            if ($link254[$i254]) { $parts254+="$($labels254[$i254])  $($link254[$i254])" }
        }
    }
    return ($parts254 -join [Environment]::NewLine)
}
function Get-OpponentNote254($extra254) {
    if (!$extra254) { return '' }
    $parts254=@()
    foreach ($key254 in 'SH','SF','GIDP') {
        if ($null -ne $extra254[$key254]) {
            $label254=switch ($key254) {
                'SH' { 'Sacrifice hits' }
                'SF' { 'Sacrifice flies' }
                'GIDP' { 'Grounded into double plays' }
            }
            $parts254+="$label254  $($extra254[$key254])"
        }
    }
    if (!$parts254.Count) { return '' }
    return (@('Opposing batters')+$parts254 -join [Environment]::NewLine)
}
function Add-ContextTip254($cell254,$note254) {
    if (!$note254) { return }
    if ($cell254.ToolTipText) { $note254=$cell254.ToolTipText+[Environment]::NewLine+$note254 }
    $cell254.ToolTipText=$note254
}

function Get-Park261($line261,$mode261,$club261,$league261,$source262=$null) {
    if (!$club261 -or !$league261 -or $line261[0] -notmatch '^\d{4}$' -or $line261[2] -eq 'Total' -or !$line261[3] -or $club261['lgID'] -ne $line261[3]) { return }
    $nl261=[Environment]::NewLine
    if ($mode261 -eq 'batting') {
        $pf261=$club261['BPF']
        if ($pf261 -notmatch '^[1-9]\d*$' -or !([double]$league261['OBP'] -gt 0) -or !([double]$league261['SLG'] -gt 0)) { return }
        foreach ($idx261 in 5,7,14,20,22,24) {
            if ([string]$line261[$idx261] -notmatch '^\d+$') { return }
        }
        $ab261=[double]$line261[5]
        if ($ab261 -le 0) { return }
        $free261=[double]$line261[14]+[double]$line261[22]
        $ob261=([double]$line261[7]+$free261)/($ab261+$free261+[double]$line261[24])
        $sl261=[double]$line261[20]/$ab261
        $scale261=[Math]::Sqrt(([double]$pf261/100))
        $score261=100*(($ob261/[double]$league261['OBP']+$sl261/[double]$league261['SLG'])/$scale261-1)
        $plus261=[Math]::Round($score261,0,[MidpointRounding]::AwayFromZero)
        if ($null -ne $source262) { $source262.Tag=[int]$plus261 }
        return "Estimated OPS+  $plus261  ·  100 average, higher is better$($nl261)3-year batting park factor  $pf261  ·  100 neutral"
    }
    if ($mode261 -ne 'pitching') { return }
    $pf261=$club261['PPF']
    if ($pf261 -notmatch '^[1-9]\d*$' -or !([double]$league261['ERA'] -gt 0) -or [string]$line261[17] -notmatch '^\d+$') { return }
    if ([string]$line261[14] -notmatch '^(\d+)(?:\.([012]))?$') { return }
    $outs261=3*[int]$Matches[1]+[int]$Matches[2]
    if ($outs261 -le 0) { return }
    $ratio261=27*[double]$line261[17]/$outs261/([double]$league261['ERA']*[double]$pf261/100)
    $minus261=[Math]::Round((100*$ratio261),0,[MidpointRounding]::AwayFromZero)
    $text261="Estimated ERA−  $minus261  ·  100 average, lower is better"
    if ($ratio261 -gt 0) {
        $plus261=[Math]::Round((100/$ratio261),0,[MidpointRounding]::AwayFromZero)
        if ($null -ne $source262) { $source262.Tag=[int]$plus261 }
        $text261="Estimated ERA+  $plus261  ·  100 average, higher is better"+$nl261+$text261
    }
    return $text261+$nl261+"3-year pitching park factor  $pf261  ·  100 neutral"
}

function Add-League260($cells260,$line260,$mode260,$rates260) {
    if ($mode260 -notin 'batting','pitching' -or $line260[2] -eq 'Total') { return }
    $key260="$($line260[0])|$($line260[3])"
    $avg260=$rates260[$key260]
    if (!$avg260) { return }
    $title260=$key260.Replace('|',' ')
    $fmt260=[Globalization.CultureInfo]::InvariantCulture
    if ($null -ne $avg260['R/G']) {
        $runs260=([double]$avg260['R/G']).ToString('0.00',$fmt260)
        Add-ContextTip254 $cells260['Lg'] "$title260  ·  $runs260 runs per team per game"
    }
    $pa260=0
    if ($mode260 -eq 'batting') {
        $names260='BA','OBP','SLG','OPS','HR','BB','SO'
        foreach ($idx260 in 5,14,22,23,24) {
            if ([string]$line260[$idx260] -notmatch '^\d+$') { $pa260=0; break }
            $pa260+=[int]$line260[$idx260]
        }
    } else { $names260='ERA','WHIP','H9','HR9','BB9','SO9' }
    foreach ($stat260 in $names260) {
        if ($null -eq $avg260[$stat260]) { continue }
        $cell260=$cells260[$stat260]
        $raw260=[string]$cell260.Value
        if ($raw260 -notmatch '^(?:\d+|\d*\.\d+)$') { continue }
        $player260=[double]::Parse($raw260,$fmt260)
        $unit260=''
        $pattern260='.000'
        if ($stat260 -in 'HR','BB','SO') {
            if (!$pa260) { continue }
            $player260=100*$player260/$pa260
            $unit260=' per 100 estimated PA'
            $pattern260='0.00'
        } elseif ($stat260 -eq 'ERA') { $pattern260='0.00' }
        elseif ($stat260 -eq 'WHIP') { $pattern260='0.000' }
        elseif ($mode260 -eq 'pitching') { $pattern260='0.0' }
        $p260=$player260.ToString($pattern260,$fmt260)
        $l260=([double]$avg260[$stat260]).ToString($pattern260,$fmt260)
        $delta260=[double]::Parse($p260,$fmt260)-[double]::Parse($l260,$fmt260)
        $diff260=if ($delta260 -eq 0) { 'at average' } else {
            $dir260=if ($delta260 -gt 0) { 'above' } else { 'below' }
            [Math]::Abs($delta260).ToString($pattern260,$fmt260)+" $dir260"
        }
        Add-ContextTip254 $cell260 "$title260  ·  $stat260$unit260  ·  Player $p260  ·  League $l260 ($diff260)"
    }
}

# Only immutable package records belong here. Apply the season limit after lookup.
$script:static270=@{Player=$null;Records=@{}}
function Read-Static270($player270,$source270,$book270,$entry270,$decoder270) {
    if ($script:static270.Player -cne $player270) {
        $script:static270=@{Player=$player270;Records=@{}}
    }
    $key270="$source270|$entry270"
    $items270=$script:static270.Records
    if (!$items270.ContainsKey($key270)) {
        $item270=$book270.GetEntry($entry270)
        if (!$item270) {
            if ($source270 -ne 'percentiles') { throw "Missing historical record $key270" }
            $items270[$key270]=$null
        } else {
            $reader270=[IO.StreamReader]::new($item270.Open())
            try { $items270[$key270]=$decoder270.DeserializeObject($reader270.ReadToEnd()) }
            finally { $reader270.Dispose() }
        }
    }
    return ,$items270[$key270]
}

function Get-KnownSF272($rows272,$limit272) {
    $sf272=@{Career=0}
    foreach ($r272 in $rows272) {
        if ($r272[0] -eq 'Career' -or $r272[2] -eq 'Total' -or [int]$r272[0] -gt $limit272 -or $null -eq $r272[24]) { continue }
        $key272=[string]$r272[0]
        $sf272[$key272]+=[int]$r272[24]
        $sf272.Career+=[int]$r272[24]
    }
    return $sf272
}
function Set-Rates272($cells272,$r272,$mode272,$sf272) {
    if ($mode272 -eq 'pitching') {
        if ([string]$r272[14] -in '0.0','0') {
            foreach ($stat272 in 'ERA','WHIP','H9','HR9','BB9','SO9') {
                if ($null -eq $cells272[$stat272].Value) {
                    $cells272[$stat272].ToolTipText='No outs recorded. This rate is undefined. Recorded events still count toward totals.'
                }
            }
        }
        return
    }
    if ($mode272 -ne 'batting') { return }
    if ($null -ne $r272[7] -and ([int]$r272[8]+[int]$r272[9]+[int]$r272[10] -gt [int]$r272[7] -or ($null -ne $r272[5] -and [int]$r272[7] -gt [int]$r272[5]))) {
        foreach ($stat272 in 'H','HR','BA','TB','SLG','OBP','OPS') {
            Add-ContextTip254 $cells272[$stat272] 'Historical source conflict. Hit counts are inconsistent. Original values preserved.'
        }
        return
    }
    if ($null -ne $r272[24] -or ($null -ne $r272[17] -and $null -ne $r272[19])) { return }
    foreach ($idx272 in 5,7,14,22) {
        if ($null -eq $r272[$idx272]) { return }
    }
    $known272=0
    if ($r272[0] -eq 'Career' -or $r272[2] -eq 'Total') {
        $known272=[int]$sf272[([string]$r272[0])]
    }
    $den272=[double]$r272[5]+$r272[14]+$r272[22]+$known272
    if ($den272 -le 0) { return }
    $ob272=([double]$r272[7]+$r272[14]+$r272[22])/$den272
    $values272=@{}
    if ($null -eq $r272[17]) { $values272.OBP=$ob272 }
    if ($null -eq $r272[19] -and $r272[5] -gt 0 -and $null -ne $r272[20]) {
        $values272.OPS=$ob272+[double]$r272[20]/$r272[5]
    }
    foreach ($name272 in $values272.Keys) {
        $cell272=$cells272[$name272]
        $cell272.Value=$values272[$name272].ToString('.000',[cultureinfo]::InvariantCulture)+'*'
        Add-ContextTip254 $cell272 "Estimate · Sacrifice-fly records are incomplete. Includes $known272 recorded SF and omits unknown SF."
    }
}

function Update-Source125($status125,$held125,$live125) {
    $state125=$script:caption125
    if (!$state125 -or $state125.Status -eq $status125) { return }
    $old125=$state125.Label
    $new125=$state125.Base
    $new125+=if ($held125 -and $state125.Record) { ' · Last verified APC row' } elseif ($live125 -and $state125.Record) { ' · Live APC card' } else { " · Saved season file · $script:readStatus" }
    if ($new125 -ne $old125) {
        if ($replayTitle.Text -eq $old125) { $replayTitle.Text=$new125 }
        foreach ($control125 in @($replayTitle,$state125.Row,$sampleParts[0],$sampleParts[2],$insightLine)) {
            if (!$control125) { continue }
            $tip125=$seasonTips.GetToolTip($control125)
            if ($tip125 -and $tip125.Contains($old125)) {
                $seasonTips.SetToolTip($control125,$tip125.Replace($old125,$new125))
            }
        }
        if ($insightLine.Tag.Source) { $insightLine.Tag.Source=$insightLine.Tag.Source.Replace($old125,$new125) }
        if ($script:pending122.Source) { $script:pending122.Source=$script:pending122.Source.Replace($old125,$new125) }
        $state125.Label=$new125
        Write-LoadTime 'Source caption updated in place'
    }
    $state125.Status=$status125
}

function Update-Card {
    # Local to this refresh, including nested calls to Get-ReplayRecord.
    $teamMatches126=@{}
    Receive-Roster126
    $game = @(Get-Process -Name Baseball2026,Baseball2027 -ErrorAction SilentlyContinue)
    if ($game.Count -ne 1) { if ($timer.Interval -ne 1200) { $timer.Interval=1200 }; Clear-Card 'Open one APC Baseball session (2026 or 2027)'; return }
    if (!$script:apcRoot) {
        if ([DateTime]::UtcNow -ge $script:nextFolderCheck) {
            $prompt = !$script:folderPrompted
            $script:folderPrompted = $true
            $script:nextFolderCheck = [DateTime]::UtcNow.AddSeconds(10)
            if ($prompt) { $timer.Stop() }
            try { Initialize-ApcFolder -Quiet:(!$prompt) }
            finally { if ($prompt) { $timer.Start() } }
        }
        if (!$script:apcRoot) { Clear-Card 'Open your league or choose Settings > Locate APC Data Folder'; return }
    }
    $poll122=$script:loadClock.ElapsedMilliseconds
    $root = [Windows.Automation.AutomationElement]::RootElement
    $pf = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::ProcessIdProperty,$game[0].Id)
    $wf = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::ControlTypeProperty,[Windows.Automation.ControlType]::Window)
    $titles = @(foreach ($w in $root.FindAll([Windows.Automation.TreeScope]::Children,$pf)) {
        foreach ($item in $w.FindAll([Windows.Automation.TreeScope]::Subtree,$wf)) {
            if ($item.Current.Name -match ' Statistics and Ratings$') { $cardWindow = $item }
            $item.Current.Name
        }
    })
    $players = @($titles | ForEach-Object { if ($_ -match '^(.+?) Statistics and Ratings$') { $Matches[1] } })
    if ($players.Count -eq 0) {
        if ($timer.Interval -ne 550) { $timer.Interval=550 }
    } elseif ($timer.Interval -ne 1200) { $timer.Interval=1200 }
    if (!$players.Count -and !$script:firstPlayerPlaced) {
        Start-Roster126
        if (!$script:books123.Count) { Start-IdleReplay124 }
    }
    if ($players.Count -ne 1) { $script:peekSelection=''; $script:placedCard=''; Clear-Card 'Open one APC player card'; return }
    $warm123.Stop()
    Write-LoadTime 'Player detected'
    $player = $players[0]
    $folder = Read-ApcSeason $script:apcRoot
    $nameKey = Convert-NameKey $player
    $years = @(Get-PlayerYears $folder $nameKey)
    Write-LoadTime 'First roster lookup complete'
    if (!$years.Count) { Clear-Card "No player-season record found for $player"; return }
    $windowToken="$($game[0].Id)|$folder|$nameKey|$($cardWindow.GetRuntimeId() -join '.')"
    $foreground=[CardOverlap]::GetForegroundWindow()
    if ($script:peekSelection -ne $windowToken -or
        ($foreground -eq [IntPtr]$cardWindow.Current.NativeWindowHandle -and $foreground -ne $script:lastForeground)) {
        $script:peekEvidence=@{}
        $script:peekToken=''
        $script:peekSelection=$windowToken
    }
    $script:lastForeground=$foreground
    $year = $years[0]
    if ($years.Count -gt 1) {
        $rosters = @($titles | ForEach-Object { if ($_ -match '^(.+?)\s+Roster\b') { $Matches[1].Trim() } } | Select-Object -Unique)
        $byNumber273=@{}
        foreach ($candidateYear in $years) {
            foreach ($key273 in $script:recordYears[$nameKey][$candidateYear].Keys) {
                $byNumber273[$key273]=$candidateYear
            }
        }
        $teamBytes=[IO.File]::ReadAllBytes((Join-Path $folder 'Teamdata'))
        if (!$teamBytes.Length -or $teamBytes.Length % 1000) { Clear-Card 'Roster is being updated. Retrying automatically.'; return }
        $possible273=@()
        if ($rosters.Count -eq 1) {
            $possible273=@(Find-Roster273 $teamBytes $byNumber273.Keys $rosters[0])
        }
        if ($possible273.Count -ne 1) {
            try { $heading=Get-IdentityHeading } catch { $heading='' }
            foreach ($line in ($heading -split '[\r\n]+')) {
                $clean=Convert-NameKey $line
                $offset=$clean.IndexOf($nameKey)
                if ($offset -lt 0) { continue }
                $headingTeam=$clean.Substring($offset+$nameKey.Length)
                if (!$headingTeam) { continue }
                $subset273=if ($possible273.Count) { $possible273 } else { $byNumber273.Keys }
                $fromHeading273=@(Find-Roster273 $teamBytes $subset273 $headingTeam)
                if ($fromHeading273.Count) { $possible273=$fromHeading273; break }
            }
        }
        if (!$possible273.Count) { Show-HeadingWait $windowToken $player; return }
        $matchedYears=@{}
        foreach ($n273 in $possible273) { $matchedYears[$byNumber273[$n273]]=$true }
        if ($matchedYears.Count -gt 1) {
            # A custom club can contain several seasons of one player.
            # Require one APC record plus an exact four-field historical line.
            $confirmed273=@{}
            $prior273=$script:readStatus
            try {
                foreach ($kind273 in 'identityBat','identityPitch') {
                    $text273=Get-CardHeading $cardWindow $game[0].Id -ReplayGrid -mode $kind273
                    $num273=Find-Season273 $possible273 $script:replayBytes $kind273 $text273
                    if (!$num273) { continue }
                    $y273=$byNumber273[$num273]
                    $idx273="$y273|$nameKey"
                    if (!$index.ContainsKey($idx273)) { continue }
                    if ($kind273 -eq 'identityBat') {
                        $slots273=0,2,3,6; $fields273=4,5,7,10; $prefix273=''
                    } else {
                        $slots273=0,1,3,4; $fields273=4,5,8,9; $prefix273='pitch/'
                    }
                    $cells273=$text273 -split '[|]'
                    $expected273=(@(foreach ($slot273 in $slots273) { [int]$cells273[$slot273] }) -join '|')
                    foreach ($choice273 in $index[$idx273]) {
                        $entry273=$prefix273+[string]$choice273[0]
                        if (!$history.GetEntry($entry273)) { continue }
                        foreach ($r273 in $json.DeserializeObject((Read-Entry $entry273))) {
                            if (Test-SeasonLine273 $r273 $y273 $fields273 $expected273) {
                                $confirmed273[$num273]=$true
                            }
                        }
                    }
                }
            } catch { $confirmed273.Clear() } finally { $script:readStatus=$prior273 }
            if ($confirmed273.Count -ne 1) { Clear-Card "Roster could not distinguish the $player seasons ($($years -join ', '))"; return }
            $year=$byNumber273[@($confirmed273.Keys)[0]]
        } else { $year=@($matchedYears.Keys)[0] }
    }
    $lookupFailure=$null
    do {
    $lookup = "$year|$nameKey"
    $shared195=$false
    $initialFallback=$false
    if (!$index.ContainsKey($lookup)) {
        # APC sometimes inserts standalone middle initials into the displayed name.
        $baseName=$player -replace '(?<=\s)\p{L}\.?(?=\s)',''
        $lookup="$year|$(Convert-NameKey $baseName)"
        $initialFallback=$true
    }
    if ($index.ContainsKey($lookup)) {
        $choices=$index[$lookup]
        $shared195=$script:sharedNames195.ContainsKey($lookup)
    } else {
        # Nicknames broaden the year/name search. The existing verification below
        # then requires historical stats or a matching club before opening a card.
        $parts=$baseName.Trim() -split '\s+',2
        $seen=@{}
        $choices=@(if ($parts.Count -eq 2) {
            $first=Convert-NameKey $parts[0]
            $family=Convert-NameKey $parts[1]
            foreach ($group in $script:givenNameGroups) {
                $variants=$group.Split(' ')
                if ($variants -notcontains $first) { continue }
                foreach ($variant in $variants) {
                    $aliasKey="$year|$variant$family"
                    if (!$index.ContainsKey($aliasKey)) { continue }
                    foreach ($candidate in $index[$aliasKey]) {
                        $person=[string]$candidate[0]
                        if (!$seen.ContainsKey($person)) {
                            $seen[$person]=$true
                            ,$candidate
                        }
                    }
                }
            }
        })
        if (!$choices.Count) { $lookupFailure="No historical match for $player in $year"; break }
    }
    $seasonRecordMap=$script:recordYears[$nameKey][[string]$year]
    $nameCollision=$choices.Count -gt 1
    $matchingClub=''
    if ($choices.Count -gt 1 -or $initialFallback) {
        $rosters=@($titles | ForEach-Object { if ($_ -match '^(.+?)\s+Roster\b') { $Matches[1].Trim() } } | Select-Object -Unique)
        if ($rosters.Count -eq 1) { $matchingClub=$rosters[0] }
        $nums=@($script:recordYears[$nameKey][[string]$year].Keys)
        if ($nums.Count -gt 1 -or !$matchingClub) {
            try {
                $caption=Get-IdentityHeading
                foreach ($line in ($caption -split '[\r\n]+')) {
                    if ($line -match '^\s*(?:#?\d+\s+)?(.+?)\s*[-–—]\s*(.+?)\s*$') {
                        $who=$Matches[1]; $club=$Matches[2].Trim()
                        if ((Convert-NameKey $who) -eq $nameKey) { $matchingClub=$club; break }
                    }
                }
            } catch {}
        }
        $number=Get-ReplayRecord $folder $nums $matchingClub
        if ($nums.Count -gt 1 -and !$number) {
            # The first numeric batting row is historical even during a live replay.
            $priorRead=$script:readStatus
            try {
                foreach ($kind in 'identityBat','identityPitch') {
                    $rowText=Get-CardHeading $cardWindow $game[0].Id -ReplayGrid -mode $kind
                    if (!$rowText) {
                        Read-UncoveredIdentity
                        $rowText=$script:peekEvidence[$kind]
                    }
                    $cells=@($rowText -split '[|]')
                    if ($kind -eq 'identityBat') {
                        $count=24; $slots=0,2,3,6; $fields=4,5,7,10; $prefix=''
                    } else {
                        $count=28; $slots=0,1,3,4; $fields=4,5,8,9; $prefix='pitch/'
                    }
                    if ($cells.Count -ne $count) { continue }
                    $values=@(foreach ($slot in $slots) { if ($cells[$slot] -match '^\d+$') { [int]$cells[$slot] } })
                    if ($values.Count -ne 4) { continue }
                    if (($kind -eq 'identityBat' -and !$values[1]) -or ($kind -eq 'identityPitch' -and !$values[2])) { continue }
                    $owners=@(foreach ($c in $choices) {
                        $entryKey=$prefix+[string]$c[0]
                        if (!$history.GetEntry($entryKey)) { continue }
                        foreach ($r in $json.DeserializeObject((Read-Entry $entryKey))) {
                            if ([string]$r[0] -eq [string]$year -and ($r[$fields] -join '|') -eq ($values -join '|')) { ,$c; break }
                        }
                    })
                    $records=@(foreach ($n in $nums) {
                        $offset=([int]$n-1)*1200
                        if ($kind -eq 'identityBat') {
                            if ([BitConverter]::ToUInt16($script:replayBytes,$offset+932) -eq $values[1] -and
                                [BitConverter]::ToUInt16($script:replayBytes,$offset+937) -eq $values[2]) { $n }
                        } elseif ($script:replayBytes[$offset+524] -eq $values[0] -and
                                  $script:replayBytes[$offset+525] -eq $values[1] -and
                                  $script:replayBytes[$offset+516] -eq $values[2]) { $n }
                    })
                    if ($owners.Count -eq 1 -and $records.Count -eq 1) {
                        $choices=$owners
                        $number=$records[0]
                        $selectedRecordMap=@{}
                        $selectedRecordMap[[string]$number]=$seasonRecordMap[[string]$number]
                        $seasonRecordMap=$selectedRecordMap
                        break
                    }
                }
            } catch {} finally { $script:readStatus=$priorRead }
        }
        $verified=@{}
        # Multiple APC stints can verify one historical person even with no readable club.
        $checkRecords=if ($number -gt 0) { $number } else { $nums }
        $recordIndex=0
        foreach ($record in $checkRecords) {
            $matchesForRecord=@{}
            $start=([int]$record-1)*1200
            $ab=[BitConverter]::ToUInt16($script:replayBytes,$start+932)
            $hits=[BitConverter]::ToUInt16($script:replayBytes,$start+937)
            $wins=$script:replayBytes[$start+524]
            $losses=$script:replayBytes[$start+525]
            $games=$script:replayBytes[$start+516]
            foreach ($candidate in $choices) {
                $pidKey=[string]$candidate[0]
                foreach ($entryName in @($pidKey,"pitch/$pidKey")) {
                    if (!$history.GetEntry($entryName)) { continue }
                    foreach ($r in $json.DeserializeObject((Read-Entry $entryName))) {
                        if ($r[0] -ne [string]$year) { continue }
                        if ($entryName -eq $pidKey) {
                            if ($ab -gt 0 -and $ab -eq $r[5] -and $hits -eq $r[7]) { $matchesForRecord[$pidKey]=$true }
                        } elseif ($games -gt 0 -and $games -eq $r[8] -and $wins -eq $r[4] -and $losses -eq $r[5]) { $matchesForRecord[$pidKey]=$true }
                    }
                }
            }
            if ($recordIndex -eq 0) { $verified=$matchesForRecord }
            else {
                foreach ($keyToCheck in @($verified.Keys)) {
                    if (!$matchesForRecord.ContainsKey($keyToCheck)) { $verified.Remove($keyToCheck) }
                }
            }
            $recordIndex++
        }
        if ($verified.Count) { $choices=@(foreach ($c in $choices) { if ($verified.ContainsKey([string]$c[0])) { ,$c } }) }
        if ($matchingClub -and ($choices.Count -gt 1 -or !$verified.Count)) {
            $clubChoices=@(foreach ($c in $choices) {
                foreach ($code in $c[1]) {
                    $team=[string]$teamNames["$year|$code"]
                    if ($team -eq $matchingClub -or $team.EndsWith(" $matchingClub",[StringComparison]::OrdinalIgnoreCase) -or $team.StartsWith("$matchingClub ",[StringComparison]::OrdinalIgnoreCase)) { ,$c; break }
                }
            })
            if ($shared195 -and !$verified.Count -and ($ab -gt 0 -or $games -gt 0)) {
                $lookupFailure="Historical stats conflict for $player in $year"
                break
            }
            if ($clubChoices.Count) { $choices=$clubChoices }
            elseif ($initialFallback -and !$verified.Count) { $lookupFailure="Could not verify $player in $year"; break }
        } elseif ($initialFallback -and !$verified.Count) { $lookupFailure="Could not verify $player in $year"; break }
    }
    # Never infer the winner of a primary/alias collision from suffixes alone.
    if ($shared195 -and $choices.Count -ne 1) {
        $lookupFailure="Ambiguous historical match for $player in $year"
        break
    }
    # Some historical aliases omit Jr. even when APC has two distinct records.
    if ($choices.Length -gt 1 -and $script:recordYears[$nameKey][[string]$year].Count -eq 1) {
        $claimed=@{}
        foreach ($suffix in 'jr','sr','ii','iii','iv') {
            $qualified=$nameKey+$suffix
            $qualifiedKey="$year|$qualified"
            if ($script:recordYears.ContainsKey($qualified) -and
                $script:recordYears[$qualified].ContainsKey([string]$year) -and
                $index.ContainsKey($qualifiedKey) -and $index[$qualifiedKey].Length -eq 1) {
                $claimed[[string]$index[$qualifiedKey][0][0]]=$true
            }
        }
        $remaining=@(foreach ($candidate in $choices) {
            if (!$claimed.ContainsKey([string]$candidate[0])) { ,$candidate }
        })
        if ($remaining.Count -eq 1) { $choices=$remaining }
    }
    if ($choices.Length -eq 1) { $id = $choices[0][0] }
    else {
        $teams = @($titles | ForEach-Object { if ($_ -match '^(.+?)\s+Roster\b') { $Matches[1].Trim() } })
        $aliases = @{'Los Angeles (N)'='LAN';'Sacramento'='ATH'}
        if ($teams.Count -ne 1 -or !$aliases.ContainsKey($teams[0])) { $lookupFailure="Multiple historical matches for $player"; break }
        $resolved = @(foreach ($candidate in $choices) { if ($candidate[1] -contains $aliases[$teams[0]]) { $candidate[0] } })
        if ($resolved.Count -ne 1) { $lookupFailure="Unresolved roster for $player"; break }
        $id = $resolved[0]
    }
    } while ($false)

    if ($lookupFailure) {
        $seasonRecordMap=$script:recordYears[$nameKey][[string]$year]
        $numbers=@($seasonRecordMap.Keys)
        if ($numbers.Count -ne 1) { Clear-Card $lookupFailure; return }
        $number=$numbers[0]
        if (!$script:legalAliases) {
            $script:legalAliases=$json.DeserializeObject([IO.File]::ReadAllText((Join-Path $PSScriptRoot '../Data/historical-aliases.json')))
        }
        $keyForAlias="$year|$nameKey"
        $candidates=$script:legalAliases[$keyForAlias]
        if (!$candidates -and !$index.ContainsKey($keyForAlias)) {
            $candidates=@(Get-Senior276 $player $year $index)
        }
        # A season-local mapping is an additional candidate subject to the same verification.
        $overrideFile=Join-Path $folder 'CareerCardAliases.csv'
        if (Test-Path -LiteralPath $overrideFile) {
            $overrides=@(Import-Csv -LiteralPath $overrideFile | Where-Object {
                $_.Year -eq [string]$year -and (Convert-NameKey $_.APCName) -eq $nameKey
            })
            if ($overrides.Count -eq 1) {
                $candidates=$index["$year|$(Convert-NameKey $overrides[0].HistoricalName)"]
            }
        }
        $offset=([int]$number-1)*1200
        $ab=[BitConverter]::ToUInt16($script:replayBytes,$offset+932)
        $hits=[BitConverter]::ToUInt16($script:replayBytes,$offset+937)
        $games=$script:replayBytes[$offset+516]
        $wins=$script:replayBytes[$offset+524]
        $losses=$script:replayBytes[$offset+525]
        $confirmed=@(foreach ($candidate in $candidates) {
            $person=[string]$candidate[0]
            $matched=$false
            foreach ($entry in $person,"pitch/$person") {
                if (!$history.GetEntry($entry)) { continue }
                foreach ($row in $json.DeserializeObject((Read-Entry $entry))) {
                    if ([string]$row[0] -ne [string]$year) { continue }
                    if ($entry -eq $person) {
                        if ($ab -gt 0 -and $ab -eq $row[5] -and $hits -eq $row[7]) { $matched=$true; break }
                    } elseif ($games -gt 0 -and $games -eq $row[8] -and $wins -eq $row[4] -and $losses -eq $row[5]) {
                        $matched=$true; break
                    }
                }
                if ($matched) { break }
            }
            if ($matched) { ,$candidate }
        })
        if ($confirmed.Count -ne 1) { Clear-Card $lookupFailure; return }
        $choices=$confirmed
        $id=$choices[0][0]
        $nameCollision=$false
        $matchingClub=''
    }
    $historical = $jerseys["$id|$year"]
    $seasonTeams = @(foreach ($candidate in $choices) { if ($candidate[0] -eq $id) { foreach ($c in $candidate[1]) { $c } } })
    $displayTeams = $seasonTeams
    $roster = @($titles | ForEach-Object { if ($_ -match '^(.+?)\s*Roster\b') { $Matches[1].Trim() } } | Select-Object -Unique)
    $recordView = if ($matchingClub) { $matchingClub } elseif ($roster.Count -eq 1) { $roster[0] }
    if ($seasonTeams.Count -gt 1 -or ($seasonRecordMap.Count -gt 1 -and !$recordView)) {
        # A city can own two stints. The open player's club takes precedence.
        try {
            $caption = Get-IdentityHeading
            foreach ($line in ($caption -split '[\r\n]+')) {
                if ($line -match '^\s*(?:#?\d+\s+)?(.+?)\s*[-–—]\s*(.+?)\s*$') {
                    $who = $Matches[1]; $club = $Matches[2].Trim()
                    if ((Convert-NameKey $who) -eq $nameKey) { $recordView = $club; break }
                }
            }
        } catch { } # An obscured heading can still be resolved by a unique roster.
        if ($recordView) {
            $label = ($recordView -replace '\s*\(([AN])\)$',' ($1)').Trim()
            $alias = @{'Chicago (A)'='CHA';'Chicago (N)'='CHN';'New York (A)'='NYA';'New York (N)'='NYN'}
            $selected = @(foreach ($code in $seasonTeams) {
                $team = [string]$teamNames["$year|$code"]
                if ($alias[$label] -eq $code -or $team -eq $label -or $team.StartsWith("$label ",[StringComparison]::OrdinalIgnoreCase) -or $team.EndsWith(" $label",[StringComparison]::OrdinalIgnoreCase)) { $code }
            })
            if ($selected.Count -eq 1) {
                $displayTeams = $selected
                if ($alias.ContainsKey($label)) { $recordView = $teamNames["$year|$($selected[0])"] }
            }
        }
    }
    $identity = "$folder|$year|$id|$($displayTeams -join ',')"
    $hasPitch = $null -ne $history.GetEntry("pitch/$id")
    $hasField = $null -ne $history.GetEntry("field/$id")
    $hasBat = $null -ne $history.GetEntry($id)
    if ($script:identity -ne $identity) {
        $script:markedSeasons.Clear()
        $script:gridSorts.Clear()
        $photoRecords=$seasonRecordMap
        if ($nameCollision -and $number -and $seasonRecordMap.ContainsKey([string]$number)) {
            $photoRecords=@{}
            $photoRecords[[string]$number]=$seasonRecordMap[[string]$number]
        }
        Set-PlayerPortrait $folder $year $player $id ($years.Count -gt 1) $nameCollision $photoRecords
        if (!$portrait.Image) {
            try {
                $frame=Get-CardHeading $cardWindow $game[0].Id -mode 'portrait' -CaptureOnly
                if ($frame.Png) {
                    $stream=[IO.MemoryStream]::new([byte[]]$frame.Png)
                    try {
                        $image=[Drawing.Image]::FromStream($stream)
                        try { $portrait.Image=[Drawing.Bitmap]::new($image) } finally { $image.Dispose() }
                    } finally { $stream.Dispose() }
                    $portrait.Visible=$true
                }
            } catch { }
        }
        $brandCodes = @(foreach ($code in $displayTeams) { Get-TeamCode $code })
        Set-TeamBrand $folder $year $brandCodes $seasonRecordMap ($seasonTeams.Count -gt 1 -and $displayTeams.Count -eq 1) $player
        Set-CrossEraLogo194 $folder $year $photoRecords
        Sync-Club191
        $script:identity = $identity
        $pitchFirst=$hasPitch -and (!$hasBat -or ($defaults.ContainsKey("$year|$id") -and !$battingFirst.ContainsKey("$year|$id")))
        $script:leadPitchTab=$pitchFirst
        $script:logPitch283=$pitchFirst
        $script:mode = if ($pitchFirst) { 'pitching' } elseif ($hasBat) { 'batting' } else { 'fielding' }
        $script:discipline=if ($post.GetEntry("Pitching/$id") -and ($script:mode -eq 'pitching' -or !$post.GetEntry("Batting/$id"))) { 'Pitching' } else { 'Batting' }
    }
    $replayMode = $script:mode -in 'batting','pitching'
    $jerseyKey = "$identity|$($cardWindow.Current.NativeWindowHandle)"
    if ($script:jerseyKey -ne $jerseyKey) {
        $script:jerseyKey = $jerseyKey
        $script:cardJersey = ''
        $script:nextJerseyRead = [datetime]::MinValue
    }
    if (!$historical -and !$script:cardJersey -and [datetime]::UtcNow -ge $script:nextJerseyRead) {
        $script:nextJerseyRead = [datetime]::UtcNow.AddSeconds(5)
        try {
            $caption = Get-IdentityHeading
            foreach ($line in ($caption -split '[\r\n]+')) {
                if ($line -match '^\s*#?\s*(\d{1,3})\s+(.+?)\s+[-–—]\s+\S') {
                    $digits = $Matches[1]
                    if ((Convert-NameKey $Matches[2]) -eq $nameKey) { $script:cardJersey = $digits; break }
                }
            }
        } catch { } # Some game headings are obscured or unavailable to Windows OCR.
    }
    $outsFile = $null
    if ($script:mode -eq 'fielding' -and $replay.Checked) { $outsFile = Get-Item -LiteralPath (Join-Path $folder 'BBPLAYER2') -ErrorAction SilentlyContinue }
    $liveStats=$null
    $liveText=''
    $heldStats=$false
    $cardKey="$identity|$script:mode|$($game[0].Id)|$($cardWindow.Current.NativeWindowHandle)|$recordView"
    if ($script:verifiedReplay.Key -ne $cardKey) { $script:verifiedReplay=$null }
    $script:readStatus="Waiting for APC $script:mode tab"
    if ($replay.Checked -and $replayMode -and $cardWindow) {
        try {
            $rowText=Get-CardHeading $cardWindow $game[0].Id -ReplayGrid -mode $script:mode
            if ($rowText) {
                $liveStats=Convert-LiveReplayRow $rowText $script:mode
                if (!$liveStats) { $script:readStatus='APC row failed validation' }
            }
            if ($liveStats) { $liveText=$rowText }
        } catch { $liveStats=$null; $script:readStatus=$_.Exception.GetBaseException().Message }
        $numbers=@($seasonRecordMap.Keys)
        $activeRecord=Get-ReplayRecord $folder $numbers $recordView
        if ($activeRecord) {
            # Compare this stint's saved batting totals, independent of unrelated file writes.
            $saved=Get-ReplayStats $script:replayBytes $activeRecord $script:mode
            $baseline=($saved.Keys | Sort-Object | ForEach-Object { "$_=$($saved[$_])" }) -join '|'
            $prior=$script:verifiedReplay
            if ($prior -and ($prior.Record -ne $activeRecord -or $prior.Baseline -ne $baseline)) {
                $prior=$null
                $script:verifiedReplay=$null
            }
            $progressField=if ($script:mode -eq 'pitching') { 'BF' } else { 'PA' }
            if ($prior -and (!$liveStats -or $liveStats[$progressField] -lt $prior.Stats[$progressField] -or
                ($script:mode -eq 'pitching' -and [double]$liveStats.IP -lt [double]$prior.Stats.IP))) {
                $liveStats=$prior.Stats
                $liveText=$prior.Text
                $heldStats=$true
                $script:readStatus='Holding verified replay row'
            } elseif ($liveStats) {
                $script:verifiedReplay=@{Key=$cardKey; Record=$activeRecord; Baseline=$baseline; Stats=$liveStats; Text=$liveText}
            }
        } else { $script:verifiedReplay=$null }
    }
    $projectionStamp = if ($replay.Checked) { Get-ProjectionStamp $folder }
    $stamp2104=if ($folder -and $replay.Checked -and $script:mode -in 'batting','fielding','pitching') { Get-AuditStamp295 $folder }
    $status123=if ($heldStats) { 'held' } elseif ($liveStats) { 'live' } else { $script:readStatus }
    $key = "$stamp2104|$($historical220.Checked)|$projectionStamp|$script:discipline|$script:logPitch283|$($byTeam.Checked)|$($replayOnly.Checked)|$($showUniform.Checked)|$($showStory.Checked)|$($showNick.Checked)|$($showTitles213.Checked)|$($art215.Checked)|$liveText|$($outsFile.LastWriteTimeUtc.Ticks)|$identity|$script:cardJersey|$script:mode|$($scope.Checked)|$($replay.Checked)|$script:recordStamp|$recordView"
    $script:waitingWindow=''
    $grid.ColumnHeadersVisible=$true
    $placementKey="$windowToken|$identity|$recordView"
    $placeCard=$placementKey -ne $script:placedCard
    if (!$placeCard -and $key -eq $script:lastKey) {
        Update-Source125 $status123 $heldStats $liveStats
        return
    }
    $script:caption125=$null
    $viewToken="$identity|$windowToken|$script:mode|$script:discipline|$script:logPitch283|$($byTeam.Checked)|$($scope.Checked)|$($replayOnly.Checked)|$($replay.Checked)"
    $restoreView=$script:gridReady -and $script:lastGridView -eq $viewToken
    $previousTop=$grid.FirstDisplayedScrollingRowIndex
    $previousX=$grid.HorizontalScrollingOffset
    $grid.PinTotal($null)
    $script:gridReady=$false
    $layoutButton.Visible=$false
    $splitButton285.Visible=$false
    $script:trend293=$null
    $script:targets292=$null
    $script:progress290=$null
    $script:pending122=$null
    $script:war2102=$null
    $script:splitContext285=$null
    $txPanel.Visible=$false
    $grid.Visible=$true
    if ($null -ne $script:heatLegend198) { $heatLegend198.Visible=$false }
    $script:statView=$null
    if ($script:count122 -lt 3) {
        $marks123=@{window=$windowToken;identity=$identity;view=$recordView;mode=$script:mode;jersey=$script:cardJersey;source=$status123;live=$liveText;save=$stamp2104;projection=$projectionStamp}
        $why123=if (!$script:marks123) { 'initial' } else {
            @($marks123.Keys | Where-Object { $marks123[$_] -ne $script:marks123[$_] }) -join ','
        }
        if (!$why123) { $why123='layout or invalidation' }
        $script:marks123=$marks123
        Write-LoadTime "Card $($script:count122+1) reason $why123"
    }
    $script:count122++
    $stage122=if ($script:count122 -le 3) { "Card $script:count122" }
    if ($stage122) { Write-LoadTime "$stage122 identity resolved (poll began $poll122 ms)" }
    $pace122=$null
    $source122=$null
    $selection242=$null
    $batch122=$script:mode -in 'batting','pitching','fielding'
    if ($batch122) {
        $oldCols122=$grid.AutoSizeColumnsMode
        $oldRows122=$grid.AutoSizeRowsMode
        $grid.AutoSizeRowsMode='None'
        $grid.AutoSizeColumnsMode='None'
    }
    try {
    $grid.Rows.Clear()
    $grid.DefaultCellStyle.Font=$script:statBodyFont
    $grid.DefaultCellStyle.Padding=[Windows.Forms.Padding]::new(5,4,5,4)
    $entry = $id
    if ($script:mode -eq 'pitching') {
        Set-Columns 'pitch-columns'
        $grid.Columns['FIP'].DisplayIndex=$grid.Columns['ERA'].DisplayIndex+1
        $grid.Columns['FIP'].ToolTipText='Fielding Independent Pitching. Lower is better. Career FIP weights seasons by innings pitched.'
        $entry = "pitch/$id"
        
    } elseif ($script:mode -eq 'fielding') {
        Set-Columns 'field-columns'
        [void]$grid.Columns.Add('PB','PB')
        [void]$grid.Columns.Add('Lg Fld%','Lg Fld%')
        $grid.Columns['PB'].DisplayIndex=$grid.Columns['SB'].DisplayIndex
        $grid.Columns['Lg Fld%'].DisplayIndex=$grid.Columns['Fld%'].DisplayIndex+1
        $grid.Columns['Lg Fld%'].ToolTipText='Historical league fielding percentage at this position and season'
        $grid.Columns['PB'].ToolTipText='Passed balls charged to the catcher'
        $entry = "field/$id"
    } else {
        Set-Columns 'columns'
        
    }
    if ($script:mode -in 'honors','milestones','transactions','award voting','postseason','game logs') {
        $entry = if ($hasBat) { $id } elseif ($hasPitch) { "pitch/$id" } else { "field/$id" }
    }
    $buttons['postseason'].Visible=$true
    $switchPost.Visible=($script:mode -eq 'postseason' -and $null -ne $post.GetEntry("Pitching/$id") -and $null -ne $post.GetEntry("Batting/$id"))
    $switchPost.Text=if ($script:discipline -eq 'Pitching') { 'Show batting' } else { 'Show pitching' }
    $buttons['award voting'].Visible = $true
    $buttons['game logs'].Visible=$true
    $buttons['milestones'].Visible = $true
    $buttons['honors'].Visible = $true
    $buttons['transactions'].Visible = $true
    $buttons['fielding'].Visible = $hasField
    $buttons['pitching'].Visible = $hasPitch
    $buttons['batting'].Visible = $hasBat
    foreach ($button in $buttons.Values) { if ($button.Tag -eq $script:mode) {
        $button.BackColor = $script:theme19.Active
        $button.ForeColor = if ($script:appearance191 -in 'TeamLight','TeamDark') { $script:theme19.ClubInk } else { [Drawing.Color]::White }
        $button.FlatAppearance.MouseOverBackColor=$button.BackColor
        $button.FlatAppearance.MouseDownBackColor=$button.BackColor
    } else {
        $button.BackColor = $script:theme19.Canvas
        $button.ForeColor = $script:theme19.Inactive
        $button.FlatAppearance.MouseOverBackColor=$script:theme19.Hover
        $button.FlatAppearance.MouseDownBackColor=$script:theme19.Pressed
    } }
    $nav.SuspendLayout()
    try {
        $tabOrder=@('batting','pitching','fielding','game logs','postseason','transactions','honors','award voting','milestones')
        if ($script:leadPitchTab) { $tabOrder[0]='pitching'; $tabOrder[1]='batting' }
        for ($ti=0; $ti -lt $tabOrder.Count; $ti++) {
            $navButton=$buttons[$tabOrder[$ti]]
            if ($nav.Controls.GetChildIndex($navButton) -ne $ti) { $nav.Controls.SetChildIndex($navButton,$ti) }
            $navButton.TabIndex=$ti
        }
    } finally { $nav.ResumeLayout($true) }
    $nav.Invalidate($true)
    $scope.Text = "Limit career to $year"
    $scope.Visible = $true
    $bio.Text = "  " + $bios[$id]
    $profile=Read-Static270 $id 'profile' $profiles $id $json
    $details270=$profile[3]
    $limit = if ($scope.Checked) { [int]$year } else { 9999 }
    $profileYear = $profile[2].Keys | Where-Object { [int]$_ -le $limit } | Sort-Object -Descending | Select-Object -First 1
    $info = @('','','',@())
    if ($profileYear) { $info = $profile[2][$profileYear] }
    if ($profile[0]) { $bio.Text = "  $($profile[0])    |    $($bios[$id])" }
    $summary.Text = "  $($info[0])"
    if ($info[1]) { $summary.Text += "    |    College: $($info[1])" }
    $summary.Visible = [bool]$summary.Text.Trim()
    $events = @()
    $awardEntry = $honorArchive.GetEntry($id)
    if ($awardEntry) {
        $reader = [IO.StreamReader]::new($awardEntry.Open())
        try { $events = $json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
    }
    $titleTips213=@{}
    # Normalize a fresh copy of the player events; preserve the source archive.
    foreach ($crown216 in $events) {
        if ($crown216[2] -notin 'Triple Crown','Pitching Triple Crown') { continue }
        $yr216=[int]$crown216[0]
        $key216="$id|$yr216"
        if ($yr216 -eq 2024 -and $id -in 'salech01','skubata01') {
            $crown216[2]='Pitching Triple Crown'
            $crown216[4]='PTC'
        }
        if ($key216 -eq 'duffyhu01|1894') {
            $crown216[2]='Triple Crown (disputed)'
            $crown216[3]='NL RBI · Sam Thompson 149, Hugh Duffy 145'
            $crown216[4]=''
            continue
        }
        if ($crownDetails216.ContainsKey($key216)) {
            $crown216[3]=$crownDetails216[$key216]
            if ($yr216 -eq $year) { $titleTips213[$crown216[2]]="$yr216 · $($crown216[3])" }
        }
    }
    $ott215=$false
    $titleEvents213=[Collections.ArrayList]::new()
    if ($leaders213.ContainsKey($id)) {
        foreach ($lead213 in $leaders213[$id]) {
            if ([int]$lead213[0] -gt $limit) { continue }
            $label213=$labels213[$lead213[2]]
            $share213=if ($lead213[5] -gt 1) { " · tied ($($lead213[5]) players)" } else { '' }
            $result213="$($lead213[3]) · $($lead213[4]) $($lead213[2])$share213"
            if ($lead213[2] -eq 'BA' -and $lead213[0] -eq 1910 -and $lead213[3] -eq 'AL') { $result213+=' · Official title (disputed)' }
            if ($lead213[2] -eq 'ERA' -and $lead213[0] -eq 1981 -and $lead213[3] -eq 'AL') { $result213+=' · Exact innings (original award to McCatty)' }
            if ($lead213[3] -eq 'NL') {
                if ($lead213[2] -eq 'HR' -and $lead213[0] -ge 1959) {
                    $result213+=' · Mel Ott Memorial Award'
                    if ($lead213[0] -eq $year) { $ott215=$true }
                }
                if ($lead213[2] -eq 'SB' -and $lead213[0] -ge 1978) { $result213+=' · Lou Brock Award' }
            }
            if ($lead213[2] -eq 'BA' -and $lead213[0] -ge 2016) {
                if ($lead213[3] -eq 'AL') { $result213+=' · Rod Carew' } else { $result213+=' · Tony Gwynn' }
            }
            [void]$titleEvents213.Add([object[]]@($lead213[0],$lead213[1],$label213,$result213,''))
            if ($lead213[0] -eq $year) { $titleTips213[$label213]="$year · $result213" }
        }
    }
    if ($showTitles213.Checked -or $script:mode -eq 'honors') {
        foreach ($row213 in $titleEvents213) { $events+=,($row213) }
    }
    $seasonNames = @(foreach ($eventRow in $events) { if ($eventRow[0] -eq $year -and $eventRow[2] -ne 'Triple Crown (disputed)' -and ($eventRow[2] -in @('Triple Crown','Pitching Triple Crown') -or $showTitles213.Checked -or !$titleTips213.ContainsKey($eventRow[2]))) { $eventRow[2] } })
    $details.Visible = $true
    $link254=$script:playerLinks254[$id]
    $script:reference = $profile[1]
    $seasonTips.SetToolTip($web,(Get-PlayerNote254 $id $link254))
    $web.Visible = [bool]$script:reference
    $script:profileText = (@($bio.Text.Trim(),$info[0],$info[1]) + @('','Honors') + @($info[3])) -join [Environment]::NewLine
    if (!$info[2]) { $script:profileText += "No recorded honors in this range." }
    $script:bioLimit = $limit
    $script:visibleFamily = @(Get-BaseballFamily $id $limit)
    $note = $bioExtras.stories[$id]
    if ($note -and [int]$note[0] -le $limit) {
        $script:profileText = (@('Behind the card', $note[1], $note[2], ('Source: ' + $note[3]), $note[4], '', $script:profileText) -join [Environment]::NewLine)
    }
    if ($script:visibleFamily.Count) {
        $script:profileText += ([Environment]::NewLine * 2) + ((@('Baseball family') + @($script:visibleFamily | ForEach-Object { $_.Label }) + @('', $familyCredit)) -join [Environment]::NewLine)
    }
    $traits = @()
    $positionYear = $profile[2].Keys | Where-Object { [int]$_ -le [int]$year } | Sort-Object -Descending | Select-Object -First 1
    $pos=''
    $positionBadge.Text = ''
    if ($positionYear -and $profile[2][$positionYear][0] -match '^Primary position:\s*([^|]+)') {
        $pos = $Matches[1].Trim()
        $positionNames = @{P='Pitcher';C='Catcher';'1B'='First base';'2B'='Second base';'3B'='Third base';SS='Shortstop';LF='Left field';CF='Center field';RF='Right field';OF='Outfield';DH='Designated hitter'}
        $positionBadge.Text = if ($positionNames.ContainsKey($pos)) { $positionNames[$pos] } else { $pos }
    }
    $positionBadge.Visible = [bool]$positionBadge.Text
    $positionBadge.Width = $positionBadge.PreferredWidth + 22
    $positionBadge.ForeColor = $status.ForeColor
    $positionBadge.BackColor = $status.BackColor
    $lifeFacts = @(foreach ($fact in $details270['color']) {
        if ([int]$fact[0] -le $limit) { "$($fact[1])  ·  $($fact[2])" }
    })
    if ($lifeFacts.Count) {
        $script:profileText += ([Environment]::NewLine * 2) + ($lifeFacts -join [Environment]::NewLine)
    }
    $extraLines=@()
    $bioEntry=$bioArchive.GetEntry($id)
    if ($bioEntry) {
        $reader=[IO.StreamReader]::new($bioEntry.Open())
        try { $seasonNotes=$json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
        $extraLines=@($seasonNotes[[string]$year] | Where-Object { $_ })
        if ($extraLines.Count) { $script:profileText += [Environment]::NewLine + ($extraLines -join [Environment]::NewLine) }
    }
    $schoolStory=''
    if ($info[1] -and $info[0] -match 'MLB debut:\s*(\d{4})-') {
        $debutYear=[int]$Matches[1]
        $lastSchoolYear=0
        $schools=@()
        foreach ($schoolDetail in ($info[1] -split '; ')) {
            if ($schoolDetail -notmatch '^(.+) \(([0-9, ]+)\)$') { continue }
            $schoolName=$Matches[1]
            $schoolYears=$Matches[2] -split ', *'
            foreach ($schoolYear in $schoolYears) {
                $y=[int]$schoolYear
                if ($y -gt $debutYear -or $y -gt $limit -or $y -lt $lastSchoolYear) { continue }
                if ($y -gt $lastSchoolYear) { $schools=@(); $lastSchoolYear=$y }
                $schools+=$schoolName
            }
        }
        if ($schools.Count) {
            $schoolStory='College to MLB  ·  ' + ($schools -join ' and ') + " ($lastSchoolYear)"
            $gap=$debutYear-$lastSchoolYear
            $timing=if ($gap -eq 0) { 'the same year' } elseif ($gap -eq 1) { 'one year later' } else { "$gap years later" }
            $schoolStory+=". Made his MLB debut $timing ($debutYear)."
            $script:profileText += [Environment]::NewLine + $schoolStory
        }
    }
    # Suppress only the generic draft/debut line for the same draft year.
    $draft17=$note -and [int]$note[0] -le $limit -and $note[2] -match '\bdrafted\b'
    $draftYear17=if ($draft17) { [string]$note[0] } else { '' }
    $bioLines=@(
        if ($note -and [int]$note[0] -le $limit) {
            $heading17=[string]$note[1]
            if ($draft17 -and "$heading17 $($note[2])" -notmatch $draftYear17) { $heading17+=" ($draftYear17)" }
            "$heading17  ·  $($note[2])"
        }
        if ($script:visibleFamily.Count) {
            'Baseball family  ·  ' + (($script:visibleFamily | Select-Object -First 2 | ForEach-Object { $_.Label }) -join ' / ')
        }
        if ($extraLines.Count) {
            # Prefer a specific draft, signing, return or defensive role over a generic debut.
            $specific=@($extraLines | Where-Object { $_ -notlike 'He began his major-league career*' })
            if ($draft17) {
                $specific=@($specific | Where-Object { $_ -notlike "* drafted him in $draftYear17.*" })
            }
            if ($specific.Count) { $specific[([int]$year % $specific.Count)] }
            elseif (!$lifeFacts.Count -and !$draft17) { $extraLines[0] }
        }
        $firstFact=$lifeFacts | Select-Object -First 1
        if ($schoolStory -and (!$firstFact -or $firstFact -like 'College baseball*')) { $schoolStory }
        elseif ($firstFact) { $firstFact }
    )
    $careerYears=$details270['careerContext']
    if ($careerYears -and $careerYears.ContainsKey([string]$year)) {
        $careerLine=$careerYears[[string]$year]
        if (!$bioLines.Count) { $bioLines+= $careerLine }
        $script:profileText += ([Environment]::NewLine * 2) + $careerLine
    }
    if (!$bioLines.Count -and $details270.ContainsKey('origins')) {
        $origin=$details270['origins']
        if ([int]$origin[0] -le $limit) {
            $bioLines+= "First major-league season  ·  $($profile[0]) played for the $($origin[1] -join ' and the ') in $($origin[0])."
        }
    }
    $highlightKey=if ($script:mode -eq 'pitching' -or ($script:mode -ne 'batting' -and $defaults.ContainsKey("$year|$id"))) { "pitch/$id" } else { $id }
    $featuredText221=''
    $priorStory222=$featured221.Tag
    $featured221.Tag=$null
    $featured221.Cursor=[Windows.Forms.Cursors]::Default
    $seasonTips.SetToolTip($featured221,'')
    if ($historical220.Checked -and $script:storyBook220) {
        $seasonLines220=@(Get-SeasonStory220 $script:storyBook220 $json $highlightKey $year)
        if ($seasonLines220.Count) {
            $storyRole220=if ($highlightKey -like 'pitch/*') { 'Pitching' } else { 'Batting' }
            $selection222="$identity|$highlightKey|$year"
            $pos222=0
            if ($priorStory222 -and $priorStory222.Selection -eq $selection222 -and $priorStory222.Position -lt $seasonLines220.Count) {
                $pos222=$priorStory222.Position
            }
            $featured221.Tag=@{ Selection=$selection222; Position=$pos222; Year=$year; Lines=$seasonLines220 }
            $featuredText221=Format-Story222 $featured221.Tag
            if ($seasonLines220.Count -gt 1) {
                $featured221.Cursor=[Windows.Forms.Cursors]::Hand
                $seasonTips.SetToolTip($featured221,'Click or press F6 for the next story. Right-click or press Shift+F6 to go back.')
            }
            $break220=[Environment]::NewLine
            $script:profileText="$year in context  ·  $storyRole220" + $break220 +
                ($seasonLines220 -join ($break220+$break220)) + $break220 +
                'Based on historical regular-season records through the selected year.' +
                $break220 + $break220 + $script:profileText
        }
    }
    $key206="$id|$year|$limit"
    if ($script:profileKey206 -ne $key206) {
        $script:profileOpen206=($script:density208 -eq 'Expanded')
        $script:profileKey206=$key206
    }
    $stories206=@($bioLines | Where-Object { $_ -and $_ -ne $schoolStory } | Select-Object -Unique)
    $collegeDescription.Text=if ($schoolStory) { $schoolStory.Substring('College to MLB'.Length).TrimStart() } else { '' }
    $profileTitle110.Tag=@{
        Featured=$featuredText221
        First=[string]($stories206 | Select-Object -First 1)
        All=($stories206 -join [Environment]::NewLine)
        School=[bool]$schoolStory
        More=if ($featuredText221) { $stories206.Count -gt 0 -or [bool]$schoolStory } else { $stories206.Count -gt 1 -or ($stories206.Count -gt 0 -and $schoolStory) }
    }
    Show-Profile206
    $warLine.Visible=$false
    $warLine.Text=''
    $warLine.Tag=$null
    $warYear=$null
    $warInfo=$null
    $warEntry=$teamCareerArchive.GetEntry("war/$id")
    if ($warEntry -and $history.GetEntry("careerwar/$id")) {
        $warYears=Read-Static270 $id 'history' $history "careerwar/$id" $json
        $warYear=$warYears.Keys | Where-Object { [int]$_ -le $limit } | Sort-Object -Descending | Select-Object -First 1
        if ($warYear) {
            $warInfo=Read-Static270 $id 'teams' $teamCareerArchive "war/$id" $json
            $warMode=if ($script:mode -eq 'fielding') { 'fielding' } elseif ($highlightKey -like 'pitch/*') { 'pitching' } else { 'batting' }
            $warCaption=if ($scope.Checked) { "Career through $year" } else { 'Full career' }
            $peakValues=$warInfo[0][$warYear]
            $warLine.Text=Format-WarLine $warMode $warYears[$warYear] $peakValues $warCaption
            $warLine.Tag=$warLine.Text
            $valueTitle110.Text=if ($scope.Checked) { "CAREER VALUE  ·  THROUGH $year" } else { 'CAREER VALUE  ·  FULL CAREER' }
            $warLine.Visible=[bool]$warLine.Text
            $peakTip=if ($warMode -eq 'pitching') { "Pitching bWAR $($peakValues[2])" } elseif ($warMode -eq 'fielding') { "dWAR $($peakValues[1])" } else { "bWAR $($peakValues[0])    dWAR $($peakValues[1])" }
            $seasonTips.SetToolTip($warLine,"Best recorded seasons by unrounded WAR    $peakTip`n* Partial coverage. Historical seasons only. Batting bWAR already includes defense.")
        }
    }
    $leagueSummary.Tag=$null
    $leagueSummary.Text=''
    $rankSummaryEntry=$summaryArchive.GetEntry($highlightKey)
    if ($rankSummaryEntry) {
        $reader=[IO.StreamReader]::new($rankSummaryEntry.Open())
        try { $playerRanks=$json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
        $rankLines=$playerRanks[[string]$year]
        if ($rankLines) {
            $leagueSummary.Tag=@($rankLines)
            $leagueSummary.Text="$year league ranks   " + ($rankLines -join '   ·   ')
            $script:profileText += [Environment]::NewLine + $leagueSummary.Text
        }
    }
    $leagueSummary.Visible=[bool]$leagueSummary.Text
    $highlightEntry=$highlightArchive.GetEntry($highlightKey)
    $seasonHighlight.Text=''
    if ($highlightEntry) {
        $reader=[IO.StreamReader]::new($highlightEntry.Open())
        try { $line=$json.DeserializeObject($reader.ReadToEnd())[[string]$year] } finally { $reader.Dispose() }
        if ($line) {
            $seasonHighlight.Text=$line
            if ($line -match '^New personal best in (hits|home runs|strikeouts|wins|RBI) \((\d+)\), up from (\d+) in (\d+)\.$') {
                $seasonHighlight.Text="$($Matches[2]) $($Matches[1])   ·   Previous career high: $($Matches[3]) in $($Matches[4])"
            }
        }
    }
    $seasonHighlight.Visible=[bool]$seasonHighlight.Text
    $traits += @(($bios[$id] -split '\s*\|\s*') | Where-Object { $_ -match '^(Bats|Throws) ' })
    $rangeNumbers=@($seasonRecordMap.Keys)
    $rangeRecord=Get-ReplayRecord $folder $rangeNumbers $recordView
    if ($rangeRecord -gt 0 -and $rangeRecord * 1200 -le $script:replayBytes.Length) {
        $positions=@('P','C','1B','2B','3B','SS','LF','CF','RF')
        $offset=($rangeRecord-1)*1200+616
        $rangeLabels=@(for ($j=0; $j -lt $positions.Count; $j++) {
            $rating=$script:replayBytes[$offset+$j]
            if ($rating -gt 0) { "$($positions[$j]) $rating" }
        })
        if ($rangeLabels.Count) {
            $labels=@(foreach ($label in $rangeLabels) {
                $abbr,$value=$label -split ' '
                if ($abbr -eq $pos) { "$($positionNames[$pos]) ($value)" } else { "$abbr ($value)" }
            })
            $positionBadge.Text=$labels -join '   /   '
            $positionBadge.Visible=$true
            $positionBadge.Width=$positionBadge.PreferredWidth+22
        }
    }
    $summary.Text = $traits -join '   ·   '
    $summary.Height=$summary.Font.Height+12
    $summary.Visible=($traits.Count -gt 0)
    $highlightCaption.Text="$year  SEASON SNAPSHOT"
    $highlightCaption.Visible=([bool]$seasonHighlight.Text -or [bool]$leagueSummary.Text)
    $summary.Visible=$false
    foreach ($row in @($physicalRow,$datesRow)) {
        while ($row.Controls.Count) { $row.Controls[0].Dispose() }
    }
    $otherFacts=@(foreach ($vital in ($bios[$id] -split '\s*\|\s*')) {
        if ($vital -match '^(Bats|Throws) (.+)$') {
            $caption=$Matches[1]; $hand=$Matches[2]
            $hands=@{R='Right';L='Left';B='Both';S='Switch'}
            if ($hands.ContainsKey($hand)) { $hand=$hands[$hand] }
            Add-Vital $physicalRow $caption $hand
        } elseif ($vital -match '^Born (.+)$') {
            Add-Vital $datesRow 'Born' (Format-BioDate $Matches[1])
        } elseif ($vital -match '^\d+ ft') { Add-Vital $physicalRow 'Height' $vital }
        elseif ($vital -match '^\d+ lb') { Add-Vital $physicalRow 'Weight' $vital }
        elseif ($vital) { $vital }
    })
    foreach ($fact in ($info[0] -split '\s*\|\s*')) {
        if ($fact -match '^MLB debut:\s*(.+)$') { Add-Vital $datesRow 'MLB debut' (Format-BioDate $Matches[1]) }
    }
    $physicalRow.Visible=$physicalRow.Controls.Count -gt 0
    $datesRow.Visible=$datesRow.Controls.Count -gt 0
    $facts.Text=$otherFacts -join '   ·   '
    $facts.Visible=[bool]$facts.Text
    $key14="$id|$year"
    if ($script:honorKey14 -ne $key14) { $script:expanded14=($script:density208 -eq 'Expanded'); $script:honorKey14=$key14 }
    $seasonHonor.Tag=$null
    if ($seasonNames.Count) {
        $prefix14="$year HONORS    "
        $seasonHonor.Tag=@{
            Short=$prefix14+(($seasonNames | Select-Object -First 3) -join '  ·  ')
            Full=$prefix14+($seasonNames -join '  ·  ')
            Extra=$seasonNames.Count-3
        }
    }
    Show-SeasonAwards14
    $hallYear=$null
    $awardCounts = @{}
    foreach ($ev in $events) {
        if ([int]$ev[0] -gt $limit) { continue }
        if ($ev[2] -eq 'Hall of Fame (Player)' -and (!$hallYear -or [int]$ev[0] -lt $hallYear)) { $hallYear=[int]$ev[0] }
        if (!$showTitles213.Checked -and $ev[2] -notin @('Triple Crown','Pitching Triple Crown') -and $labels213.ContainsValue($ev[2])) { continue }
        if ($ev[2] -eq 'Triple Crown (disputed)') { continue }
        $awardCounts[[string]$ev[2]] += 1
    }
    $playerWinningClubs=@($championshipClubs[$id] | Where-Object { $_ })
    $wonYears=@(foreach ($winningClub in $playerWinningClubs) {
        $wonYear=[int]($winningClub.Split('|')[0])
        if ([int]$wonYear -le $limit) { $wonYear }
    })
    if ($wonYears.Count) {
        $awardCounts['World Series Winner']=$wonYears.Count
        $winnerBadge=$awardControls['World Series Winner']
        foreach ($part in @($winnerBadge.Panel,$winnerBadge.Icon,$winnerBadge.Caption)) {
            $seasonTips.SetToolTip($part,($wonYears -join ', '))
        }
    }
    $badgeCount=0
    foreach ($code215 in $tiles215.Keys) {
        $name215=$labels213[$code215]
        $tile215=$tiles215[$code215]
        $icon215=if ($art215.Checked) { $images215[$tile215] } else { $letters215[$code215] }
        $awardControls[$name215].Icon.Image=$icon215
        $seasonIcons[$name215].Image=$icon215
    }
    if ($ott215 -and $art215.Checked) { $seasonIcons['Home Run Leader'].Image=$images215[1] }
    $honors.SuspendLayout()
    foreach ($title in $awardControls.Keys) {
        $badge=$awardControls[$title]
        $badge.Panel.Visible=$awardCounts.ContainsKey($title)
        if ($awardCounts.ContainsKey($title)) {
            $badge.Caption.Text=if ($title -eq 'Hall of Fame (Player)') { "Hall of Fame · $hallYear" } else { "$($badge.Caption.Tag) ×$($awardCounts[$title])" }
            $badgeYears=if ($title -eq 'World Series Winner') { $wonYears } else {
                foreach ($awardEvent in $events) {
                    if ($awardEvent[2] -eq $title -and [int]$awardEvent[0] -le $limit) { [int]$awardEvent[0] }
                }
            }
            $historyTip="$title`n$(($badgeYears | Sort-Object -Unique) -join ', ')"
            foreach ($badgeComponent in @($badge.Panel,$badge.Icon,$badge.Caption)) {
                $seasonTips.SetToolTip($badgeComponent,$historyTip)
            }
            $badgeCount++
        }
    }
    $period=if ($scope.Checked) { "Through $year" } else { 'Full career' }
    $awardPeriod.Text=if ($badgeCount) { $period.ToUpperInvariant() } else { "$period · View honors ›" }
    $awardPeriod.Visible=($awardCounts.Count -gt 0)
    $honors.Visible=($awardCounts.Count -gt 0 -or $seasonNames.Count -gt 0)
    $honors.ResumeLayout()
    Show-NumberHistory $id $limit
    if ($stage122) { Write-LoadTime "$stage122 header loaded" }
    $cardRows = $json.DeserializeObject((Read-Entry $entry))
    $tipLeagues=@($(foreach ($tipRow in $cardRows) {
        if ($tipRow[0] -eq $year -and $tipRow[2] -ne 'Total' -and $tipRow[3]) { [string]$tipRow[3] }
    }) | Sort-Object -Unique)
    $tipSeason=[string]$year
    if ($tipLeagues.Count -eq 1) {
        if ($tipLeagues[0] -eq 'AL') { $tipSeason+=' · American League' }
        if ($tipLeagues[0] -eq 'NL') { $tipSeason+=' · National League' }
    }
    $replay.Visible = $replayMode -or $script:mode -eq 'fielding'
    $showStory.Visible=$replayMode
    $showStory.Enabled=$replay.Checked
    $insightLine.Visible=$false
    $insightLine.Text=''
    $replayOnly.Visible=$replay.Visible
    $replayOnly.Enabled=$replay.Checked
    $script:boardAvailable15=$replay.Checked -and $replayMode
    $live.Visible = $script:boardAvailable15
    $replayTeam = $null
    $stintStats = @{}
    $headerClub = $null
    $savedRows2104=@{}
    $projectionRecords=@{}
    if ($live.Visible) {
        $sampleStrip.Visible=$false
        $seasonTrack12.Visible=$false
        $seasonTrack12.Tag=$null
        $replayTitle.Visible=$true
        $seasonTips.SetToolTip($replayTitle,'')
        $replayTitle.Text = "$year Replay · Team stint unresolved"
        $replayMinWidth = 0
        foreach ($t in $replayTables.Values) { $t.Panel.Visible = $false }
        $live.Height = $replayTitle.Height + $live.Padding.Vertical
        $nums = @($seasonRecordMap.Keys)
        $number = Get-ReplayRecord $folder $nums $recordView
        $candidates = @($cardRows | Where-Object { $_[0] -eq $year -and ($displayTeams -contains $_[2] -or $_[2] -eq 'Total') })
        if (!$number -and $seasonTeams.Count -gt 1) {
            $played = @()
            foreach ($clubCode in $seasonTeams) {
                $clubName = $teamNames["$year|$clubCode"]
                if (!$clubName) { continue }
                $clubRecord = Get-ReplayRecord $folder $nums $clubName
                if (!$clubRecord) { continue }
                $clubRows = @($cardRows | Where-Object { $_[0] -eq $year -and $_[2] -eq $clubCode })
                $verified = @(Find-ReplayLines $clubRecord $clubRows)
                if ($verified.Count -ne 1) { continue }
                $projectionRecords[$clubCode]=$clubRecord
                $stintStats[$clubCode] = Get-ReplayStats $script:replayBytes $clubRecord $script:mode
                if ($stintStats[$clubCode].G -gt 0) { $played += $clubCode }
            }
            if ($stintStats.Count) { $replayTitle.Text = "$year Replay · See team rows below" }
            if ($played.Count -eq 1) {
                $headerClub = $played[0]
                $replayTeam = $headerClub
            }
        }
        if ($number) {
            $matching = @(Find-ReplayLines $number $candidates)
            if ($matching.Count -eq 1) { $replayTeam = $matching[0][2] }
            elseif ($candidates.Count -eq 1) { $replayTeam = $candidates[0][2] }
            if ($null -ne $replayTeam) { $projectionRecords[$replayTeam]=[int]$number; $stintStats[$replayTeam] = Get-ReplayStats $script:replayBytes $number $script:mode }
        }
        if ($null -ne $replayTeam) {
                if ($number -and $nums.Count -gt 1 -and $seasonTeams.Count -gt 1 -and !$nameCollision -and !$initialFallback) {
                    $lines2911=@($cardRows | Where-Object { $_[0] -eq $year })
                    $other2911=Get-OtherStints2911 $nums $lines2911 $number $replayTeam $projectionRecords
                    foreach ($code2911 in $other2911.Keys) { $stintStats[$code2911]=$other2911[$code2911] }
                }
                $boardClub2912=$replayTeam
                $savedProjection=$stintStats[$replayTeam]
                $combine2912=Test-Complete2912 $stintStats $cardRows $year
                if ($combine2912) {
                    $allSaved2912=Merge-Replay2912 $stintStats.Values $script:mode
                    if (!$allSaved2912) { $combine2912=$false }
                    else { $savedProjection=$allSaved2912 }
                }
                $projectionRecord=if ($number) { $number } else { $projectionRecords[$replayTeam] }
                $teamGames=if ($replayTeam -ne 'Total') { Get-ProjectionGames $folder $projectionRecord $year $replayTeam }
                $seasonGames=0
                if ($teamGames) { $seasonGames=[int]$script:seasonByRecord[[int]$projectionRecord] }
                $scheduleKnown=($seasonGames -gt 0)
                if (!$scheduleKnown) { $seasonGames=[Math]::Max(162,[int]$teamGames) }
                $projectionTip='Projection unavailable: check that the player has saved appearances and that the team roster accounts for its completed games.'
                if ($teamGames -and $savedProjection.G -gt 0 -and $savedProjection.G -le $teamGames) {
                    $projectionTip=if ($scheduleKnown) { "$teamGames of $seasonGames team games completed · APC schedule." } else { "$teamGames games saved · Schedule unavailable. Using a $seasonGames-game benchmark." }
                    if ($script:mode -eq 'pitching') {
                        $projectionTip+=" Projected appearances: $([Math]::Round([double]$seasonGames*$savedProjection.G/$teamGames)). Starts: $([Math]::Round([double]$seasonGames*$savedProjection.GS/$teamGames))."
                    }
                }
                if ($replayTeam -ne 'Total' -and $projectionRecord -and $script:projectionNotes1932) {
                    $projectionTip+=' '+$script:projectionNotes1932[[int]$projectionRecord]
                }
                if (!$combine2912 -and $savedProjection.G -gt 0 -and $link254 -and $replayTeam -ne 'Total') {
                    $length290=0
                    if ($scheduleKnown -and $projectionRecord -and $script:clubsByPlayer1934) {
                        $clubs290=$script:clubsByPlayer1934[[int]$projectionRecord]
                        if ($clubs290.Count -eq 1 -and $clubs290[0].Code -eq $replayTeam -and $clubs290[0].Year -eq $year -and $savedProjection.G -le $teamGames) {
                            $length290=$seasonGames
                        }
                    }
                    $script:progress290=@{Name=$player;Year=$year;Club=$replayTeam;Retro=$link254[1];Mode=$script:mode
                        Pitch=($script:mode -eq 'pitching');Saved=$savedProjection.Clone();Played=$teamGames;Length=$length290}
                }
                if ($script:mode -in 'batting','pitching' -and $savedProjection.G -gt 0) {
                    $label2101=if ($combine2912) { ($stintStats.Keys | Sort-Object) -join ' + ' } else { $replayTeam }
                    $savedParts2102=@($savedProjection.Clone())
                    if ($combine2912) { $savedParts2102=@(foreach ($part2102 in $stintStats.Values) { if ($part2102.G) { $part2102.Clone() } }) }
                    $script:war2102=@{Pitch=($script:mode -eq 'pitching');Parts=$savedParts2102;Name=$player;Year=$year;Club=$label2101;Stats=$savedProjection.Clone();Stamp=$script:recordStamp}
                }
                if ($script:war2102) {
                    foreach ($team2104 in $stintStats.Keys) {
                        $savedRows2104[$team2104]=$stintStats[$team2104].Clone()
                        if ($script:war2102.Pitch) { $savedRows2104[$team2104].Record2108=[int]$projectionRecords[$team2104] }
                    }
                    $ids2104=@(foreach ($team2104 in $savedRows2104.Keys) {
                        if ($combine2912 -or $team2104 -eq $replayTeam) { [int]$projectionRecords[$team2104] }
                    })
                    $script:war2102.Records=$ids2104
                    if ($script:war2102.Pitch) {
                        $script:war2102.Parts=@(foreach ($club2108 in $savedRows2104.Keys) {
                            if (($combine2912 -or $club2108 -eq $replayTeam) -and $savedRows2104[$club2108].G) { $savedRows2104[$club2108] }
                        })
                    }
                    if ($combine2912) { $savedRows2104['Total']=$savedProjection.Clone() }
                }
                if ($liveStats -and $number) { $stintStats[$replayTeam]=$liveStats }
                $stats = $stintStats[$replayTeam]
                if ($combine2912) {
                    $clubs2912=($stintStats.Keys | Sort-Object) -join ' + '
                    $stats=Merge-Replay2912 $stintStats.Values $script:mode
                    $stintStats['Total']=$stats
                    $boardClub2912='Total'
                    $projectionTip="Combined saved stats ($clubs2912), using $replayTeam team progress once. "+$projectionTip
                }
                if ($script:mode -eq 'batting') {
                    $fields = 'BA OBP SLG OPS HR RBI R H AB 2B 3B BB SO SB CS'.Split()
                } else {
                    $fields = 'IP ER W L SV ERA BB SO Against WHIP H9 HR9 BB9 SO9'.Split()
                }
                if ($stats.G -eq 0) {
                    $replayTitle.Text = "$year Replay · No games played yet."
                } else {
                    $replayTitle.Text = if ($headerClub) { "$year Replay · $($teamNames["$year|$headerClub"])" } else { "$year Replay" }
                    if ($replayMode) {
                        $base125=$replayTitle.Text
                        $replayTitle.Text += if ($heldStats -and $number) { ' · Last verified APC row' } elseif ($liveStats -and $number) { ' · Live APC card' } else { " · Saved season file · $script:readStatus" }
                        $script:caption125=@{Base=$base125;Label=$replayTitle.Text;Status=$status123;Record=$number;Row=$replayTables[$script:mode].RowLabels[0]}
                    }
                }
                $t = $replayTables[$script:mode]
                $actualStats=@{}
                $sameStint=@($cardRows | Where-Object { $_[0] -eq $year -and $_[2] -eq $boardClub2912 })
                if ($sameStint.Count -eq 1) {
                    $headers=$historicalColumns[$script:mode]
                    for ($j=0;$j -lt $headers.Count;$j++) { $actualStats[$headers[$j]]=$sameStint[0][$j] }
                }
                $actualStats.Against=$actualStats.BAA
                $ctx2106=$script:war2102
                if ($ctx2106 -and $scheduleKnown -and $teamGames -gt 0 -and $savedProjection.G -le $teamGames -and
                    $sameStint.Count -eq 1 -and ($seasonTeams.Count -eq 1 -or $combine2912) -and !$nameCollision -and !$initialFallback) {
                    try {
                        $pace122=@{Played=$teamGames;Length=$seasonGames;Known=$scheduleKnown;Year=$year;Actual=$actualStats.bWAR;Rows=$cardRows;Headers=$headers}
                        $model2106=Request-CardModel $folder $stamp2104
                        $vals2106=Get-Values2104 $script:mode $ctx2106.Stats $ctx2106.Parts $ctx2106.Records $model2106
                        $ctx2106.Snapshot2106=$stamp2104
                        $ctx2106.Pace2106=Get-Pace2106 $vals2106.bWAR $teamGames $seasonGames $scheduleKnown $year $actualStats.bWAR $cardRows $headers
                    } catch { Write-Verbose "WAR pace unavailable: $_" }
                }
                if ($savedProjection.G -gt 0 -and $sameStint.Count -eq 1 -and ($seasonTeams.Count -eq 1 -or $boardClub2912 -eq 'Total')) {
                    $script:targets292=@{Name=$player;Year=$year;Mode=$script:mode;Pitch=($script:mode -eq 'pitching')
                        Saved=$savedProjection.Clone();Actual=$actualStats.Clone();Columns=$headers;Rows=$cardRows;Retro=$null}
                    if ($link254) { $script:targets292.Retro=$link254[1] }
                }
                if ($script:targets292 -and $projectionRecord) {
                    $script:trend293=$script:targets292.Clone()
                    $source293=if ($combine2912) { ($nums | Sort-Object) -join ',' } else { [string]$projectionRecord }
                    $key293="$folder|$year|$id|$boardClub2912|$source293|$script:mode"
                    try {
                        $script:trend293.Points=Save-Point293 $script:trend293 $key293 (Join-Path $env:LOCALAPPDATA 'APC Career Card\Trends')
                    } catch { $script:trend293.SaveError=$true }
                }
                if ($script:progress290 -and $sameStint.Count -eq 1) {
                    $script:progress290.Season=$actualStats.Clone()
                }
                $t.RowLabels[1].Text=if (!$teamGames) { 'Projected' } elseif ($scheduleKnown) { "Projected $seasonGames" } else { "Est. $seasonGames" }
                $t.RowLabels[3].Text="Actual $year"
                $unit='AB'; $work=$stats.AB; $original=$actualStats.AB
                if ($script:mode -eq 'pitching') {
                    $unit='inning'; $work=Get-ComparisonOuts $stats.IP; $original=Get-ComparisonOuts $actualStats.IP
                }
                $storyStage=0
                $sourceCaption=$replayTitle.Text
                if ($combine2912) {
                    $sourceCaption+=" - Season total ($clubs2912)"
                    $t.RowLabels[3].Text='Actual Total'
                } elseif ($seasonTeams.Count -gt 1 -and $replayTeam -ne 'Total') {
                    $sourceCaption+=" - $replayTeam only. Other verified replay stints appear in the table."
                    $t.RowLabels[3].Text="Actual $replayTeam"
                }
                $stage=0
                if ($teamGames -and $savedProjection.G -gt 0 -and $savedProjection.G -le $teamGames) {
                    $volume=$savedProjection.AB
                    $measure='AB'
                    if ($unit -eq 'inning') { $volume=Get-ComparisonOuts $savedProjection.IP; $measure='IP' }
                    $stage=0
                    # Scale game thresholds only. Preserve minimum AB and pitching outs.
                    $progress162=162.0*$teamGames/$seasonGames
                    if ($progress162 -ge 10 -and $volume -ge 30) { $stage=1 }
                    if ($progress162 -ge 30 -and $volume -ge 90) { $stage=2 }
                    if ($progress162 -ge 120 -and $volume -ge 180) { $stage=3 }
                    $sampleName=@('Small sample','Developing','Established','Late season')[$stage]
                    $sampleParts[0].BackColor=(Get-ReplayColor19 (@('#EFF1F4','#FFF0CC','#DDECFB','#DAF1E5')[$stage]))
                    $sampleDetail="$sourceCaption · Saved $($savedProjection[$measure]) $measure. Sample reflects season progress and individual workload. $projectionTip"
                    $gameLabel=if ($scheduleKnown) { "$teamGames/$seasonGames" } else { "$teamGames G · Est." }
                    $progressLabel15=if ($scheduleKnown) { '  ·  '+(100.0*$teamGames/$seasonGames).ToString('0.0',[cultureinfo]::InvariantCulture)+'%' } else { '' }
                    Set-SampleText $sampleParts[0] "$year REPLAY  ·  $gameLabel$progressLabel15  ·  $sampleName" "$gameLabel · $sampleName" $sampleDetail
                    $loadGap='—'
                    $loadTarget=Get-ProjectedCount $measure $savedProjection $teamGames $seasonGames
                    if ($original -gt 0 -and $null -ne $volume) {
                        $loadGap=(100.0*$seasonGames*$volume/$teamGames/$original-100.0).ToString('+0.#;-0.#;0',[cultureinfo]::InvariantCulture)+'%'
                    }
                    Set-SampleText $sampleParts[1] "Projected workload · $loadTarget $measure ($loadGap)" "$loadTarget $measure ($loadGap)" "Projected vs actual $($actualStats[$measure]) $measure. $projectionTip"
                    $eventKey='HR'; $rateScale=600; $rateName='HR per 600 AB'
                    if ($measure -eq 'IP') { $eventKey='SO'; $rateScale=27; $rateName='K per 9 IP' }
                    $currentRate=Get-EqualWorkRate $stats $eventKey $work $rateScale
                    $historicRate=Get-EqualWorkRate $actualStats $eventKey $original $rateScale
                    $detailLines=@("Replay vs actual at equal playing time · $sourceCaption")
                    $eventList=if ($measure -eq 'IP') { 'SO','BB','ER','H','HR' } else { 'HR','H','RBI','R','BB','SO','SB' }
                    foreach ($eventKey in $eventList) {
                        $v1=Get-EqualWorkRate $stats $eventKey $work $rateScale
                        $v2=Get-EqualWorkRate $actualStats $eventKey $original $rateScale
                        $detailLines+="$eventKey   $v1 vs $v2"
                    }
                    Set-SampleText $sampleParts[2] "$rateName · $currentRate vs $historicRate actual" "$rateName · $currentRate vs $historicRate" ($detailLines -join [Environment]::NewLine)
                    $replayTitle.Visible=$false
                    $sampleStrip.Visible=$true
                    $live.Height=$sampleStrip.Height+$live.Padding.Vertical
                    Update-ReplayStripBounds $sampleStrip
                    if ($scheduleKnown -and $seasonGames -gt 0 -and $teamGames -gt 0) {
                        $seasonTrack12.Tag=[Math]::Min(1.0,([double]$teamGames/$seasonGames))
                        $seasonTrack12.BackColor=[Drawing.Color]::FromArgb(145,164,182)
                        $seasonFill12.BackColor=$sampleParts[0].ForeColor
                        $seasonFill12.Width=[int]($seasonTrack12.ClientSize.Width*[double]$seasonTrack12.Tag)
                        $seasonTrack12.Visible=$true
                        $progressTip12="Team games played · $teamGames of $seasonGames"
                        $seasonTips.SetToolTip($seasonTrack12,$progressTip12)
                        $seasonTips.SetToolTip($seasonFill12,$progressTip12)
                    }
                    $storyStage=$stage
                    if ($stage -gt 2) { $stage=2 }
                } elseif ($stats.G) { $replayTitle.Text="$year Replay · Team projection unavailable" }
                $seasonTips.SetToolTip($replayTitle,($sourceCaption+[Environment]::NewLine+$projectionTip))
                $seasonTips.SetToolTip($t.RowLabels[0],$sourceCaption)
                $seasonTips.SetToolTip($t.RowLabels[1],$projectionTip)
                $seasonTips.SetToolTip($t.RowLabels[2],'Projected vs actual totals · Replay minus actual rates. Green favors the player. Red favors the historical line.')
                $t.Panel.SuspendLayout()
                try {
                    for ($col=0; $col -lt $fields.Count; $col++) {
                        $field=$fields[$col]
                        if ($field -in 'BA','OBP','SLG','OPS','ERA','Against','WHIP','H9','HR9','BB9','SO9') {
                            $rate=[string]$stats[$field]
                            $t.Projected[$col].Text=if ($rate.Length) { $rate } else { '—' }
                            $seasonTips.SetToolTip($t.Projected[$col],'Current replay rate carried forward unchanged.')
                        } else {
                            $t.Projected[$col].Text=Get-ProjectedCount $field $savedProjection $teamGames $seasonGames
                            $seasonTips.SetToolTip($t.Projected[$col],$projectionTip)
                        }
                        $actual=$actualStats[$field]
                        $t.Actual[$col].Text=if ([string]$actual -ne '') { [string]$actual } else { '—' }
                        Set-ReplayVariance $t.Pace[$col] $field $t.Projected[$col].Text $stats[$field] $actual $work $original $unit $stage
                        $value = [string]$stats[$field]
                        $t.Values[$col].Text = if ($value.Length) { $value } else { '—' }
                    }
                    $t.Panel.Visible = $true
                    $replayMinWidth = $t.Panel.MinimumSize.Width + $live.Padding.Horizontal
                    $live.Height += $t.Panel.Height + 2
                    if ($showStory.Checked) {
                        try {
                            $extra242=@{}
                            $insightText=Get-ReplayNarrative $script:mode $stats $savedProjection $actualStats $teamGames $seasonGames $scheduleKnown $storyStage $work $original $year $extra242
                            $items242=@()
                            try {
                                $items242=@(Get-ReplayMark241 $script:mode $cardRows $historicalColumns[$script:mode] $year $boardClub2912 $stats $savedProjection $teamGames $seasonGames $scheduleKnown $storyStage -All242)
                            } catch { Write-Warning ("Replay milestone unavailable - "+$_.Exception.Message) }
                            if ($script:targets292) {
                                try {
                                    # Live card refreshes do not change the saved endpoints.
                                    $storyKey295="$identity|$script:mode|$boardClub2912|$projectionRecord|$script:recordStamp|$projectionStamp|$($script:targets292.Retro)"
                                    $storyKey295+="|$($script:trend293.Points.Count)|$($script:targets292.Saved.G)"
                                    if ($script:stories295.Key -ne $storyKey295) {
                                        $stories294=@(Read-Stories294 $script:targets292 $script:trend293.Points)
                                        $script:stories295=@{Key=$storyKey295;Items=$stories294}
                                    } else { $stories294=$script:stories295.Items }
                                    $items242=$stories294+$items242
                                } catch { Write-Warning ("Replay story unavailable - "+$_.Exception.Message) }
                            }
                            if ($insightText) { $items242+=@{Topic='comparison';Text=$insightText} }
                            if ($extra242.Rate) { $items242+=@{Topic='rate';Text=$extra242.Rate} }
                            if ($ctx2106.Pace2106) { $items242+=@{Topic='warPace';Text=$ctx2106.Pace2106.Text} }
                            $selection242="$identity|$script:mode|$replayTeam|$projectionRecord"
                            $source122=($sourceCaption+[Environment]::NewLine+$projectionTip)
                            $insightLine.Tag=New-InsightState242 $selection242 $items242 $insightLine.Tag $source122
                            Show-Insight242
                        } catch { Write-Warning ("Replay insight unavailable - "+$_.Exception.Message) }
                    }
                } finally { $t.Panel.ResumeLayout() }
                Resize-ReplayBoard12
        }
    }
    if ($stage122) { Write-LoadTime "$stage122 replay board ready" }
    $fieldIds2103=@{}
    $fieldRows = @{}
    if ($script:mode -in 'fielding','batting','pitching') {
        $cardRows=@(Get-DisplayRows $cardRows ($script:mode -eq 'fielding'))
    }
    $lastField = @{}
    if ($script:mode -eq 'fielding' -and $replay.Checked) {
        $numbers = @($seasonRecordMap.Keys)
        $fieldIds2103=@{}
        $ambiguous2103=$false
        foreach ($club in $displayTeams) {
            $clubName = $teamNames["$year|$club"]
            if (!$clubName) { continue }
            $number = Get-ReplayRecord $folder $numbers $clubName
            if (!$number -or ($numbers.Count -eq 1 -and $seasonTeams.Count -gt 1 -and $displayTeams.Count -gt 1)) { continue }
            if ($fieldIds2103.ContainsKey([int]$number)) { $ambiguous2103=$true }
            $fieldIds2103[[int]$number]=$club
            $fieldRows[$club] = @{}
            foreach ($r in (Get-FieldingRows $club $number $outsFile)) {
                $fieldRows[$club][$r.Pos] = $r
            }
        }
        if ($fieldIds2103.Count -and !$ambiguous2103 -and !($fieldIds2103.Count -gt 1 -and ($nameCollision -or $initialFallback))) {
            $script:war2102=@{Defense=$true;Name=$player;Year=$year;Club=(($fieldIds2103.Values | Sort-Object) -join ' + ');Records=@($fieldIds2103.Keys);Stamp=$script:recordStamp}
        }
        foreach ($line in $cardRows) { if ($line[0] -eq $year) { $lastField[$line[2]] = $line } }
    }
    $age = $null
    foreach ($seasonRow in $cardRows) {
        if ($seasonRow[0] -eq $year -and $null -ne $seasonRow[1]) { $age = $seasonRow[1]; break }
    }
    if ($null -eq $age) {
        foreach ($alternate in @($id,"pitch/$id","field/$id")) {
            if (!$history.GetEntry($alternate) -or $alternate -eq $entry) { continue }
            foreach ($seasonRow in $json.DeserializeObject((Read-Entry $alternate))) {
                if ($seasonRow[0] -eq $year -and $null -ne $seasonRow[1]) { $age = $seasonRow[1]; break }
            }
            if ($null -ne $age) { break }
        }
    }
    $ageLabel = if ($null -ne $age) { "Age $age" } else { "Age unknown" }
    $status.AutoEllipsis = $true
    $nickChip.Visible=$false
    $script:nickPlayerId=$id
    $script:gameContext280=@{Name=$player;Year=$year;Retro=$null}
    if (!$script:trend293 -and $script:mode -in 'batting','pitching') {
        $script:trend293=@{Name=$player;Year=$year;Pitch=($script:mode -eq 'pitching');Mode=$script:mode;Retro=$null}
        if ($link254) { $script:trend293.Retro=$link254[1] }

    }
    if ($link254) { $script:gameContext280.Retro=$link254[1] }
    $nickChip.Text=''
    $status.Text = $player
    $nickTip=''
    if ($showNick.Checked) {
        $nl14=[Environment]::NewLine
        $nickList=$script:nickDb[$id]
        if ($script:nickOverrides.ContainsKey($id)) { $nickList=$script:nickOverrides[$id] }
        $seen14=@(Convert-NameKey $player)
        foreach ($part14 in ($player -split '\s+')) { $seen14+=(Convert-NameKey $part14) }
        $activeNames=@(foreach ($nick14 in $nickList) {
            if (!$nick14) { continue }
            $nk14=Convert-NameKey $nick14
            if ($nk14 -and $seen14 -notcontains $nk14) { $seen14+=$nk14; $nick14 }
        })
        $script:profileText+=$nl14+$nl14+"Player ID: $id"
        if ($activeNames.Count) {
            $nickChip.BackColor=$status.BackColor
            $nickChip.ForeColor=$status.ForeColor
            $nickChip.Text=('{0}{1}{2}' -f [char]0x201C,$activeNames[0],[char]0x201D)
            $nickTip='Career nicknames'+$nl14+($activeNames -join $nl14)
            $script:profileText+=$nl14+$nickTip
        }
    }
    $seasonTips.SetToolTip($nickChip,$nickTip)
    $seasonTips.SetToolTip($status,$nickTip)
    $seasonAwards.BackColor=$status.BackColor
    $script:seasonIconCount=0
    $champTeams=if ($replayTeam -and $replayTeam -ne 'Total') { $replayTeam } else { $displayTeams }
    $champTitles=@(foreach ($club in $champTeams) {
        $clubKey="$year|$club"
        if ($playerWinningClubs -contains $clubKey) { $seriesWinners[$clubKey] }
    })
    foreach ($awardName in $seasonIcons.Keys) {
        $imageBox=$seasonIcons[$awardName]
        $earned=if ($awardName -eq 'Hall of Fame (Player)') { [bool]$hallYear } elseif ($awardName -eq 'World Series champion') { $champTitles.Count -gt 0 } else { $seasonNames -contains $awardName }
        $imageBox.Visible=$earned
        if ($earned) {
            $script:seasonIconCount++
            $imageBox.AccessibleName=if ($awardName -eq 'Hall of Fame (Player)') { "Baseball Hall of Fame · Class of $hallYear" } elseif ($awardName -eq 'World Series champion') { "$year $($champTitles -join ' / ')" } else { "$year $awardName" }
            $awardTip=if ($awardName -eq 'Hall of Fame (Player)') { "Baseball Hall of Fame`nClass of $hallYear" }
                elseif ($awardName -eq 'World Series champion') { "World Series Champion`n$year · $($champTeams -join ' / ')" }
                elseif ($awardName -in 'World Series MVP','Babe Ruth Award','All-Star Game MVP','Roberto Clemente Award') { "$awardName`n$year" }
                else { "$awardName`n$tipSeason" }
            if ($titleTips213.ContainsKey($awardName)) { $awardTip=$awardName+[Environment]::NewLine+$titleTips213[$awardName] }
            $seasonTips.SetToolTip($imageBox,$awardTip)
        }
    }
    Place-SeasonAwards
    $numberLabel.Tag = $null
    $labels = @(foreach ($code in $displayTeams) {
        $teamKey = "$year|$code"
        $teamLabel = if ($teamNames.ContainsKey($teamKey)) { $teamNames[$teamKey] } else { $code }
        if ($historical -and $historical.ContainsKey($code)) {
            $numbers = '#' + ($historical[$code] -join ' / #')
            if ($displayTeams.Count -eq 1 -and $historical[$code].Count -eq 1) { $numberLabel.Tag = [string]$historical[$code][0] }
            else { $teamLabel += " $numbers" }
        }
        $teamLabel
    })
    if (!$numberLabel.Tag -and $script:cardJersey) { $numberLabel.Tag = [string]$script:cardJersey }
    $ageChip.Text=$ageLabel
    $bio.Text = "$year   $($labels -join ' / ')"
    $seasonTips.SetToolTip($bio,$bio.Text)
    Set-Identity199
    $numberLabel.Visible = [bool]$numberLabel.Tag
    $script:jerseyFill = [Drawing.Color]$live.Tag
    $gap = [Math]::Abs($script:jerseyFill.GetBrightness() - $status.BackColor.GetBrightness())
    if ($year -eq 1986 -and $displayTeams -contains 'HOU') {
        $script:jerseyFill = [Drawing.Color]::FromArgb(12,35,64)
    } elseif ($gap -lt 0.22) {
        $script:jerseyFill = if ($status.BackColor.GetBrightness() -gt 0.5) { [Drawing.Color]::FromArgb(21,35,50) } else { [Drawing.Color]::WhiteSmoke }
    }
    $channels = @(foreach ($v in @($script:jerseyFill.R,$script:jerseyFill.G,$script:jerseyFill.B)) {
        $c = $v / 255.0
        if ($c -le 0.04045) { $c / 12.92 } else { [Math]::Pow(($c + 0.055) / 1.055, 2.4) }
    })
    $lum = 0.2126*$channels[0] + 0.7152*$channels[1] + 0.0722*$channels[2]
    $numberLabel.ForeColor = if ($lum -gt 0.179) { [Drawing.Color]::Black } else { [Drawing.Color]::White }
    $numberLabel.BackColor = [Drawing.Color]::Transparent
    $numberLabel.Invalidate()
    $identityBar.Visible = $true

    $activeRow = -1
    $byTeam.Visible=$script:mode -in 'batting','pitching','fielding'
    if ($byTeam.Visible -and $byTeam.Checked) {
        $replayOnly.Visible=$false
        $grid.Columns.Clear()
        $reader=[IO.StreamReader]::new($teamCareerArchive.GetEntry("$($script:mode)-cols").Open())
        try { $teamColumns=$reader.ReadToEnd().Split('|') } finally { $reader.Dispose() }
        foreach ($col in $teamColumns) {
            [void]$grid.Columns.Add($col,$col)
            $grid.Columns[$col].SortMode='NotSortable'
        }
        $grid.Columns['Team'].DefaultCellStyle.Alignment='MiddleLeft'
        if ($script:mode -eq 'pitching') { $grid.Columns['FIP'].DisplayIndex=$grid.Columns['ERA'].DisplayIndex+1
        $grid.Columns['FIP'].ToolTipText='Fielding Independent Pitching. Lower is better. Career FIP weights seasons by innings pitched.' }
        $warDisplay=3
        foreach ($metric in 'bWAR','dWAR') {
            if ($grid.Columns.Contains($metric)) {
                $grid.Columns[$metric].DisplayIndex=$warDisplay
                $grid.Columns[$metric].ToolTipText='Historical WAR with this team through the selected cutoff. * indicates partial coverage.'
                $warDisplay++
            }
        }
        $teamEntry=$teamCareerArchive.GetEntry($entry)
        if ($teamEntry) {
            $reader=[IO.StreamReader]::new($teamEntry.Open())
            try { $groups=$json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
            foreach ($teamGroup in $groups) {
                $lastYear=$teamGroup.Keys | Where-Object { [int]$_ -le $limit } | Sort-Object -Descending | Select-Object -First 1
                if ($lastYear) { [void]$grid.Rows.Add([object[]]$teamGroup[$lastYear]) }
            }
            if ($warInfo) { Set-ClubWar $grid $script:mode $warInfo[1] $limit }
        }
    } elseif ($script:mode -eq 'postseason') {
        $grid.Columns.Clear()
        $summary.Visible=$true
        $summary.Text="Historical postseason $($script:discipline.ToLower()) by series"
        $reader=[IO.StreamReader]::new($post.GetEntry("$script:discipline-cols").Open())
        try { $cols=$reader.ReadToEnd().Split('|') } finally { $reader.Dispose() }
        foreach ($col in $cols) {
            [void]$grid.Columns.Add($col,$col)
            $grid.Columns[$col].SortMode='NotSortable'
        }
        foreach ($col in 'Season','Team','Round') { $grid.Columns[$col].DefaultCellStyle.Alignment='MiddleLeft' }
        [void]$grid.Columns.Add('Awards','Awards')
        # Append to preserve all existing positional row and subtotal fields.
        [void]$grid.Columns.Add('Opp','Opp')
        $oppCol212=$grid.Columns['Opp']
        $oppCol212.SortMode='NotSortable'
        $oppCol212.DefaultCellStyle.Alignment='MiddleLeft'
        $oppCol212.ToolTipText='Series opponent. Hover over a team code for the historical team name.'
        $oppCol212.DisplayIndex=$grid.Columns['Team'].DisplayIndex+1
        $awardCol=$grid.Columns['Awards']
        $awardCol.DefaultCellStyle.Alignment='MiddleLeft'
        $awardCol.ToolTipText='Series MVPs appear on their round. Other postseason honors appear once on the last listed series for that year. Hover for details.'
        if ($grid.Columns.Contains('FIP')) {
            $grid.Columns['FIP'].ToolTipText='Fielding Independent Pitching. Totals include events from appearances with no outs. A rate requires at least one out.'
        }
        $entryPost=$post.GetEntry("$script:discipline/$id")
        if ($entryPost) {
            $reader=[IO.StreamReader]::new($entryPost.Open())
            try { $series=$json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
            $lastSeason=$null
            $postLabels=@{
                'World Series MVP'='WS MVP'
                'ALCS MVP'='ALCS MVP'
                'NLCS MVP'='NLCS MVP'
                'Babe Ruth Award'='Babe Ruth Award'
                'This Year in Baseball Postseason Moment of the Year'='TYIB Moment'
                'This Year in Baseball Postseason MVP'='TYIB PS MVP'
                'This Year in Baseball Best Major Leaguer - Postseason'='TYIB PS Player'
            }
            $mvpRounds=@{'World Series MVP'='WS'; 'ALCS MVP'='ALCS'; 'NLCS MVP'='NLCS'}
            $postHonors=@{}
            foreach ($ev in $events) {
                $titlePS=[string]$ev[2]
                if (!$postLabels.ContainsKey($titlePS) -or [int]$ev[0] -gt $limit) { continue }
                $clubsPS=([string]$ev[1]) -split '\s*,\s*'
                $targetPS=$null
                foreach ($psLine in $series[0]) {
                    if ($psLine[0] -ne $ev[0] -or $psLine[2] -notin $clubsPS) { continue }
                    if ($mvpRounds.ContainsKey($titlePS) -and $psLine[1] -ne $mvpRounds[$titlePS]) { continue }
                    $targetPS="$($psLine[0])|$($psLine[1])|$($psLine[2])"
                }
                if ($targetPS -and $titlePS -notin $postHonors[$targetPS]) {
                    $postHonors[$targetPS]=@($postHonors[$targetPS] | Where-Object { $_ })+@($titlePS)
                }
            }
            if ($postHonors.Count) { $awardCol.DisplayIndex=5 }
            foreach ($line in $series[0]) {
                if ([int]$line[0] -gt $limit) { continue }
                $lastSeason=[string]$line[0]
                $index=$grid.Rows.Add([object[]]$line)
                $keyPS="$($line[0])|$($line[1])|$($line[2])"
                if ($opponents212.ContainsKey($keyPS)) {
                    $rival212=$opponents212[$keyPS]
                    $opponentCell212=$grid.Rows[$index].Cells['Opp']
                    $opponentCell212.Value=$rival212
                    $opponentCell212.ToolTipText=$teamNames["$($line[0])|$rival212"]
                }
                if ($postHonors.ContainsKey($keyPS)) {
                    $awardCell=$grid.Rows[$index].Cells['Awards']
                    $awardCell.Value=(@(foreach ($labelPS in $postHonors[$keyPS]) { $postLabels[$labelPS] }) -join ', ')
                    $awardCell.ToolTipText=(@(foreach ($labelPS in $postHonors[$keyPS]) {
                        if ($mvpRounds.ContainsKey($labelPS)) { "$($line[0]) $labelPS" }
                        else { "$($line[0]) postseason - $labelPS" }
                    }) -join [Environment]::NewLine)
                    $awardCell.Style.Font=$script:statBoldFont
                }
                $clubSeason="$($line[0])|$($line[2])"
                if ($line[1] -in 'WS','NWS' -and $playerWinningClubs -contains $clubSeason) {
                    $roundCell=$grid.Rows[$index].Cells['Round']
                    $roundCell.Tag='WorldSeriesChampion'
                    $roundCell.Style.Padding=[Windows.Forms.Padding]::new(4,4,($script:statBodyFont.Height+4),4)
                    $roundCell.ToolTipText="$($line[0]) $($seriesWinners[$clubSeason])"
                }
                if ([int]$line[0] -eq $year) { $grid.Rows[$index].DefaultCellStyle.BackColor=$script:theme19.Current }
            }
            if ($lastSeason) {
                foreach ($subtotal in $series[2][$lastSeason]) {
                    $index=$grid.Rows.Add([object[]]$subtotal)
                    $grid.Rows[$index].DefaultCellStyle.BackColor=$script:theme19.Subtotal
                }
                $index=$grid.Rows.Add([object[]]($series[1][$lastSeason]))
                $grid.Rows[$index].DefaultCellStyle.Font=$script:statBoldFont
                $grid.Rows[$index].DefaultCellStyle.BackColor=$script:theme19.Career
                if ($grid.Columns.Contains('FIP')) {
                    foreach ($pr196 in $grid.Rows) {
                        if ($pr196.Cells['Season'].Value -eq 'Career') {
                            $pr196.Cells['FIP'].ToolTipText='Includes home runs, walks, hit batters and strikeouts even when no outs were recorded. Uses season-specific constants.'
                        } elseif ([string]$pr196.Cells['IP'].Value -eq '0.0') {
                            $pr196.Cells['FIP'].ToolTipText='No outs recorded. FIP is undefined here. Events still count toward round and career FIP.'
                        }
                    }
                }
            }
        }
        if (!$grid.Rows.Count) { $summary.Text="No recorded postseason $($script:discipline.ToLower()) in the selected years." }
    } elseif ($script:mode -eq 'award voting') {
        $summary.Visible=$true
        $grid.Columns.Clear()
        foreach ($col in 'Season','League','Award','Finish','Points','Max points','First-place votes','Point share') {
            [void]$grid.Columns.Add($col,$col)
            $grid.Columns[$col].SortMode='NotSortable'
        }
        $grid.Columns['Award'].DefaultCellStyle.Alignment='MiddleLeft'
        Set-DetailColumn230 'Award'
        $grid.Columns['First-place votes'].HeaderText='1st votes'
        $grid.Columns['First-place votes'].ToolTipText='First-place votes'
        $grid.Columns['Max points'].HeaderText='Max'
        $grid.Columns['Max points'].ToolTipText='Maximum possible points'
        $podium230=0
        $voteEntry=$voteArchive.GetEntry($id)
        if ($voteEntry) {
            $reader=[IO.StreamReader]::new($voteEntry.Open())
            try { $ballotRows=$json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
            foreach ($ballotRow in $ballotRows) {
                if ([int]$ballotRow[0] -gt $limit) { continue }
                $rowIndex=$grid.Rows.Add([object[]]$ballotRow)
                if (Test-Podium230 $ballotRow[3]) {
                    $podium230++
                    $finish230=$grid.Rows[$rowIndex].Cells['Finish']
                    $finish230.Style.Font=$script:statBoldFont
                    $finish230.Style.ForeColor=$script:theme19.BlueInk
                    $grid.Rows[$rowIndex].Cells['Award'].Style.Font=$script:statBoldFont
                }
                if ([int]$ballotRow[0] -eq $year) {
                    $grid.Rows[$rowIndex].DefaultCellStyle.BackColor=$script:theme19.Current
                }
            }
        }
        if (!$grid.Rows.Count) { $summary.Text='No recorded award votes for this player in the selected years.' }
        else { $summary.Text="Top-three finishes: $podium230    ·    Point share = points earned ÷ maximum possible points" }
    } elseif ($script:mode -eq 'honors') {
        $summary.Visible = $true
        $range = if ($scope.Checked) { "Through $year" } else { 'Full career' }
        $summary.Text = $range
        $grid.Columns.Clear()
        foreach ($col in 'Season','Season team(s)','Honor','Result') {
            [void]$grid.Columns.Add($col,$col)
            $grid.Columns[$col].SortMode = 'NotSortable'
            $grid.Columns[$col].DefaultCellStyle.Alignment = 'MiddleLeft'
        }
        foreach ($ev in $events) {
            if ($ev[0] -gt $limit) { continue }
            $i = $grid.Rows.Add([object[]]@($ev[0],$ev[1],$ev[2],$ev[3]))
            if ($ev[0] -eq $year) { $grid.Rows[$i].DefaultCellStyle.BackColor = $script:theme19.Current }
        }
        foreach ($wonYear in $wonYears) { [void]$grid.Rows.Add([object[]]@([int]$wonYear,'','World Series Winner','')) }
        if ($grid.Rows.Count -gt 1) {
            $grid.Sort($grid.Columns['Season'],[ComponentModel.ListSortDirection]::Descending)
        }
        Set-DetailColumn230 'Honor'
        $seasons230=@{}
        foreach ($honor230 in $grid.Rows) {
            $season230=[int]$honor230.Cells[0].Value
            if (!$seasons230.ContainsKey($season230)) {
                $seasons230[$season230]=$true
                $honor230.Cells[0].Style.Font=$script:statBoldFont
                if ($honor230.Index -gt 0) { $grid.Rows[($honor230.Index-1)].DividerHeight=2 }
            }
            $honor230.Cells[2].Style.Font=$script:statBoldFont
            if ($season230 -eq $year) { $honor230.DefaultCellStyle.BackColor=$script:theme19.Current }
        }
        if (!$grid.Rows.Count) { [void]$grid.Rows.Add([object[]]@('','','No recorded honors in this range','')) }
        else { $summary.Text="$range    ·    Honors: $($grid.Rows.Count)    ·    Seasons with honors: $($seasons230.Count)" }
    } elseif ($script:mode -eq 'transactions') {
        $summary.Visible = $true
        $summary.Text = 'Historical MLB transactions  ·  Retrosheet archive, 1873–Feb 2022'
        $grid.Columns.Clear()
        foreach ($col in 'Date','Transaction','From','To','Details') {
            [void]$grid.Columns.Add($col,$col)
            $grid.Columns[$col].SortMode = 'NotSortable'
            $grid.Columns[$col].DefaultCellStyle.Alignment = 'MiddleLeft'
        }
        $grid.Columns['Details'].DefaultCellStyle.WrapMode = 'True'
        $grid.Columns['Details'].HeaderText = 'Details / other players in deal'
        $tx = $txArchive.GetEntry($id)
        $script:moves210=[Collections.ArrayList]::new()
        $script:cut210=$limit
        $script:year210=$year
        if ($tx) {
            $reader = [IO.StreamReader]::new($tx.Open())
            try { $moves = $json.DeserializeObject($reader.ReadToEnd()) } finally { $reader.Dispose() }
            foreach ($move in $moves) {
                if ($move[0] -gt $limit) { continue }
                [void]$script:moves210.Add($move)
                $notes = @(if ($move[5]) { $move[5] })
                if ($move.Length -gt 6) {
                    foreach ($peer in $move[6]) {
                        if ($peer[0] -le $limit) {
                            $notes += $peer[1]
                        } elseif ('Additional trade details pending' -notin $notes) {
                            $notes += 'Additional trade details pending'
                        }
                    }
                }
                $i = $grid.Rows.Add([object[]]@($move[1],$move[2],$move[3],$move[4],($notes -join [Environment]::NewLine)))
                if ($move[0] -eq $year) { $grid.Rows[$i].DefaultCellStyle.BackColor = $script:theme19.Current }
            }
        }
        if (!$grid.Rows.Count) { [void]$grid.Rows.Add([object[]]@('','No archived moves in this range','','','')) }
    } elseif ($script:mode -eq 'game logs') {
        $activeRow=0
        Show-Batting282 $year $link254
    } elseif ($script:mode -eq 'milestones') {
        $summary.Text = "Milestones · Regular season · Lahman and Retrosheet (see Retrosheet-credit.txt)"
        $summary.Visible = $true
        Show-Milestones $id $limit $year
        Set-DetailColumn230 'Game detail'
        $near230=0
        $reached230=0
        foreach ($mark230 in $grid.Rows) {
            if (!$mark230.Cells[0].Value) { continue }
            $mark230.Cells[2].Style.Font=$script:statBoldFont
            if ($mark230.Cells[0].Value -eq 'Approaching') {
                $near230++
                $mark230.Cells[4].Style.Font=$script:statBoldFont
                $mark230.Cells[4].Style.BackColor=$script:theme19.Current
                $mark230.Cells[4].Style.ForeColor=$script:theme19.BlueInk
            } else {
                if (!$reached230 -and $near230) { $grid.Rows[($mark230.Index-1)].DividerHeight=3 }
                $reached230++
            }
        }
        $summary.Text="Approaching: $near230    ·    Reached: $reached230    ·    Regular season    ·    Lahman and Retrosheet (see Retrosheet-credit.txt)" 
    } else {
        [void]$grid.Columns.Add('Awards','Awards')
        $grid.Columns['Awards'].SortMode = 'NotSortable'
        $grid.Columns['Team'].DefaultCellStyle.Alignment='MiddleLeft'
        $grid.Columns['Team'].HeaderCell.Style.Alignment='MiddleLeft'
        $grid.Columns['Awards'].DefaultCellStyle.Alignment = 'MiddleLeft'
        $records264=$null
        if ($script:mode -in 'batting','pitching') {
            $records264=Read-Static270 $id 'percentiles' $peerBook264 $entry $json
        }
        $sf272=if ($script:mode -eq 'batting') { Get-KnownSF272 $cardRows $limit }
        $rankGroups = @{}
        if ($script:mode -in 'batting','pitching') {
            foreach ($line in $cardRows) {
                if ($line[0] -eq 'Career' -or $line[2] -eq 'Total' -or !$line[3]) { continue }
                $groupKey = [string]$line[0] + '|' + $line[3]
                if (!$rankGroups.ContainsKey($groupKey)) { $rankGroups[$groupKey] = [Collections.ArrayList]::new() }
                [void]$rankGroups[$groupKey].Add($line)
            }
        }
        $marked = @{}
        $combined = @{}
        foreach ($line in $cardRows) { if ($line[2] -eq 'Total') { $combined[[string]$line[0]] = $true } }
        foreach ($row in $cardRows) {
            if ($scope.Checked -and ($row[0] -eq 'Career' -or [int]$row[0] -gt [int]$year)) { continue }
            $i = $grid.Rows.Add([object[]]$row)
            $season = [string]$row[0]
            if ($rankGroups.Count -and $season -ne 'Career') { Set-LeagueRanks $grid.Rows[$i] $row $rankGroups $script:mode }
            Set-Rates272 $grid.Rows[$i].Cells $row $script:mode $sf272
            if ($season -ne 'Career' -and $script:mode -in 'batting','pitching') {
                foreach ($metric196 in 'bWAR','dWAR') {
                    if (!$grid.Columns.Contains($metric196)) { continue }
                    $cell196=$grid.Rows[$i].Cells[$metric196]
                    if (![string]::IsNullOrWhiteSpace([string]$cell196.Value)) { continue }
                    $key196="$($script:mode.ToLowerInvariant())|$id|$season|$($row[2])|$metric196"
                    $hint196=$script:warHints196[$key196]
                    if ($hint196) { $cell196.ToolTipText=$hint196 }
                    else { $cell196.ToolTipText='No verified value for this historical row. A blank does not count as zero.' }
                }
            }
            if (!$marked.ContainsKey($season) -and (!$combined.ContainsKey($season) -or $row[2] -eq 'Total')) {
                $marked[$season] = $true
                $tags = @(foreach ($ev in $events) { if ([string]$ev[0] -eq $season -and $ev[4]) { $ev[4] } })
                $cell = $grid.Rows[$i].Cells['Awards']
                $cell.Value = $tags -join ', '
                $cell.ToolTipText = (@(foreach ($ev in $events) { if ([string]$ev[0] -eq $season) { $ev[2] } }) -join ', ')
            }
            if ($row[0] -eq $year) {
                $grid.Rows[$i].DefaultCellStyle.BackColor = $script:theme19.Current

                if ($fieldRows.ContainsKey($row[2])) {
                    $pending = $fieldRows[$row[2]]
                    if ($pending.ContainsKey($row[4])) {
                        Add-FieldingRow $pending[$row[4]]
                        $pending.Remove($row[4])
                    }
                    if ([object]::ReferenceEquals($row,$lastField[$row[2]])) {
                        foreach ($pos in ($pending.Keys | Sort-Object)) { Add-FieldingRow $pending[$pos] }
                    }
                }
                if ($stintStats.ContainsKey([string]$row[2])) {
                    $rowStats = $stintStats[$row[2]]
                    $idx = $grid.Rows.Add()
                    $rr = $grid.Rows[$idx]
                    $rr.Cells['Season'].Value = 'Replay'
                    $rr.Cells['Team'].Value = $row[2]
                    if ($script:mode -eq 'pitching') {
                        $rr.Cells['BAA'].Value=$rowStats.Against
                        if ($rowStats.BF -gt 0) {
                            foreach ($pair in @{'K%'='SO';'BB%'='BB'}.GetEnumerator()) {
                                if ($null -ne $rowStats[$pair.Value]) {
                                    $rr.Cells[$pair.Key].Value=('{0:F1}%' -f (100.0*$rowStats[$pair.Value]/$rowStats.BF))
                                }
                            }
                        }
                    }
                    foreach ($stat in $rowStats.Keys) {
                        if ($grid.Columns.Contains($stat)) { $rr.Cells[$stat].Value = $rowStats[$stat] }
                    }
                    if ($script:mode -eq 'batting' -and $null -ne $rowStats.PA) {
                        $rr.Cells['AB'].Tag=[int]$rowStats.PA
                    }
                    $rr.DefaultCellStyle.BackColor = $script:theme19.Replay
                }
                if ($replayOnly.Checked -and $replay.Checked) {
                    # Every replay row added after this season row belongs to its team stint.
                    for ($j=$i+1; $j -lt $grid.Rows.Count; $j++) {
                        $replayLine=$grid.Rows[$j]
                        foreach ($col in 'Season','Age','Team','Lg') {
                            $replayLine.Cells[$col].Value=$grid.Rows[$i].Cells[$col].Value
                        }
                    }
                    $grid.Rows.RemoveAt($i)
                }
                if ($activeRow -lt 0 -and $grid.Rows.Count -gt $i) { $activeRow=$i }
            }
            $clubSeason="$($row[0])|$($row[2])"
            $historicalRowVisible=!($row[0] -eq $year -and $replayOnly.Checked -and $replay.Checked)
            if ($historicalRowVisible -and $playerWinningClubs -contains $clubSeason) {
                $clubCell=$grid.Rows[$i].Cells['Team']
                $clubCell.Tag='WorldSeriesChampion'
                $clubCell.Style.Padding=[Windows.Forms.Padding]::new(4,4,($script:statBodyFont.Height+4),4)
                $clubCell.ToolTipText="$($row[0]) $($seriesWinners[$clubSeason])"
            }
            if ($historicalRowVisible -and $season -match '^\d{4}$' -and $row[2] -ne 'Total') {
                Add-League260 $grid.Rows[$i].Cells $row $script:mode $script:rates260
                if ($script:mode -in 'batting','pitching') {
                    $group264="$season|$($row[3])"
                    Add-Peer264 $grid.Rows[$i].Cells $records264 $peerLimits264[$script:mode] $group264 $script:mode
                }
                $team254=$script:teamContext254[$clubSeason]
                if ($team254 -and $script:mode -in 'batting','pitching') {
                    $group261="$season|$($row[3])"
                    if ($script:mode -eq 'batting' -and $team254['lgID'] -eq $row[3]) {
                        $league263=$script:weights263[$group261]
                        $stats263=Get-Weighted263 $row $league263 $team254['BPF']
                        if ($stats263) {
                            $avg263=([double]$league263['avg']).ToString('.000',[cultureinfo]::InvariantCulture)
                            $stats263.Note="$season $($row[3])  ·  League wOBA $avg263  ·  Helper estimates"
                            $grid.Rows[$i].Cells['Lg'].Tag=$stats263
                        }
                    }
                    $col261=if ($script:mode -eq 'batting') { 'OPS' } else { 'ERA' }
                    $tip261=Get-Park261 $row $script:mode $team254 $script:rates260[$group261] $grid.Rows[$i].Cells[$col261]
                    if ($tip261) {
                        Add-ContextTip254 $grid.Rows[$i].Cells[$col261] $tip261
                    }
                }
                if ($team254) { Add-ContextTip254 $grid.Rows[$i].Cells['Team'] (Get-TeamNote254 $team254) }
                if ($script:mode -eq 'pitching' -and $link254 -and $link254[5]) {
                    $against254=$link254[5][$clubSeason]
                    if ($against254) { Add-ContextTip254 $grid.Rows[$i].Cells['BF'] (Get-OpponentNote254 $against254) }
                }
            }
            if ($row[2] -eq 'Total' -and !($row[0] -eq $year -and $replayOnly.Checked -and $replay.Checked)) {
                $grid.Rows[$i].DefaultCellStyle.BackColor=if ($row[0] -eq $year) {
                    $script:theme19.SplitYear
                } else { $script:theme19.Split }
            }
        }
        if ($scope.Checked) {
            $cutoffs = Read-Static270 $id 'history' $history "cut/$entry" $json
            $latest = $cutoffs.Keys | Where-Object { [int]$_ -le [int]$year } | Sort-Object -Descending | Select-Object -First 1
            if ($latest) {
                foreach ($row in @(Get-DisplayRows $cutoffs[$latest] ($script:mode -eq 'fielding'))) {
                    $idx272=$grid.Rows.Add([object[]]$row)
                    Set-Rates272 $grid.Rows[$idx272].Cells $row $script:mode $sf272
                }
            } else { $status.Text += '    |    No records through this season' }
        }
        if ($script:mode -eq 'fielding') {
            $showCatcher=$false
            $stints194=@{}
            foreach ($fieldRow in $grid.Rows) {
                $sy=[string]$fieldRow.Cells['Season'].Value
                $club=[string]$fieldRow.Cells['Team'].Value
                $pos=[string]$fieldRow.Cells['Pos'].Value
                $lg=[string]$fieldRow.Cells['Lg'].Value
                $isReplay=$fieldRow.DefaultCellStyle.BackColor -eq $script:theme19.Replay
                if ($isReplay -and $sy -eq 'Replay') {
                    $sy=[string]$year
                    $leagueRow=@($cardRows | Where-Object { $_[0] -eq $year -and $_[2] -eq $club } | Select-Object -First 1)
                    if ($leagueRow.Count) { $lg=[string]$leagueRow[0][3] }
                }
                $fieldRow.Cells['Lg Fld%'].Value=$fieldExtras['rates']["$sy|$lg|$pos"]
                if ($pos -eq 'C' -and !$isReplay) {
                    $records=@(foreach ($rec in $fieldExtras['catchers'][$id]) {
                        if (($sy -eq 'Career' -and $rec[0] -le $limit) -or ($sy -eq [string]$rec[0] -and ($club -eq 'Total' -or $club -eq $rec[1]))) { ,$rec }
                    })
                    # Grid rows are still in source order here, before interactive sorting.
                    if ($sy -ne 'Career' -and $club -ne 'Total' -and $records.Count -gt 1) {
                        $key194="$sy|$club"
                        $ordinal194=[int]$stints194[$key194]
                        $stints194[$key194]=$ordinal194+1
                        if ($ordinal194 -lt $records.Count) {
                            $records=,($records[$ordinal194])
                        } else { $records=@() }
                    }
                    Set-CatcherTotals $fieldRow $records
                }
                if ($fieldRow.Cells['Pos'].Value -eq 'C') { $showCatcher=$true }
            }
            foreach ($col in 'PB','SB','CS','CS%') { $grid.Columns[$col].Visible=$showCatcher }
            $grid.Columns['SB'].ToolTipText='Stolen bases allowed as catcher'
            $grid.Columns['CS'].ToolTipText='Runners caught stealing'
            $grid.Columns['CS%'].ToolTipText='Runners caught stealing per 100 attempts'
        }
        if ($script:mode -eq 'batting' -and $id -eq 'tayloci99' -and $limit -ge 1912) {
            $summary.Text='1912 West Baden source conflict: 0 hits and 1 HR. Batting totals include the disputed line.'
            $summary.Visible=$true
        }
        $allStarYears=@{}
        foreach ($eventRow in $events) {
            if ($eventRow[2] -eq 'All-Star') { $allStarYears[[string]$eventRow[0]]=$true }
        }
        foreach ($statRow in $grid.Rows) {
            $yearCell=$statRow.Cells['Season']
            $displayYear=[string]$yearCell.Value
            if ($allStarYears.ContainsKey($displayYear)) {
                $yearCell.Value="$displayYear ★"
                $yearCell.ToolTipText="$displayYear All-Star selection"
            }
        }
        if ($warYear -and $script:mode -in 'batting','pitching','fielding') {
            Set-CareerWar $grid $script:mode $warYears[$warYear]
        }
        try { Set-ReplayWins2104 $script:war2102 $folder $stamp2104 $savedRows2104 $projectionRecords $fieldIds2103 }
        catch { $key=''; Write-Verbose "Replay WAR unavailable: $_" }
        foreach ($total in $grid.Rows) {
        if ($total.Cells[0].Value -ne 'Career') { continue }
        $total.DefaultCellStyle.Font = $script:statBoldFont
        $total.DefaultCellStyle.BackColor = $script:theme19.Career
        }
    }
    if ($script:mode -in 'batting','pitching','fielding','postseason') {
        $focusRow=if ($activeRow -ge 0 -and $activeRow -lt $grid.Rows.Count) { $grid.Rows[$activeRow] }
        if ($stage122) { Write-LoadTime "$stage122 rows added" }
        Initialize-StatRows $year
        Initialize-StatLayout
        $layoutButton.Visible=$true
        if ($null -ne $focusRow) { $activeRow=$focusRow.Index }
    }
    } finally {
        if ($batch122) {
            $grid.AutoSizeColumnsMode=$oldCols122
            $grid.AutoSizeRowsMode=$oldRows122
        }
    }
    if ($stage122) { Write-LoadTime "$stage122 grid sized" }
    # Reapply the initial placement once after the first successful lookup.
    if (!$script:firstPlayerPlaced -and $form.WindowState -ne 'Minimized') {
        $targetDisplay=[Windows.Forms.Screen]::FromControl($form)
        if ($cardWindow.Current.NativeWindowHandle) {
            $targetDisplay=[Windows.Forms.Screen]::FromHandle([IntPtr]$cardWindow.Current.NativeWindowHandle)
        }
        $work=$targetDisplay.WorkingArea
        $form.WindowState='Normal'
        $form.Bounds=[Drawing.Rectangle]::new(
            [int]($work.Left+0.06*$work.Width),[int]($work.Top+0.09*$work.Height),
            [int](0.88*$work.Width),[int](0.82*$work.Height))
        $form.WindowState='Maximized'
        $form.PerformLayout()
        $script:firstPlayerPlaced=$true
        [void]$form.BeginInvoke([Action]{
            if ($form.IsDisposed -or $form.WindowState -ne 'Maximized') { return }
            $usable=[Windows.Forms.Screen]::FromControl($form).WorkingArea
            if ($form.Width -lt 0.94*$usable.Width -or $form.Height -lt 0.94*$usable.Height) {
                $form.WindowState='Normal'
                $form.Bounds=$usable
                $form.WindowState='Maximized'
                if ($form.Width -lt 0.94*$usable.Width -or $form.Height -lt 0.94*$usable.Height) {
                    $form.WindowState='Normal'
                    $form.Bounds=$usable
                }
            }
            $form.PerformLayout()
            Resize-CardHeader
            Set-GridPins
            $grid.RefreshTools()
        })
    }
    if ($stage122) { Write-LoadTime "$stage122 placement complete" }
    # Size new cards for the expanded view so restoring the header still leaves room for the grid.
    $measureExpanded=$placeCard -and $script:compactCard -and !$script:focusCard -and $form.WindowState -eq 'Normal'
    if ($measureExpanded) { Set-CardDisplay $false } else { Set-CardDisplay $script:compactCard }
    $measuredWidth126=$headerText.ClientSize.Width
    Resize-CardHeader
    $grid.CurrentCell = $null
    $grid.ClearSelection()
    if ($script:mode -ne 'game logs') {
        # Restoring AllCells after the batch already measures the full grid.
        if (!$batch122 -or $grid.AutoSizeColumnsMode -ne 'AllCells') { $grid.AutoResizeColumns() }
        if (!$batch122 -or $grid.AutoSizeRowsMode -ne 'AllCells') { $grid.AutoResizeRows() }
    }
    if ($placeCard -and !$script:focusCard -and $form.WindowState -eq 'Normal') {
        $bounds = [Windows.Forms.Screen]::FromControl($form).WorkingArea
        if ($placeCard -and $cardWindow.Current.NativeWindowHandle) {
            $bounds = [Windows.Forms.Screen]::FromHandle([IntPtr]$cardWindow.Current.NativeWindowHandle).WorkingArea
        }
        $contentWidth = $grid.Columns.GetColumnsWidth([Windows.Forms.DataGridViewElementStates]::Visible) + 28
        $contentWidth = [Math]::Max($contentWidth, [Math]::Max($bio.PreferredWidth + $actions.PreferredSize.Width + [int]$portrait.Visible * $portrait.Width + [int]$uniform.Visible * $uniform.Width + [int]$logo.Visible * $logo.Width + 48, $nav.PreferredSize.Width + 32))
        $headerSides = [int]$portrait.Visible * $portrait.Width + [int]$uniform.Visible * $uniform.Width + [int]$logo.Visible * $logo.Width + 40
        $contentWidth = [Math]::Max($contentWidth,$status.PreferredWidth + $script:seasonIconCount*($seasonIconSide+6) + 8 + [int]$positionBadge.Visible * $positionBadge.Width + [int]$numberLabel.Visible * $numberLabel.Width + $headerSides)
        if ($live.Visible) { $contentWidth = [Math]::Max($contentWidth,$replayMinWidth + 20) }
    
        $targetWidth=[int][Math]::Min($bounds.Width * 0.96,$contentWidth)
        $form.ClientSize=[Drawing.Size]::new($targetWidth,$form.ClientSize.Height)
    }
    $header.PerformLayout()
    if ($form.WindowState -ne 'Maximized' -or $headerText.ClientSize.Width -ne $measuredWidth126) {
        Resize-CardHeader
        $header.PerformLayout()
    }
    if ($placeCard -and !$script:focusCard -and $form.WindowState -eq 'Normal') {
        # Measure the rendered rows at their fitted width. Account for window
        # chrome separately because WorkingArea describes the outer window.
        $frameHeight=$form.Height-$form.ClientSize.Height
        $rowsHeight=$grid.Rows.GetRowsHeight([Windows.Forms.DataGridViewElementStates]::Visible)
        $needed=$rowsHeight+$grid.ColumnHeadersHeight+$header.Height+$toolbar.Height+4
        if ($live.Visible) { $needed+=$live.Height }
        $columnsWidth=$grid.Columns.GetColumnsWidth([Windows.Forms.DataGridViewElementStates]::Visible)
        if ($columnsWidth -gt $grid.ClientSize.Width-2) {
            $needed += [Windows.Forms.SystemInformation]::HorizontalScrollBarHeight
        }
        if ($needed+$frameHeight -gt $bounds.Height) {
            $form.Bounds=$bounds
            $form.PerformLayout()
            Resize-CardHeader
        } else {
            $form.ClientSize=[Drawing.Size]::new($form.ClientSize.Width,$needed)
            $form.Location=[Drawing.Point]::new(
                $bounds.Left + [int](($bounds.Width-$form.Width)/2),
                $bounds.Top + [int](($bounds.Height-$form.Height)/2))
        }
    }
    if ($measureExpanded) { Set-CardDisplay $true; Resize-CardHeader }
    $script:lastGridView=$viewToken
    $script:gridReady=$true
    Set-GridPins
    if ($grid.Rows.Count -and $grid.Visible) {
        $grid.HorizontalScrollingOffset=0
        if ($restoreView) {
            $script:navDriver.Across($previousX)
            $script:navDriver.DownTo($previousTop)
        } else {
            if ($script:mode -eq 'postseason') {
                foreach ($sr in $grid.Rows) {
                    if ([string]$sr.Cells['Season'].Value -eq [string]$year) { $activeRow=$sr.Index; break }
                }
            }
            $pageRows=$grid.DisplayedRowCount($false)
            $script:navDriver.DownTo([Math]::Max(0,([int]$activeRow-[int][Math]::Floor($pageRows/2))))
        }
    }
    Update-PinnedTotal
    $script:placedCard=$placementKey
    if ($script:mode -eq "transactions") { Show-Timeline210 }
    $script:verifiedWindow=$windowToken
    $script:lastKey = $key
    if ($stage122) { Write-LoadTime "$stage122 populated" }
    if ($script:war2102 -and $stamp2104 -and $script:warJob121 -and $key) {
        $script:pending122=@{Key=$key;Ctx=$script:war2102;Dir=$folder;Stamp=$stamp2104;Saved=$savedRows2104;Records=$projectionRecords;Fields=$fieldIds2103;Pace=$pace122;Selection=$selection242;Source=$source122;Mode=$script:mode}
    }
}
function Set-Dialog19($root19) {
    if (!$script:dark19) { return }
    $root19.BackColor=$script:theme19.Canvas
    $root19.ForeColor=$script:theme19.Text
    foreach ($child19 in $root19.Controls) {
        if ($child19 -is [Windows.Forms.Button]) {
            $child19.FlatStyle='Flat'
            $child19.BackColor=$script:theme19.Columns
            $child19.ForeColor=$script:theme19.Text
        } elseif ($child19 -is [Windows.Forms.TextBoxBase] -or $child19 -is [Windows.Forms.ListControl]) {
            $child19.BackColor=$script:theme19.Stripe
            $child19.ForeColor=$script:theme19.Text
        } elseif ($child19.HasChildren) { Set-Dialog19 $child19 }
    }
}
function Set-CardColors19 {
$grid.BackgroundColor = $script:theme19.Canvas
$grid.GridColor = $script:theme19.Line
$grid.ColumnHeadersDefaultCellStyle.BackColor = $script:theme19.Columns
$grid.AlternatingRowsDefaultCellStyle.BackColor = $script:theme19.Stripe
$honors.BackColor = $script:theme19.Honors
$nav.BackColor = $script:theme19.Canvas
$options.BackColor=$script:theme19.Tools
$toolbar.BackColor = $script:theme19.Canvas
$summary.BackColor = $script:theme19.Canvas
$facts.BackColor = $script:theme19.Canvas
$live.BackColor = $script:theme19.Replay
$live.ForeColor = $script:theme19.Text
$insightLine.BackColor=$script:theme19.Info
$insightLine.ForeColor=$script:theme19.BlueInk
$numberHistory.BackColor=$script:theme19.Numbers
$storyLine.BackColor = $script:theme19.Canvas
$storyLine.ForeColor = $script:theme19.Story
$featured221.BackColor=$script:theme19.Canvas
$featured221.ForeColor=$script:theme19.Text
$storyNav222.ForeColor=$script:theme19.BlueInk
$storyNav222.BackColor=$script:theme19.Canvas
$seasonHighlight.BackColor=$script:theme19.Highlight
$seasonHighlight.ForeColor=$script:theme19.HighlightInk
$highlightCaption.BackColor=$seasonHighlight.BackColor
$warLine.BackColor=$script:theme19.History
$warLine.ForeColor=$script:theme19.HistoryInk
$leagueSummary.BackColor=$seasonHighlight.BackColor
$gridTools.BackColor=$script:theme19.ToolBar
$display16.BackColor=$gridTools.BackColor
$menus16.BackColor=$gridTools.BackColor
$rowTools.BackColor=$gridTools.BackColor
$rowSlide.BackColor=$rowTools.BackColor
$portrait.BackColor = $script:theme19.Canvas
$identityBar.BackColor=$script:theme19.Identity
$bio.BackColor=$identityBar.BackColor
$bio.ForeColor=$script:theme19.IdentityInk
$highlightCaption.ForeColor=$script:theme19.Gold
$seasonHonor.BackColor=$script:theme19.SeasonHonors
$seasonHonor.ForeColor=$script:theme19.Mint
$awardPeriod.ForeColor=$seasonHonor.ForeColor
$leagueSummary.ForeColor=$script:theme19.Rank
$logo.BackColor = $script:theme19.Canvas
$uniform.BackColor=$script:theme19.Canvas
    $headerText.BackColor = $script:theme19.Canvas

    $form.BackColor=if ($script:dark19) { $script:theme19.Canvas } else { [Drawing.SystemColors]::Control }
    $form.ForeColor=if ($script:dark19) { $script:theme19.Text } else { [Drawing.SystemColors]::ControlText }
    $grid.DefaultCellStyle.BackColor=$script:theme19.Canvas
    $grid.DefaultCellStyle.ForeColor=if ($script:dark19) { $script:theme19.Text } else { [Drawing.SystemColors]::WindowText }
    $grid.ColumnHeadersDefaultCellStyle.ForeColor=$form.ForeColor
    $ageChip.BackColor=[Drawing.Color]::FromArgb(20,51,85)
    $ageChip.ForeColor=[Drawing.Color]::White
    if ($script:appearance191 -in 'TeamLight','TeamDark') {
        $grid.ColumnHeadersDefaultCellStyle.ForeColor=$script:theme19.ClubInk
        $ageChip.BackColor=$script:theme19.Accent
        $ageChip.ForeColor=$script:theme19.AccentInk
    }
    if ($script:rawPrimary192) {
        $status.BackColor=$script:rawPrimary192
        $live.Tag=$script:rawAccent192
        if ($script:appearance191 -in 'TeamLight','TeamDark') {
            $status.BackColor=$script:theme19.Active
            $live.Tag=$script:theme19.Accent
        }
        $status.ForeColor=Get-ClubInk191 $status.BackColor
    }
    if ($identityBar.Visible) { Set-Identity199 }
    $bio.Invalidate()
    $grid.SetTotalColors($script:theme19.Career,$script:theme19.TotalInk)
    foreach ($ctl19 in (@($gridTools.Controls)+@($rowTools.Controls)+@($display16.Controls)+@($menus16.Controls))) {
        if ($ctl19 -is [Windows.Forms.Button]) {
            $ctl19.ForeColor=$script:theme19.ToolInk
            if ($ctl19 -eq $sizeReadout) {
                $ctl19.BackColor=$script:theme19.Canvas
                $ctl19.ForeColor=$script:theme19.Text
            }
            $ctl19.FlatAppearance.MouseOverBackColor=$script:theme19.Hover
            $ctl19.FlatAppearance.MouseDownBackColor=$script:theme19.Pressed
        }
    }
    foreach ($ctl19 in (@($actions.Controls)+@($buttons.Values)+@($switchPost))) {
        if ($ctl19 -is [Windows.Forms.Button]) {
            $ctl19.FlatAppearance.BorderColor=$script:theme19.Border
            $ctl19.BackColor=$script:theme19.Canvas
            $ctl19.ForeColor=$form.ForeColor
        }
    }
    $focusButton.BackColor=if ($script:focusCard) { $script:theme19.Focus } else { $gridTools.BackColor }
    foreach ($ctl19 in $numberHistory.Controls) {
        $ctl19.ForeColor=$script:theme19.NumberInk
    }
    for ($j19=0;$j19 -lt 3;$j19++) {
        $sampleParts[$j19].BackColor=Get-ReplayColor19 (@('#EFF1F4','#E8F1F9','#E3F3EC')[$j19])
        $sampleParts[$j19].ForeColor=$script:theme19.BlueInk
    }
    $boardInk17=[Drawing.ColorTranslator]::FromHtml('#14283D')
    if ($script:appearance191 -in 'TeamLight','TeamDark') {
        $boardInk17=Mix-Club191 $script:theme19.Active ([Drawing.Color]::FromArgb(12,21,34)) 0.65
    }
    foreach ($action17 in @($web,$details)) {
        $action17.FlatAppearance.MouseOverBackColor=$script:theme19.Hover
        $action17.FlatAppearance.MouseDownBackColor=$script:theme19.Pressed
    }
    $bg19=@('#FFFFFF','#184C41','#EDF4FA','#FCF6E8','#F1F2F3')
    $fg19=@('#334155','#FFFFFF','#193D59','#534427','#394551')
    foreach ($table19 in $replayTables.Values) {
        $table19.Panel.ForeColor=$boardInk17
        $table19.Panel.BackColor=$script:theme19.Canvas
        $table19.Panel.Invalidate()
        foreach ($cell19 in $table19.Panel.Controls) {
            if ($cell19 -is [ReplayCell15]) { $cell19.Neutral=Get-ReplayColor19 '#FCF6E8' }
            $r19=$table19.Panel.GetRow($cell19)
            if ($r19 -eq 0) {
                $cell19.BackColor=$boardInk17
                $cell19.ForeColor=[Drawing.Color]::White
                continue
            }
            $cell19.BackColor=Get-ReplayColor19 $bg19[$r19]
            $cell19.ForeColor=if ($r19 -eq 1 -and $script:appearance191 -in 'TeamLight','TeamDark') { $script:theme19.ClubInk } elseif ($r19 -eq 1) { [Drawing.Color]::White } else { Get-ReplayColor19 $fg19[$r19] }
        }
    }
    $form.Invalidate($true)
}
function Show-Appearance19 {
    $timer.Stop()
    $prefs19=[Windows.Forms.Form]::new()
    try {
        $prefs19.Text='Settings · Appearance'
        $prefs19.StartPosition='CenterParent'
        $prefs19.FormBorderStyle='FixedDialog'
        $prefs19.MaximizeBox=$false
        $prefs19.MinimizeBox=$false
        $prefs19.Font=Get-DialogFont271 Appearance
        $prefs19.AutoScaleMode='None'
        $area192=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $u19=[int][Math]::Min([Math]::Floor([Math]::Min($area192.Width/26.0,($area192.Height-60)/21.0)),[Math]::Max(26.0,[double]$prefs19.Font.Height))
        $prefs19.ClientSize=[Drawing.Size]::new((24*$u19),(20*$u19))
        $pick19=[AppearancePicker192]::new()
        $pick19.Font=[Drawing.Font]::new('Segoe UI',[single]($u19*0.93),'Bold','Pixel')
        $pick19.ItemHeight=$pick19.Font.Height+[int]($u19*0.32)
        $pick19.IntegralHeight=$false
        $pick19.DropDownHeight=4*$pick19.ItemHeight+6
        $pick19.SetBounds($u19,[int]($u19*0.65),(22*$u19),(2*$u19))
        $pick19.AccessibleName='Theme'
        [void]$pick19.Items.Add('Team Immersion (default)')
        [void]$pick19.Items.Add('Team Immersion Dark')
        [void]$pick19.Items.Add('Classic')
        [void]$pick19.Items.Add('Dark')
        $prefs19.Controls.Add($pick19)
        $pick19.ItemHeight=$pick19.Font.Height+[int]($u19*0.32)
        $label198=[Windows.Forms.Label]::new()
        $label198.Text='WAR shading'
        $label198.TextAlign='MiddleLeft'
        $label198.SetBounds($u19,(14*$u19),(9*$u19),(2*$u19))
        $prefs19.Controls.Add($label198)
        $pick198=[AppearancePicker192]::new()
        $pick198.AccessibleName='WAR shading'
        $pick198.Font=$pick19.Font
        $pick198.IntegralHeight=$false
        $pick198.SetBounds((10*$u19),(14*$u19),(13*$u19),(2*$u19))
        $prefs19.Controls.Add($pick198)
        $pick198.ItemHeight=$pick19.ItemHeight
        $pick198.DropDownHeight=3*$pick198.ItemHeight+6
        $pick198.Items.AddRange([object[]]@('Off (default)','WAR Cells','Full Rows'))
        $pick198.SelectedIndex=$script:heat198
        $preview19=@()
        foreach ($line19 in 'Season      Team      G        AB        H','1986          NYN      149      551      171','Replay      NYN        77      286        96','Split season total','Highlighted season','Career totals') {
            $ex19=[Windows.Forms.Label]::new()
            $ex19.Text='   '+$line19
            $ex19.TextAlign='MiddleLeft'
            $ex19.SetBounds($u19,([int](($preview19.Count*1.65+3)*$u19)),(22*$u19),([int][Math]::Ceiling(1.65*$u19)))
            $prefs19.Controls.Add($ex19)
            $preview19+=$ex19
        }
        $pick19.Add_SelectedIndexChanged({
            $previewKey193=$script:themeKeys193[$pick19.SelectedIndex]
            $demo19=$previewKey193 -in 'Dark','TeamDark'
            $demoTeam191=$previewKey193 -in 'TeamLight','TeamDark'
            $demoClub191=Get-ClubPalette191 $demo19
            $colors19=if ($demo19) { @('#293A4D','#204972','#164436','#403355','#724D10','#24504D') }
                else { @('#E8EFF2','#CFE6FB','#DFF3E7','#ECE5F7','#FFE29E','#DEEBE7') }
            for ($k19=0;$k19 -lt $preview19.Count;$k19++) {
                $preview19[$k19].BackColor=[Drawing.ColorTranslator]::FromHtml($colors19[$k19])
                if ($demoTeam191 -and $k19 -eq 0) {
                    $preview19[$k19].BackColor=$demoClub191.Columns
                    $preview19[$k19].ForeColor=$demoClub191.ClubInk
                    continue
                }
                if ($demoTeam191 -and $k19 -eq 5) { $preview19[$k19].BackColor=$demoClub191.Career }
                $preview19[$k19].ForeColor=if ($demo19) { [Drawing.Color]::White } else { [Drawing.Color]::Black }
            }
        })
        $pick19.SelectedIndex=[Array]::IndexOf($script:themeKeys193,$script:appearance191)
        $x19=1
        foreach ($title19 in 'Reset','Cancel','Apply') {
            $b19=[Windows.Forms.Button]::new()
            $b19.Text=$title19
            $b19.SetBounds(($x19*$u19),(17*$u19),(6*$u19),(2*$u19))
            $x19+=8
            if ($title19 -eq 'Reset') { $b19.Add_Click({ $pick19.SelectedIndex=0; $pick198.SelectedIndex=0 }) }
            elseif ($title19 -eq 'Cancel') { $b19.DialogResult='Cancel'; $prefs19.CancelButton=$b19 }
            else { $b19.DialogResult='OK'; $prefs19.AcceptButton=$b19 }
            $prefs19.Controls.Add($b19)
        }
        Set-Dialog19 $prefs19
        if ($prefs19.ShowDialog($form) -ne 'OK') { return }
        $name19=$script:themeKeys193[$pick19.SelectedIndex]
        $next19=$name19 -in 'Dark','TeamDark'
        try {
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($script:themePath19))
            [IO.File]::WriteAllText($script:themePath19,$name19)
            [IO.File]::WriteAllText($script:heatPath198,[string]$pick198.SelectedIndex)
        } catch { [void][Windows.Forms.MessageBox]::Show($form,'Could not save the preference. The theme will apply for this session only.','Appearance') }
        if ($name19 -ne $script:appearance191 -or $pick198.SelectedIndex -ne $script:heat198) {
            $script:heat198=$pick198.SelectedIndex
            $script:appearance191=$name19
            Set-Palette19 $next19
            if ($name19 -in 'TeamLight','TeamDark') { Sync-Club191 } else { Set-CardColors19 }
            $script:lastKey=''
            Update-Card
        }
    } catch { [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Appearance') }
    finally { $prefs19.Dispose(); $timer.Start() }
}
if ($script:appearance191 -in 'TeamLight','TeamDark') { Sync-Club191 } elseif ($script:dark19) { Set-CardColors19 }
$startup125.Dispose()
Write-LoadTime 'Window built'
$tables124=Finish-Lookups124 $task124 $inputs124 $json
$index=$tables124.names
$bios=$tables124.bio
$script:playerLinks254=$tables124.links
$jerseys=$tables124.numbers
$tables124=$task124=$inputs124=$parser124=$null
Write-LoadTime 'Lookups ready'
# Only touch the archives on the WinForms thread, one directory per idle tick.
$script:books123=[Collections.Queue]::new()
foreach ($zip123 in @($profiles,$honorArchive,$teamCareerArchive,$summaryArchive,$highlightArchive,$bioArchive,$script:storyBook220,$post,$rankArchive,$peerBook264)) {
    if ($zip123) { $script:books123.Enqueue($zip123) }
}
$warm123=New-Object Windows.Forms.Timer
$warm123.Interval=180
$warm123.Add_Tick({
    if ($script:books123.Count) {
        try { $book123=$script:books123.Dequeue(); [void]$book123.Entries.Count } catch { Write-LoadTime 'Index warmup incomplete' }
    }
    if (!$script:books123.Count) { $warm123.Stop(); Write-LoadTime 'Indexes warmed' }
})
$timer = New-Object Windows.Forms.Timer
$timer.Interval = 1200
$timer.Add_Tick({ try { Receive-CardModel; Update-Card } catch { Clear-Card "Waiting for APC: $($_.Exception.Message)" } })
# Maximize only after Windows creates and shows the native window.
$script:firstPlayerPlaced=$false
$form.Opacity=0
$form.Add_Shown({
    try {
        $form.WindowState='Maximized'
        $form.PerformLayout()
        $screen123=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        if ($form.Width -lt 0.94*$screen123.Width -or $form.Height -lt 0.94*$screen123.Height) {
            $form.WindowState='Normal'
            $form.Bounds=$screen123
            $form.WindowState='Maximized'
            $form.PerformLayout()
        }
        $form.Opacity=1
        $form.Refresh()
        Write-LoadTime 'Window shown'
        $warm123.Start()
        Update-Card
    } catch { Clear-Card "Waiting for APC: $($_.Exception.Message)" }
    finally { $form.Opacity=1; $timer.Start() }
})
[Windows.Forms.Application]::AddMessageFilter($script:navDriver)
try { [void]$form.ShowDialog() } finally { $warm123.Dispose(); if ($script:rosterJob126) { $script:rosterJob126.Worker.Dispose() }; if ($script:warJob121) { $script:warJob121.PS.Dispose() }; Close-BattingCache282; [Windows.Forms.Application]::RemoveMessageFilter($script:navDriver); Clear-Portrait; Clear-Brand; $timer.Dispose(); $cardHints.Dispose(); foreach ($code215 in $tiles215.Keys) { $awardControls[$labels213[$code215]].Icon.Image=$letters215[$code215] }; foreach ($pic215 in $images215.Values) { $pic215.Dispose() }; foreach ($badge in $awardControls.Values) { $badge.Icon.Image.Dispose() }; $bioArchive.Dispose(); if ($script:storyBook220) { $script:storyBook220.Dispose() }; $highlightArchive.Dispose(); $summaryArchive.Dispose(); $peerBook264.Dispose(); $rankArchive.Dispose(); $history.Dispose(); $profiles.Dispose(); $honorArchive.Dispose(); $txArchive.Dispose(); $milestones.Dispose(); $post.Dispose(); $voteArchive.Dispose(); $teamCareerArchive.Dispose(); $form.Dispose(); foreach ($font271 in $script:fonts271.Values) { $font271.Dispose() }; foreach ($pair in $script:zoomFonts.Values) { foreach ($fontItem in $pair) { $fontItem.Dispose() } } }
