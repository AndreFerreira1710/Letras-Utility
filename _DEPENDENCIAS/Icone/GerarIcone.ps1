Add-Type -AssemblyName System.Drawing
$d="d:\Projects\Letras Utility"
$logo=[System.Drawing.Image]::FromFile("$d\logo.png")
function Render($n){
 $b=New-Object System.Drawing.Bitmap $n,$n,([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
 $g=[System.Drawing.Graphics]::FromImage($b)
 $g.SmoothingMode='AntiAlias';$g.InterpolationMode='HighQualityBicubic';$g.PixelOffsetMode='HighQuality'
 $g.Clear([System.Drawing.Color]::Transparent)
 $bw=[Math]::Max(1,$n*0.025); $r=$n*0.22
 $rect=New-Object System.Drawing.RectangleF ($bw/2),($bw/2),($n-$bw),($n-$bw)
 $p=New-Object System.Drawing.Drawing2D.GraphicsPath
 $dd=$r*2
 $p.AddArc($rect.X,$rect.Y,$dd,$dd,180,90);$p.AddArc($rect.Right-$dd,$rect.Y,$dd,$dd,270,90)
 $p.AddArc($rect.Right-$dd,$rect.Bottom-$dd,$dd,$dd,0,90);$p.AddArc($rect.X,$rect.Bottom-$dd,$dd,$dd,90,90);$p.CloseFigure()
 $g.FillPath([System.Drawing.Brushes]::White,$p)
 $pen=New-Object System.Drawing.Pen ([System.Drawing.ColorTranslator]::FromHtml('#CBD5E1')),$bw
 $g.DrawPath($pen,$p)
 $g.SetClip($p)
 $ls=$n*0.76;$lo=$n*0.06
 $ar=780/752; $w=$ls; $h=$ls/$ar
 $g.DrawImage($logo,[single]$lo,[single]($lo+($ls-$h)/2),[single]$w,[single]$h)
 $g.ResetClip()
 $bs=$n*0.40;$bx=$n-$bs-$n*0.02;$by=$n-$bs-$n*0.02
 $g.FillEllipse([System.Drawing.Brushes]::White,[single]($bx-$n*0.02),[single]($by-$n*0.02),[single]($bs+$n*0.04),[single]($bs+$n*0.04))
 $green=New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#10B981'))
 $g.FillEllipse($green,[single]$bx,[single]$by,[single]$bs,[single]$bs)
 $cx=$bx+$bs*0.53;$cy=$by+$bs/2;$t=$bs*0.26
 $pts=@((New-Object System.Drawing.PointF ([single]($cx-$t*0.7)),([single]($cy-$t))),(New-Object System.Drawing.PointF ([single]($cx-$t*0.7)),([single]($cy+$t))),(New-Object System.Drawing.PointF ([single]($cx+$t*1.1)),([single]$cy)))
 $g.FillPolygon([System.Drawing.Brushes]::White,[System.Drawing.PointF[]]$pts)
 $g.Dispose();return $b
}
$sizes=16,24,32,48,64,128,256
$imgs=@()
foreach($s in $sizes){
 $bm=Render $s
 $ms=New-Object System.IO.MemoryStream
 if($s -eq 256){$bm.Save($ms,[System.Drawing.Imaging.ImageFormat]::Png)}
 else{
  $bw=New-Object System.IO.BinaryWriter $ms
  $bw.Write([int]40);$bw.Write([int]$s);$bw.Write([int]($s*2));$bw.Write([int16]1);$bw.Write([int16]32);$bw.Write([int]0);$bw.Write([int]($s*$s*4));$bw.Write([int]0);$bw.Write([int]0);$bw.Write([int]0);$bw.Write([int]0)
  for($y=$s-1;$y -ge 0;$y--){for($x=0;$x -lt $s;$x++){$c=$bm.GetPixel($x,$y);$bw.Write([byte]$c.B);$bw.Write([byte]$c.G);$bw.Write([byte]$c.R);$bw.Write([byte]$c.A)}}
  $mrow=[int]([Math]::Ceiling($s/32)*4)
  $bw.Write((New-Object byte[] ($mrow*$s)))
  $bw.Flush()
 }
 $imgs+=,@($s,$ms.ToArray())
 if($s -eq 256){$bm.Save("$d\_DEPENDENCIAS\Icone\AppIcon_256.png")}
}
$out=New-Object System.IO.MemoryStream;$w=New-Object System.IO.BinaryWriter $out
$w.Write([int16]0);$w.Write([int16]1);$w.Write([int16]$imgs.Count)
$off=6+16*$imgs.Count
foreach($i in $imgs){$s=$i[0];$bytes=$i[1]
 $w.Write([byte]($s%256));$w.Write([byte]($s%256));$w.Write([byte]0);$w.Write([byte]0);$w.Write([int16]1);$w.Write([int16]32);$w.Write([int]$bytes.Length);$w.Write([int]$off);$off+=$bytes.Length}
foreach($i in $imgs){$w.Write([byte[]]$i[1])}
$w.Flush();[IO.File]::WriteAllBytes("$d\_DEPENDENCIAS\Icone\AppIcon.ico",$out.ToArray())
