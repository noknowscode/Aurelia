<#
.SYNOPSIS
    Generates the stand-in image assets the Aurelia parity build needs.

.DESCRIPTION
    The target design uses photographic avatars and five platform brand marks. Neither ships
    in this repo, so this script generates substitutes:

      Assets/Generated/avatar-*.png    128x128 circular silhouette on a per-person tint.
                                       Honest stand-in for a photo - at 25-30px the design's
                                       photos read as "dark head shape on light ground", which
                                       is what these reproduce.

      Assets/Generated/platform-*.png  128x128 glyph only, transparent background. The tinted
                                       rounded-square tile behind each one is drawn in XAML so
                                       the fill and corner radius stay under token control.

    Idempotent - safe to re-run. Everything is drawn, nothing is downloaded.
#>
[CmdletBinding()]
param(
    [string] $OutDir = (Join-Path $PSScriptRoot '..\Aurelia\Assets\Generated')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutDir = (Resolve-Path $OutDir).Path

function New-Canvas([int] $size) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    ,@($bmp, $g)
}

function Save-Canvas($bmp, $g, [string] $name) {
    $g.Dispose()
    $path = Join-Path $OutDir $name
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    "  {0,-26} {1,6} bytes" -f $name, (Get-Item $path).Length
}

function RoundedPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x,          $y,          $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y,          $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d,   0, 90)
    $p.AddArc($x,          $y + $h - $d, $d, $d,  90, 90)
    $p.CloseFigure()
    $p
}

# ---------------------------------------------------------------- avatars ----
# Circle, soft vertical tint, dark head + shoulders. Distinct hue per person so the
# five Team Activity rows are individually recognisable, as they are in the design.
$people = @(
    @{ name = 'sarah'; top = '#E8DCEF'; bottom = '#CDBBDD'; fig = '#5C5468' }
    @{ name = 'mike';  top = '#D9E2EF'; bottom = '#B9C7DA'; fig = '#4E5766' }
    @{ name = 'jenny'; top = '#F0DEE0'; bottom = '#DCC0C4'; fig = '#65545A' }
    @{ name = 'alex';  top = '#DCE8E2'; bottom = '#BCCFC6'; fig = '#4F5C56' }
    @{ name = 'you';   top = '#E4E1F2'; bottom = '#C4BEE2'; fig = '#54506B' }
    @{ name = 'user';  top = '#DFE4EE'; bottom = '#BEC7D6'; fig = '#4B525E' }
)

Write-Host 'avatars:' -ForegroundColor Cyan
foreach ($p in $people) {
    $S = 128
    $c = New-Canvas $S; $bmp = $c[0]; $g = $c[1]

    $clip = New-Object System.Drawing.Drawing2D.GraphicsPath
    $clip.AddEllipse(0, 0, $S, $S)
    $g.SetClip($clip)

    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.Point(0, 0)),
        (New-Object System.Drawing.Point(0, $S)),
        [System.Drawing.ColorTranslator]::FromHtml($p.top),
        [System.Drawing.ColorTranslator]::FromHtml($p.bottom))
    $g.FillRectangle($grad, 0, 0, $S, $S)
    $grad.Dispose()

    $fig = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($p.fig))
    # shoulders: a wide ellipse pushed below the bottom edge, clipped by the circle
    $g.FillEllipse($fig, ($S * 0.14), ($S * 0.60), ($S * 0.72), ($S * 0.66))
    # head
    $g.FillEllipse($fig, ($S * 0.315), ($S * 0.20), ($S * 0.37), ($S * 0.37))
    $fig.Dispose()
    $clip.Dispose()

    Save-Canvas $bmp $g ("avatar-{0}.png" -f $p.name)
}

# -------------------------------------------------------------- platforms ----
Write-Host 'platform glyphs:' -ForegroundColor Cyan
$S = 128

