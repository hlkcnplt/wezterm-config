# Builds glass.png: the desktop wallpaper, heavily blurred with a fine grain.
# Run again after changing the wallpaper:  powershell -File ~\.config\wezterm\shell\make-glass.ps1
param([string]$Image)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class Glass {
  static Bitmap Scale(Image s, Rectangle src, int w, int h) {
    var b = new Bitmap(w, h, PixelFormat.Format24bppRgb);
    using (var g = Graphics.FromImage(b)) using (var a = new ImageAttributes()) {
      a.SetWrapMode(WrapMode.TileFlipXY); g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = PixelOffsetMode.HighQuality;
      g.DrawImage(s, new Rectangle(0, 0, w, h), src.X, src.Y, src.Width, src.Height, GraphicsUnit.Pixel, a);
    }
    return b;
  }
  public static void Make(string input, string output) {
    using (var img = Image.FromFile(input)) {
      int w = img.Width, h = img.Height;
      var crop = w * 9 > h * 16 ? new Rectangle((w - h * 16 / 9) / 2, 0, h * 16 / 9, h) : new Rectangle(0, (h - w * 9 / 16) / 2, w, w * 9 / 16);
      Bitmap b = Scale(img, crop, 480, 270);
      foreach (int n in new[] { 120, 32, 16, 32, 64, 128, 256, 640, 1920 }) { var c = Scale(b, new Rectangle(0, 0, b.Width, b.Height), n, n * 9 / 16); b.Dispose(); b = c; }
      var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadWrite, PixelFormat.Format24bppRgb);
      var p = new byte[d.Stride * d.Height]; Marshal.Copy(d.Scan0, p, 0, p.Length); var r = new Random(1);
      for (int y = 0; y < d.Height; y++) for (int x = 0; x < d.Width; x++) { int k = r.Next(-5, 6), i = y * d.Stride + x * 3; for (int c = 0; c < 3; c++) p[i + c] = (byte)Math.Max(0, Math.Min(255, p[i + c] + k)); }
      Marshal.Copy(p, 0, d.Scan0, p.Length); b.UnlockBits(d); b.Save(output, ImageFormat.Png); b.Dispose();
    }
  }
}
"@
if (-not $Image) {
    $Image = (Get-ItemProperty 'HKCU:\Control Panel\Desktop').WallPaper
    if (-not $Image -or -not (Test-Path -LiteralPath $Image)) { $Image = "$env:APPDATA\Microsoft\Windows\Themes\TranscodedWallpaper" }
}
$out = Join-Path (Split-Path $PSScriptRoot) 'glass.png'
[Glass]::Make((Resolve-Path -LiteralPath $Image).ProviderPath, $out)
"$Image -> $out"
