function Wait-CardOperation($operation,[Type]$resultType) {
    $task = $script:asTask.MakeGenericMethod($resultType).Invoke($null,@($operation))
    $task.GetAwaiter().GetResult()
}
function Get-CardHeading($element,$processId,[switch]$ReplayGrid,$mode='batting',[switch]$CaptureOnly,$Frame=$null) {
    if (!('CardCapture' -as [type])) {
        Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
public static class CardCapture {
    [DllImport("user32.dll")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr value);
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(Point point);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd,out uint process);
    [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr hwnd,IntPtr dc,uint flags);
    [StructLayout(LayoutKind.Sequential)] struct Bounds { public int Left,Top,Right,Bottom; }
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr hwnd,out Bounds r);
    // Locate the 25 header cells, then isolate the second numeric row by the games column.
    public static string Digits;
    static readonly string[] Samples={"8001111000111111001100110011000110110011001111110011111100110011111000011111001110111111000111100","5011111100111111001110000011000000111111001111110000000110000001111100011011001110111111000111100","3001111000111111001100110010001100000111000001100000001100000001111000011011001110111111000111100","9001110000111111011100110110001101100011111100111011111110011001101000110011001100111111000111000","4000001100000111000001110000111100011111001111110010011101100111011111111111111110000111000001110","0000111000111111001100110011000101100001111000011110000111100001101100011011001100111111000111100","7111111111111111100000110000011100000110000001100000110000011000000110000001100000111000001110000","1000000110001111100111111111111111000011100000111000001110000011100000111000001110000011100000111","2001111000111111001100111110000110000001100000110000011100001110001110000011000000111111111111111","6000111000111111001100111011000111100110011111110111001111110001101100011011001110111111000011100"};
    static bool Dark(Bitmap b,int x,int y) {
        Color c=b.GetPixel(x,y);
        return 299*c.R+587*c.G+114*c.B<105000;
    }
    static string ReadCell(Bitmap b, Rectangle box) {
        string result="";
        for(int x=box.Left;x<box.Right;) {
            int start=x,top=box.Bottom,bottom=box.Top;
            for(;x<box.Right;x++) {
                bool ink=false;
                for(int y=box.Top;y<box.Bottom;y++) if(Dark(b,x,y)) {
                    ink=true;top=Math.Min(top,y);bottom=Math.Max(bottom,y+1);
                }
                if(!ink) break;
            }
            int width=x-start,height=bottom-top;
            x++;
            if(width==0) continue;
            if(height<box.Height*.4 && width<box.Height*.45) { result+="."; continue; }
            int count=Math.Max(1,(int)Math.Round(width/(height*.68)));
            for(int n=0;n<count;n++) {
                int left=start+width*n/count,right=start+width*(n+1)/count;
                var mask=new char[96];
                for(int k=0;k<96;k++) mask[k]=Dark(b,left+(int)(((k%8)+.5)*(right-left)/8),top+(int)(((k/8)+.5)*height/12))?'1':'0';
                int best=97,other=97; char digit='?';
                foreach(string s in Samples) {
                    int diff=0;
                    for(int k=0;k<96;k++) if(mask[k]!=s[k+1]) diff++;
                    if(diff<best) { if(s[0]!=digit) other=best; best=diff;digit=s[0]; }
                    else if(s[0]!=digit) other=Math.Min(other,diff);
                }
                if(best>18 || other-best<3) return "?";
                result+=digit;
            }
        }
        return result;
    }
    static int replayRowY;
    static Bitmap ReplayCells(Bitmap image,int count,int targetRow) {
        Digits=null;
        int w=image.Width,h=image.Height;
        for(int y=0;y<h-5;y++) {
            var spans=new System.Collections.Generic.List<Rectangle>();
            int color=image.GetPixel(w/35,y).ToArgb();
            for(int x=0;x<w;) {
                if(image.GetPixel(x,y).ToArgb()!=color) { x++; continue; }
                int left=x++;
                while(x<w && image.GetPixel(x,y).ToArgb()==color) x++;
                if(x-left>=w/60) spans.Add(new Rectangle(left,y,x-left,1));
            }
            if(spans.Count!=count+1 || spans[0].Left>w/16 || spans[count].Right<w*8/10) continue;
            bool aligned=true;
            for(int i=1;i<=count;i++) if(spans[i].Left-spans[i-1].Right>w/120) aligned=false;
            if(!aligned) continue;
            var games=spans[count==28 ? 4 : 1];
            int bands=0,top=0;
            bool inBand=false,body=false;
            for(int yy=y+1;yy<h;yy++) {
                if(image.GetPixel(games.Left+2,yy).GetBrightness()>.85) body=true;
                else if(!body) continue;
                bool ink=false;
                if(image.GetPixel(games.Left+2,yy).GetBrightness()>.80)
                    for(int xx=games.Left+2;xx<games.Right-1;xx++)
                        if(image.GetPixel(xx,yy).GetBrightness()<.40) { ink=true; break; }
                if(ink && !inBand) top=yy;
                if(!ink && inBand && yy-top>=4 && ++bands==targetRow) {
                    var values=new string[count];
                    var output=new Bitmap(8*100,((count+7)/8)*56);
                    using(var g=Graphics.FromImage(output)) {
                        g.Clear(Color.White);
                        for(int col=0;col<count;col++) {
                            var cell=spans[col+1];
                            var src=new Rectangle(cell.Left,top-1,cell.Width,yy-top+2);
                            values[col]=ReadCell(image,src);
                            float scale=Math.Min(92f/src.Width,40f/src.Height);
                            int width=(int)(src.Width*scale),height=(int)(src.Height*scale);
                            g.DrawImage(image,new Rectangle((col%8)*100+(100-width)/2,(col/8)*56+(56-height)/2,width,height),src,GraphicsUnit.Pixel);
                        }
                    }
                    Digits=String.Join("|",values);
                    replayRowY=(top+yy)/2;
                    return output;
                }
                inBand=ink;
            }
        }
        return null;
    }
    public static byte[] Heading(Rectangle window,uint process,IntPtr hwnd,bool replay,int count,int targetRow) {
        if (window.Width<100 || window.Height<100) throw new InvalidOperationException("APC card bounds unavailable.");
        var area=new Rectangle(window.Left+window.Width/5,window.Top+window.Height/30,
                               window.Width*3/5,Math.Max(20,window.Height/21));
        if (replay) area=new Rectangle(window.Left+window.Width/150,window.Top+window.Height/4,
                                       window.Width*85/100,window.Height*13/100);
        IntPtr previous=SetThreadDpiAwarenessContext(new IntPtr(-4));
        try {
            if(hwnd!=IntPtr.Zero) {
                Bounds r;
                if(GetWindowRect(hwnd,out r) && r.Right>r.Left && r.Bottom>r.Top) {
                    window=Rectangle.FromLTRB(r.Left,r.Top,r.Right,r.Bottom);
                    area=replay ? new Rectangle(window.Left+window.Width/150,window.Top+window.Height/4,window.Width*85/100,window.Height*13/100) : new Rectangle(window.Left+window.Width/5,window.Top+window.Height/30,window.Width*3/5,Math.Max(20,window.Height/21));
                }
            }
            if(count==-1) area=new Rectangle(window.Left+window.Width*855/1000,window.Top+window.Height/30,window.Width*14/100,window.Height*60/100);
            if(count==-2) area=new Rectangle(window.Left+window.Width*48/100,window.Top+window.Height*76/100,window.Width*22/100,window.Height*12/100);
            if(count==-3) area=new Rectangle(window.Left+window.Width*7/1000,window.Top+window.Height*38/1000,
                window.Width*91/1000,window.Height*201/1000);
            bool covered=false;
            for(int sy=1;sy<=5;sy++) for(int x=1;x<=5;x++) {
                uint owner;
                GetWindowThreadProcessId(WindowFromPoint(new Point(area.Left+x*area.Width/6,area.Top+sy*area.Height/6)),out owner);
                if(owner!=process) { covered=true; break; }
            }
            using(var bitmap=new Bitmap(area.Width,area.Height))
            using(var g=Graphics.FromImage(bitmap))
            using(var stream=new MemoryStream()) {
                if (covered && replay) {
                    // APC's entire Replay row can be exposed even when the helper covers
                    // the unused margin below it. Only accept a row owned by APC.
                    g.CopyFromScreen(area.Location,Point.Empty,area.Size);
                    using(var visible=ReplayCells(bitmap,count,targetRow)) {
                        if(visible!=null && replayRowY>=0) {
                            bool own=true;
                            for(int col=1;col<=24;col++) {
                                uint id;
                                GetWindowThreadProcessId(WindowFromPoint(new Point(area.Left+area.Width*col/27,area.Top+replayRowY)),out id);
                                if(id!=process) { own=false; break; }
                            }
                            if(own) { visible.Save(stream,ImageFormat.Png); return stream.ToArray(); }
                        }
                    }
                }
                if (covered) {
                    uint owner;
                    GetWindowThreadProcessId(hwnd,out owner);
                    if (hwnd==IntPtr.Zero || owner!=process) return null;
                    using(var card=new Bitmap(window.Width,window.Height))
                    using(var canvas=Graphics.FromImage(card)) {
                        var dc=canvas.GetHdc();
                        bool painted;
                        try { painted=PrintWindow(hwnd,dc,2); }
                        finally { canvas.ReleaseHdc(dc); }
                        if (!painted) return null;
                        var crop=new Rectangle(area.Left-window.Left,area.Top-window.Top,area.Width,area.Height);
                        g.DrawImage(card,new Rectangle(Point.Empty,area.Size),crop,GraphicsUnit.Pixel);
                    }
                } else {
                    g.CopyFromScreen(area.Location,Point.Empty,area.Size);
                }
                if(count==-3) {
                    var shades=new System.Collections.Generic.Dictionary<int,bool>();
                    for(int y=2;y<bitmap.Height-2;y+=4) for(int x=2;x<bitmap.Width-2;x+=4) {
                        var pixel=bitmap.GetPixel(x,y);
                        shades[(pixel.R/32)*64+(pixel.G/32)*8+pixel.B/32]=true;
                    }
                    if(shades.Count<10) return null;
                    bitmap.Save(stream,ImageFormat.Png);
                } else if (replay) {
                    using(var cells=ReplayCells(bitmap,count,targetRow)) { if(cells==null) return null; cells.Save(stream,ImageFormat.Png); }
                } else if(count<0) {
                    using(var large=new Bitmap(bitmap,bitmap.Width*2,bitmap.Height*2)) large.Save(stream,ImageFormat.Png);
                } else bitmap.Save(stream,ImageFormat.Png);
                return stream.ToArray();
            }
        } finally { if(previous!=IntPtr.Zero) SetThreadDpiAwarenessContext(previous); }
    }
}
'@
    }
    $r = $element.Current.BoundingRectangle
    $area = [Drawing.Rectangle]::new([int]$r.Left,[int]$r.Top,[int]$r.Width,[int]$r.Height)
    $count = if ($mode -eq 'portrait') { -3 } elseif ($mode -eq 'catcher') { -2 } elseif ($mode -eq 'ratings') { -1 } elseif ($mode -in 'pitching','identityPitch') { 28 } else { 24 }
    $targetRow=if ($mode -in 'identityBat','identityPitch') { 1 } else { 2 }
    if ($null -ne $Frame) { $png=$Frame.Png; $digits=$Frame.Digits } else {
    $png = [CardCapture]::Heading($area,[uint32]$processId,[IntPtr]$element.Current.NativeWindowHandle,[bool]$ReplayGrid,$count,$targetRow)
        $digits=[CardCapture]::Digits
    }
    if ($CaptureOnly) { if ($png) { return @{Png=$png; Digits=$digits} }; return }
    if (!$png) { $script:readStatus='APC grid unavailable'; return '' }
    if ($ReplayGrid -and $digits) {
        $direct=$digits
        if ($mode -in 'identityBat','identityPitch' -and $direct -notmatch "[?]") { return $direct }
        if ($mode -notin 'identityBat','identityPitch' -and (Convert-LiveReplayRow $direct $mode)) { return $direct }
        $script:readStatus='Checking digit recognition'
    }
    $signature = "$mode|" + [Convert]::ToBase64String($png)
    if ($mode -eq 'catcher' -and $signature -ceq $script:catcherImage) { return $script:catcherText }
    if ($mode -eq 'ratings' -and $signature -ceq $script:ratingsImage) { return $script:ratingsText }
    if ($ReplayGrid -and $signature -ceq $script:lastGridImage) { return $script:lastGridText }
    if (!$ReplayGrid -and $signature -ceq $script:lastHeadingImage) { return $script:lastHeadingText }
    if (!$script:engine) {
        Add-Type -AssemblyName System.Runtime.WindowsRuntime
        $script:engine = [Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]::TryCreateFromUserProfileLanguages()
        if (!$script:engine) { throw 'Windows OCR language unavailable' }
        $script:asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and $_.GetGenericArguments().Count -eq 1 -and
            $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
        } | Select-Object -First 1
    }
    $stream = [IO.MemoryStream]::new($png)
    $random = [System.IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($stream)
    $bitmap = $null
    try {
        $decoderType = [Windows.Graphics.Imaging.BitmapDecoder,Windows.Foundation,ContentType=WindowsRuntime]
        $decoder = Wait-CardOperation ($decoderType::CreateAsync($random)) $decoderType
        $bitmap = Wait-CardOperation ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap,Windows.Foundation,ContentType=WindowsRuntime])
        $result = Wait-CardOperation ($script:engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult,Windows.Foundation,ContentType=WindowsRuntime])
        if ($mode -eq 'catcher') {
            $script:catcherImage=$signature
            $script:catcherText=''
            $words=@(foreach ($line in $result.Lines) { foreach ($word in $line.Words) {
                $b=$word.BoundingRect
                [pscustomobject]@{T=$word.Text; X=$b.X+$b.Width/2; Y=$b.Y+$b.Height/2; H=$b.Height}
            } })
            $label=@($words | Where-Object T -eq 'Catcher')
            if ($label.Count -ne 1) { return '' }
            $cells=@($words | Where-Object { $_.X -gt $label[0].X -and [Math]::Abs($_.Y-$label[0].Y) -lt $label[0].H*.65 } | Sort-Object X)
            # The percentage independently validates both counts and their order.
            if ($cells.Count -ge 3 -and $cells[0].T -match '^\d{1,3}$' -and $cells[1].T -match '^\d{1,3}$' -and $cells[2].T -match '^\d{1,3}(\.\d)?$') {
                $sb=[int]$cells[0].T
                $cs=[int]$cells[1].T
                if (($sb+$cs) -and [Math]::Abs(100.0*$sb/($sb+$cs)-[double]$cells[2].T) -lt .051) { $script:catcherText="$sb|$cs" }
                elseif (!$sb -and !$cs -and [double]$cells[2].T -eq 0) { $script:catcherText='0|0' }
            }
            return $script:catcherText
        }
        if ($mode -eq 'ratings') {
            $names=@{'baserun'='Base Run';'sbjump'='SB Jump';'buntsac'='Bunt-Sac';'bunthit'='Bunt-Hit';'hitrun'='Hit & Run';'ofarm'='OF Arm';'carm'='C Arm';'pbrate'='PB Rate';'dppivot'='DP Pivot'}
            $words=@(foreach ($line in $result.Lines) { foreach ($word in $line.Words) {
                $rect=$word.BoundingRect
                [pscustomobject]@{T=$word.Text; X=$rect.X; Y=$rect.Y+$rect.Height/2; H=$rect.Height}
            } })
            $found=@{}
            foreach ($num in $words) {
                if ($num.T -notmatch '^\d{1,2}$' -or $num.X -lt $bitmap.PixelWidth*.48) { continue }
                $left=@($words | Where-Object { $_.X -lt $num.X -and [Math]::Abs($_.Y-$num.Y) -lt $num.H*.55 } | Sort-Object X)
                $label=(($left | ForEach-Object { $_.T }) -join '').ToLowerInvariant() -replace '[^a-z]',''
                if ($names.ContainsKey($label)) { $found[$names[$label]]=[int]$num.T }
            }
            $script:ratingsText=@(foreach ($label in 'Base Run','SB Jump','Bunt-Sac','Bunt-Hit','Hit & Run','OF Arm','C Arm','PB Rate','DP Pivot') {
                if ($found.ContainsKey($label)) { "$label $($found[$label])" }
            }) -join '    ·    '
            $script:ratingsImage=$signature
            return $script:ratingsText
        }
        if ($ReplayGrid) {
            $words = @(foreach ($line in $result.Lines) { foreach ($word in $line.Words) {
                $box=$word.BoundingRect
                [pscustomobject]@{Text=$word.Text; X=$box.X; Y=($box.Y+$box.Height/2); Height=$box.Height}
            } })
            $slots = New-Object 'string[]' $count
            foreach ($word in ($words | Sort-Object X)) {
                $col=[int][Math]::Floor($word.X/100)
                $row=[int][Math]::Floor($word.Y/56)
                if ($col -ge 0 -and $col -lt 8 -and $row -ge 0 -and (8*$row+$col) -lt $count) {
                    $slots[(8*$row)+$col]+=$word.Text
                }
            }
            $script:lastGridText = $slots -join '|'
            $script:lastGridImage = $signature
            return $script:lastGridText
        }
        $script:lastHeadingText = ($result.Lines | ForEach-Object { $_.Text }) -join [Environment]::NewLine
        $script:lastHeadingImage = $signature
        return $script:lastHeadingText
    } finally {
        if ($bitmap) { $bitmap.Dispose() }
        $random.Dispose()
        $stream.Dispose()
    }
}