# WebAssembly - purple rounded square, white "WA"
$c = New-Canvas $S; $bmp = $c[0]; $g = $c[1]
$b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#654FF0'))
$rp = RoundedPath 8 8 112 112 26
$g.FillPath($b, $rp); $rp.Dispose(); $b.Dispose()
$f  = New-Object System.Drawing.Font('Arial', 34, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$w  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
$g.DrawString('WA', $f, $w, (New-Object System.Drawing.RectangleF(8, 14, 112, 112)), $sf)
$f.Dispose(); $w.Dispose()
Save-Canvas $bmp $g 'platform-wasm.png'

# Windows - four panes
$c = New-Canvas $S; $bmp = $c[0]; $g = $c[1]
$b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#3BA0EA'))
$g.FillRectangle($b, 16, 16, 44, 44)
$g.FillRectangle($b, 68, 16, 44, 44)
$g.FillRectangle($b, 16, 68, 44, 44)
$g.FillRectangle($b, 68, 68, 44, 44)
$b.Dispose()
Save-Canvas $bmp $g 'platform-windows.png'

# Android - dome head, two antennae, two eyes
$c = New-Canvas $S; $bmp = $c[0]; $g = $c[1]
$green = [System.Drawing.ColorTranslator]::FromHtml('#5DC466')
$b = New-Object System.Drawing.SolidBrush($green)
$pen = New-Object System.Drawing.Pen($green, 9)
$pen.StartCap = 'Round'; $pen.EndCap = 'Round'
$g.DrawLine($pen, 36, 30, 46, 46)
$g.DrawLine($pen, 92, 30, 82, 46)
$pen.Dispose()
$dome = RoundedPath 22 44 84 62 30
$g.FillPath($b, $dome); $dome.Dispose()
$g.FillRectangle($b, 22, 84, 84, 22)
$b.Dispose()
$wb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$g.FillEllipse($wb, 44, 62, 10, 10)
$g.FillEllipse($wb, 74, 62, 10, 10)
$wb.Dispose()
Save-Canvas $bmp $g 'platform-android.png'

# iOS - apple silhouette: two lobes merged, a top notch, a bite on the right, a leaf.
# FillMode MUST be Winding: the default Alternate XORs the overlapping lobes and splits
# the apple into two separate blobs.
$c = New-Canvas $S; $bmp = $c[0]; $g = $c[1]
$blk = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#101014'))
$body = New-Object System.Drawing.Drawing2D.GraphicsPath
$body.FillMode = [System.Drawing.Drawing2D.FillMode]::Winding
$body.AddEllipse(22, 42, 50, 70)
$body.AddEllipse(50, 42, 50, 70)
$g.FillPath($blk, $body); $body.Dispose()

# cut the top notch and the bite in one alpha-clearing pass
$cut = New-Object System.Drawing.Drawing2D.GraphicsPath
$cut.FillMode = [System.Drawing.Drawing2D.FillMode]::Winding
$cut.AddEllipse(52, 30, 18, 16)    # dip between the lobes
$cut.AddEllipse(92, 54, 30, 30)    # bite out of the right edge
$clear = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Transparent)
$g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
$g.FillPath($clear, $cut)
$g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceOver
$cut.Dispose(); $clear.Dispose()

# leaf, angled off the top-right of the notch
$leaf = New-Object System.Drawing.Drawing2D.GraphicsPath
$leaf.AddEllipse(-13, -9, 26, 18)
$m = New-Object System.Drawing.Drawing2D.Matrix
$m.Translate(74, 30); $m.Rotate(-35)
$leaf.Transform($m); $m.Dispose()
$g.FillPath($blk, $leaf); $leaf.Dispose()
$blk.Dispose()
Save-Canvas $bmp $g 'platform-ios.png'

# macOS - dark rounded square with a soft highlight
$c = New-Canvas $S; $bmp = $c[0]; $g = $c[1]
$rp = RoundedPath 16 16 96 96 30
$grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Point(16, 16)),
    (New-Object System.Drawing.Point(112, 112)),
    [System.Drawing.ColorTranslator]::FromHtml('#4A4A52'),
    [System.Drawing.ColorTranslator]::FromHtml('#17171C'))
$g.FillPath($grad, $rp); $grad.Dispose(); $rp.Dispose()
$hi = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(38, 255, 255, 255))
$g.FillEllipse($hi, 30, 26, 54, 34)
$hi.Dispose()
Save-Canvas $bmp $g 'platform-macos.png'

Write-Host ''
Write-Host ("Generated into {0}" -f $OutDir) -ForegroundColor Green
