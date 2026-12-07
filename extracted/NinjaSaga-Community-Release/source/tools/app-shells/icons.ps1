# Makes the app shells' icons from the website's app icons (server/public/img/app):
#   android/res/mipmap-*/ic_launcher.png (48..192 px), the adaptive icon's foreground
#   (mipmap-xxxhdpi/ic_launcher_fg.png, 432 px from the maskable icon) and windows/app.ico
#   (16, 24, 32, 48, 64, 256 px, PNG entries). Run again when the website's icon changes.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $here '..\..\server\public\img\app'

function Save-Resized([string]$from, [int]$size, [string]$to) {
    $img = [System.Drawing.Image]::FromFile((Resolve-Path $from))
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.DrawImage($img, 0, 0, $size, $size)
    New-Item -ItemType Directory -Force (Split-Path -Parent $to) | Out-Null
    $bmp.Save($to, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}

$res = Join-Path $here 'android\res'
foreach ($d in @(@('mdpi', 48), @('hdpi', 72), @('xhdpi', 96), @('xxhdpi', 144), @('xxxhdpi', 192))) {
    Save-Resized (Join-Path $src 'icon-512.png') $d[1] (Join-Path $res "mipmap-$($d[0])\ic_launcher.png")
}
Save-Resized (Join-Path $src 'icon-maskable-512.png') 432 (Join-Path $res 'mipmap-xxxhdpi\ic_launcher_fg.png')

# windows/app.ico: an icon directory with PNG images (Windows Vista and later read them)
$sizes = 16, 24, 32, 48, 64, 256
$pngs = foreach ($s in $sizes) {
    $tmp = [IO.Path]::GetTempFileName()
    Save-Resized (Join-Path $src 'icon-512.png') $s $tmp
    $bytes = [IO.File]::ReadAllBytes($tmp); Remove-Item $tmp
    , $bytes
}
$ms = New-Object IO.MemoryStream
$w = New-Object IO.BinaryWriter $ms
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $s = $sizes[$i]
    $w.Write([byte]($s % 256)); $w.Write([byte]($s % 256)); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$pngs[$i].Length); $w.Write([uint32]$offset)
    $offset += $pngs[$i].Length
}
foreach ($p in $pngs) { $w.Write($p) }
$w.Flush()
New-Item -ItemType Directory -Force (Join-Path $here 'windows') | Out-Null
[IO.File]::WriteAllBytes((Join-Path $here 'windows\app.ico'), $ms.ToArray())
Write-Host "icons made: android/res mipmaps + adaptive foreground, windows/app.ico ($($sizes -join ', ') px)"
