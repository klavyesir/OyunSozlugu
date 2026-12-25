using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Forms;

public static class ScreenTools
{
    private static readonly Regex NonWord = new Regex(@"[^\p{L}\p{N}]+");

    [DllImport("user32.dll")]
    private static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")]
    private static extern bool SetProcessDpiAwarenessContext(IntPtr context);
    [DllImport("dwmapi.dll")]
    private static extern int DwmFlush();

    public static void EnableDpi()
    {
        try { if (SetProcessDpiAwarenessContext(new IntPtr(-4))) return; }
        catch (EntryPointNotFoundException) { }
        SetProcessDPIAware();
    }

    public static void FlushDesktop() { DwmFlush(); }

    [DllImport("user32.dll")]
    private static extern short GetAsyncKeyState(int key);

    public static bool LeftMouseDown() { return GetAsyncKeyState(1) < 0; }

    [StructLayout(LayoutKind.Sequential)]
    private struct CursorState { public int Size, Flags; public IntPtr Cursor; public Point Position; }
    [StructLayout(LayoutKind.Sequential)]
    private struct NativeRect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")]
    private static extern bool GetCursorInfo(ref CursorState info);
    [DllImport("user32.dll")]
    private static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")]
    private static extern bool GetClientRect(IntPtr hwnd, out NativeRect rect);
    [DllImport("user32.dll")]
    private static extern bool ClientToScreen(IntPtr hwnd, ref Point point);

    public static bool CursorVisible()
    {
        CursorState info = new CursorState { Size = Marshal.SizeOf(typeof(CursorState)) };
        return !GetCursorInfo(ref info) || (info.Flags & 1) != 0;
    }
    public static IntPtr ForegroundWindow() { return GetForegroundWindow(); }
    [DllImport("user32.dll")]
    private static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint pid);
    public static string ForegroundProcess()
    {
        uint pid;
        GetWindowThreadProcessId(GetForegroundWindow(), out pid);
        try { using(var p = System.Diagnostics.Process.GetProcessById((int)pid)) return p.ProcessName; }
        catch { return ""; }
    }
    public static Rectangle ForegroundArea(IntPtr hwnd)
    {
        NativeRect rect;
        Point origin = Point.Empty;
        Rectangle screen = Screen.FromHandle(hwnd).Bounds;
        if (hwnd != IntPtr.Zero && GetClientRect(hwnd, out rect) && ClientToScreen(hwnd, ref origin))
        {
            Rectangle client = Rectangle.Intersect(screen, new Rectangle(origin.X, origin.Y, rect.Right - rect.Left, rect.Bottom - rect.Top));
            if (client.Width >= 100 && client.Height >= 100) return client;
        }
        return screen;
    }
    public static Point ScanAnchor(Rectangle area, string mode)
    {
        double x = mode == "Right" ? .80 : .50;
        double y = mode == "Subtitle" ? .82 : .50;
        return new Point(area.Left + (int)(area.Width*x), area.Top + (int)(area.Height*y));
    }

    public static bool SameFrame(byte[] a, byte[] b)
    {
        if (b == null || a.Length != b.Length) return false;
        for (int i=0; i<a.Length; ++i) if (a[i]!=b[i]) return false;
        return true;
    }
    public static byte[] CopyPixels(Bitmap bitmap)
    {
        var data = bitmap.LockBits(new Rectangle(Point.Empty, bitmap.Size),
            ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        try
        {
            int stride = bitmap.Width * 4;
            var pixels = new byte[stride * bitmap.Height];
            if (data.Stride == stride)
                Marshal.Copy(data.Scan0, pixels, 0, pixels.Length);
            else
                for (int y = 0; y < bitmap.Height; y++)
                    Marshal.Copy(IntPtr.Add(data.Scan0, y * data.Stride), pixels, y * stride, stride);
            return pixels;
        }
        finally { bitmap.UnlockBits(data); }
    }

    public static string Normalize(string text)
    {
        if (String.IsNullOrWhiteSpace(text)) return "";
        var normalized = new StringBuilder();
        foreach (char character in text.Normalize(NormalizationForm.FormD))
        {
            if (CharUnicodeInfo.GetUnicodeCategory(character) != UnicodeCategory.NonSpacingMark)
                normalized.Append(Char.ToLowerInvariant(character));
        }
        return NonWord.Replace(normalized.ToString().Replace("’", "").Replace("'", ""), " ").Trim();
    }

    public static double Distance(Rectangle box, Point point)
    {
        int x = Math.Max(0, Math.Max(box.Left - point.X, point.X - box.Right + 1));
        int y = Math.Max(0, Math.Max(box.Top - point.Y, point.Y - box.Bottom + 1));
        return Math.Sqrt((double)x * x + (double)y * y);
    }
}

public sealed class GlobalShortcut : NativeWindow, IDisposable
{
    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool RegisterHotKey(IntPtr handle, int id, uint modifiers, uint key);
    [DllImport("user32.dll")]
    private static extern bool UnregisterHotKey(IntPtr handle, int id);

    [DllImport("user32.dll")]
    private static extern short GetAsyncKeyState(int keyCode);
    private readonly Timer fallback = new Timer { Interval = 30 };
    private bool usingFallback;
    private bool wasPressed;
    public bool UsingFallback { get { return usingFallback; } }
    private int activeId;
    private int modifiers;
    private int key;
    public event EventHandler Pressed; public int LastError { get; private set; }

    public GlobalShortcut()
    {
        CreateHandle(new CreateParams { Parent = new IntPtr(-3) }); fallback.Tick += PollShortcut;
    }

    public bool Bind(int newModifiers, int newKey)
    {
        if ((activeId != 0 || usingFallback) && modifiers == newModifiers && key == newKey) return true;
        int candidate = activeId == 1 ? 2 : 1;
        if (!RegisterHotKey(Handle, candidate, (uint)newModifiers | 0x4000, (uint)newKey))
        {
            LastError = Marshal.GetLastWin32Error();
            if (LastError != 5) return false;
            if (activeId != 0) { UnregisterHotKey(Handle, activeId); activeId = 0; }
            modifiers = newModifiers;
            key = newKey;
            wasPressed = true;
            usingFallback = true;
            fallback.Start();
            return true;
        }
        fallback.Stop();
        usingFallback = false;
        if (activeId != 0) UnregisterHotKey(Handle, activeId);
        activeId = candidate;
        modifiers = newModifiers;
        key = newKey;
        return true;
    }

    private void PollShortcut(object sender, EventArgs args)
    {
        bool down = GetAsyncKeyState(key) < 0 &&
            ((GetAsyncKeyState(18) < 0) == ((modifiers & 1) != 0)) &&
            ((GetAsyncKeyState(17) < 0) == ((modifiers & 2) != 0)) &&
            ((GetAsyncKeyState(16) < 0) == ((modifiers & 4) != 0));
        bool trigger = down && !wasPressed;
        wasPressed = down;
        var callback = Pressed;
        if (trigger && callback != null) callback(this, EventArgs.Empty);
    }

    protected override void WndProc(ref Message message)
    {
        if (message.Msg == 0x312 && message.WParam.ToInt32() == activeId)
        {
            var callback = Pressed;
            if (callback != null) callback(this, EventArgs.Empty);
        }
        base.WndProc(ref message);
    }

    public void Dispose()
    {
        if (activeId != 0) UnregisterHotKey(Handle, activeId);
        fallback.Dispose();
        DestroyHandle();
    }
}

public sealed class OverlayStyle
{
    public string Family = "Segoe UI";
    public bool UseGameFont;
    public float Size = 17;
    public float UserScale = 1;
    public FontStyle Weight = FontStyle.Bold;
    public Color Foreground = Color.FromArgb(255, 240, 190);
    public Color Background = Color.FromArgb(20, 27, 36);
}

public static class GameTypeface
{
    private static readonly PrivateFontCollection Collection = new PrivateFontCollection();
    private static readonly List<IntPtr> Buffers = new List<IntPtr>();
    private static FontFamily family;

    [DllImport("gdi32.dll")]
    private static extern IntPtr AddFontMemResourceEx(IntPtr data, uint length, IntPtr reserved, out uint count);

    public static bool TryLoad(string assetPath)
    {
        if (family != null) return true;
        if (!File.Exists(assetPath)) return false;
        try
        {
            var file = new FileInfo(assetPath);
            if (file.Length > 96 * 1024 * 1024) return false;
            byte[] bytes = File.ReadAllBytes(assetPath);
            var loaded = new HashSet<string>(StringComparer.Ordinal);
            for (int start = 0; start <= bytes.Length - 2048 && loaded.Count < 4; start++)
            {
                if (bytes[start] != 0 || bytes[start+1] != 1 || bytes[start+2] != 0 || bytes[start+3] != 0) continue;
                int tables = U16(bytes, start+4);
                int searchRange = U16(bytes, start+6);
                if (tables < 8 || tables > 32 || (searchRange != 128 && searchRange != 256 && searchRange != 512)) continue;

                int length;
                string name = ReadPostScriptName(bytes, start, tables, out length);
                if (name != "AveriaSerifLibre-Regular" && name != "AveriaSerifLibre-Bold" &&
                    name != "AveriaSerifLibre-Italic" && name != "AveriaSerifLibre-BoldItalic") continue;
                if (!loaded.Add(name)) continue;
                IntPtr buffer = Marshal.AllocHGlobal(length);
                Marshal.Copy(bytes, start, buffer, length);
                try
                {
                    Collection.AddMemoryFont(buffer, length);
                    uint count;
                    AddFontMemResourceEx(buffer, (uint)length, IntPtr.Zero, out count);
                    Buffers.Add(buffer);
                }
                catch
                {
                    Marshal.FreeHGlobal(buffer);
                    throw;
                }
                start += length - 1;
            }
            foreach (FontFamily candidate in Collection.Families)
            {
                if (candidate.Name == "Averia Serif Libre") family = candidate;
                else candidate.Dispose();
            }
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
        catch (ArgumentException) { }
        return family != null;
    }

    public static Task<string[]> DiscoverAsync(string folder)
    {
        return Task.Run(() =>
        {
            var names = new SortedSet<string>(StringComparer.OrdinalIgnoreCase);
            var remaining = new Queue<KeyValuePair<string, int>>();
            remaining.Enqueue(new KeyValuePair<string, int>(folder, 0));
            int filesExamined = 0;
            int assetFiles = 0;
            while (remaining.Count > 0 && filesExamined < 4000 && names.Count < 80)
            {
                var entry = remaining.Dequeue();
                try
                {
                    foreach (string path in Directory.EnumerateFiles(entry.Key))
                    {
                        if (++filesExamined > 4000 || names.Count >= 80) break;
                        string extension = Path.GetExtension(path);
                        string name = Path.GetFileName(path);
                        bool fontFile = extension.Equals(".ttf", StringComparison.OrdinalIgnoreCase) ||
                            extension.Equals(".otf", StringComparison.OrdinalIgnoreCase);
                        bool assetFile = assetFiles < 4 && entry.Key.EndsWith("_Data", StringComparison.OrdinalIgnoreCase) &&
                            (name.Equals("resources.assets", StringComparison.OrdinalIgnoreCase) ||
                             name.Equals("sharedassets0.assets", StringComparison.OrdinalIgnoreCase));
                        if (!fontFile && !assetFile) continue;
                        long length = new FileInfo(path).Length;
                        if (length < 2048 || length > (assetFile ? 64 : 4)*1024*1024) continue;
                        if (assetFile) assetFiles++;
                        AddFontNames(File.ReadAllBytes(path), names);
                    }
                    if (entry.Value < 4)
                        foreach (string subdir in Directory.EnumerateDirectories(entry.Key))
                            if ((File.GetAttributes(subdir) & FileAttributes.ReparsePoint) == 0)
                                remaining.Enqueue(new KeyValuePair<string, int>(subdir, entry.Value+1));
                }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
            }
            var result = new string[names.Count];
            names.CopyTo(result);
            return result;
        });
    }

    private static void AddFontNames(byte[] bytes, ISet<string> names)
    {
        for (int start = 0; start <= bytes.Length - 2048; start++)
        {
            uint signature = U32(bytes,start);
            if (signature != 0x00010000 && signature != 0x4f54544f) continue;
            int tables = U16(bytes,start+4);
            int searchRange = U16(bytes,start+6);
            if (tables < 8 || tables > 32 || (searchRange != 128 && searchRange != 256 && searchRange != 512)) continue;
            int length;
            string name = ReadPostScriptName(bytes,start,tables,out length);
            if (String.IsNullOrWhiteSpace(name)) continue;
            names.Add(name);
            start += length - 1;
        }
    }

    // Match the proportions of an actual OCR line rather than the selected game's glossary.
    private static readonly Dictionary<string,OverlayStyle> fontMeasurements = new Dictionary<string,OverlayStyle>(StringComparer.Ordinal);
    private static OverlayStyle CopyMeasurement(OverlayStyle source)
    {
        return new OverlayStyle { Size=source.Size, Weight=source.Weight, Family=source.Family, UseGameFont=source.UseGameFont };
    }
    public static OverlayStyle Estimate(string text, int width, int height, string game, bool gameFontReady)
    {
        string key=game+"\0"+gameFontReady+"\0"+width+"\0"+height+"\0"+text;
        OverlayStyle cached;
        if (fontMeasurements.TryGetValue(key,out cached)) return CopyMeasurement(cached);
        OverlayStyle result=EstimateUncached(text,width,height,game,gameFontReady);
        if (fontMeasurements.Count>=800) fontMeasurements.Clear();
        fontMeasurements[key]=CopyMeasurement(result);
        return result;
    }
    private static OverlayStyle EstimateUncached(string text, int width, int height, string game, bool gameFontReady)
    {
        var result = new OverlayStyle();
        result.Size = Math.Max(9, Math.Min(96, height * 1.15f));
        result.Weight = FontStyle.Regular;
        if (game == "Esoteric Ebb") { result.Family = "Georgia"; result.UseGameFont = gameFontReady; result.Weight = FontStyle.Bold; }
        else if (game == "Baldur's Gate 3") { result.Family = "Georgia"; result.Weight = FontStyle.Bold; }
        else if (game == "Car Flipper") result.Family = "Bahnschrift";
        if (String.IsNullOrWhiteSpace(text) || width < 5 || height < 5 || result.UseGameFont) return result;
        if (text.Length > 120) return result;
        string[] candidates = game == "Baldur's Gate 3" || game == "Esoteric Ebb"
            ? new [] { "Georgia" }
            : game == "Car Flipper"
                ? new [] { "Bahnschrift", "Bahnschrift SemiCondensed", "Bahnschrift Condensed", "Segoe UI", "Arial Narrow" }
                : new [] { "Segoe UI", "Arial", "Arial Narrow", "Tahoma", "Bahnschrift" };
        double best = Double.MaxValue;
        bool heading = height >= 30 || (Regex.IsMatch(text, @"\p{Lu}") && !Regex.IsMatch(text, @"\p{Ll}"));
        foreach (string name in candidates)
        {
            try {
                using (var f = new FontFamily(name))
                foreach (FontStyle weight in new [] { FontStyle.Regular, FontStyle.Bold })
                {
                    if (!f.IsStyleAvailable(weight)) continue;
                    using (var path = new System.Drawing.Drawing2D.GraphicsPath())
                    {
                        path.AddString(text, f, (int)weight, 100, PointF.Empty, StringFormat.GenericTypographic);
                        RectangleF ink = path.GetBounds();
                        if (ink.Width <= 1 || ink.Height <= 1) continue;
                        double score = Math.Abs(Math.Log((ink.Width / ink.Height) / ((double)width / height)));
                        if ((weight == FontStyle.Bold) != heading) score += 0.06;
                        if (name != candidates[0]) score += 0.025;
                        if (score >= best) continue;
                        best = score; result.Family = name; result.Weight = weight;
                        result.Size = Math.Max(9, Math.Min(96, height * 100f / ink.Height));
                    }
                }
            } catch (ArgumentException) { }
        }
        return result;
    }

    public static Font Create(OverlayStyle style, float size)
    {
        if (style.UseGameFont && family != null && family.IsStyleAvailable(style.Weight))
            return new Font(family, size, style.Weight, GraphicsUnit.Pixel);
        try { return new Font(style.Family, size, style.Weight, GraphicsUnit.Pixel); }
        catch (ArgumentException) { return new Font("Segoe UI", size, FontStyle.Regular, GraphicsUnit.Pixel); }
    }

    private static int U16(byte[] bytes, int p) { return (bytes[p] << 8) | bytes[p+1]; }
    private static uint U32(byte[] bytes, int p) { return ((uint)U16(bytes, p) << 16) | (uint)U16(bytes, p+2); }

    private static string ReadPostScriptName(byte[] bytes, int start, int tables, out int length)
    {
        length = 0;
        int names = 0, namesLength = 0;
        for (int i = 0; i < tables; i++)
        {
            int p = start + 12 + i*16;
            uint position = U32(bytes,p+8);
            uint size = U32(bytes,p+12);
            if (position > 1024*1024 || size > 1024*1024) return null;
            length = Math.Max(length, (int)(position + ((size+3) & ~3u)));
            if (U32(bytes,p) == 0x6e616d65)
            {
                names = start + (int)position;
                namesLength = (int)size;
            }
        }
        if (namesLength < 6 || length < 2048 || length > bytes.Length - start) return null;
        int count = U16(bytes,names+2);
        int strings = names + U16(bytes,names+4);
        if (count*12+6 > namesLength || strings > names+namesLength) return null;
        for (int i = 0; i < count; i++)
        {
            int p = names+6+i*12;
            if (U16(bytes,p) != 3 || U16(bytes,p+6) != 6) continue;
            int size = U16(bytes,p+8);
            int offset = strings+U16(bytes,p+10);
            if (size <= 0 || size > 120 || offset+size > names+namesLength) continue;
            return Encoding.BigEndianUnicode.GetString(bytes,offset,size);
        }
        return null;
    }
}

public sealed class GamePalette
{
    public Color Foreground { get; private set; }
    public Color Background { get; private set; }

    public static GamePalette Sample(Bitmap image, Rectangle text)
    {
        Rectangle area = Rectangle.Intersect(new Rectangle(Point.Empty, image.Size), Rectangle.Inflate(text, 3, 3));
        var counts = new Dictionary<int, int>();
        var colors = new Dictionary<int, Color>();
        int step = Math.Max(1, area.Width / 200);
        int backgroundKey = 0;
        int backgroundCount = 0;
        if (area.Width < 1 || area.Height < 1) return null;
        BitmapData data = image.LockBits(area, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        try {
        byte[] row = new byte[area.Width*4];
        for (int y = 0; y < area.Height; y += step)
        {
            Marshal.Copy(IntPtr.Add(data.Scan0, y*data.Stride),row,0,row.Length);
            for (int x = 0; x < area.Width; x += step)
            {
                int i=x*4;
                Color pixel=Color.FromArgb(row[i+3],row[i+2],row[i+1],row[i]);
                int key = ((pixel.R >> 4) << 8) | ((pixel.G >> 4) << 4) | (pixel.B >> 4);
                int count;
                counts.TryGetValue(key, out count);
                if (count == 0) colors[key] = pixel;
                counts[key] = ++count;
                if (count > backgroundCount)
                {
                    backgroundKey = key;
                    backgroundCount = count;
                }
            }
        }
        } finally { image.UnlockBits(data); }
        if (counts.Count < 2) return null;

        var result = new GamePalette { Background = colors[backgroundKey] };
        double backgroundLight = Luminance(result.Background);
        double best = 0;
        foreach (var entry in counts)
        {
            Color color = colors[entry.Key];
            double light = Luminance(color);
            double contrast = (Math.Max(light, backgroundLight) + 0.05) /
                              (Math.Min(light, backgroundLight) + 0.05);
            if (contrast < 1.16 || entry.Value < 2) continue;
            int delta = Math.Max(Math.Abs(color.R - result.Background.R),
                Math.Max(Math.Abs(color.G - result.Background.G), Math.Abs(color.B - result.Background.B)));
            if (delta < 26) continue;
            double score = Math.Sqrt(entry.Value) * delta * contrast;
            if (score <= best) continue;
            best = score;
            result.Foreground = color;
        }
        if (result.Foreground.IsEmpty)
            result.Foreground = backgroundLight < 0.18 ? Color.WhiteSmoke : Color.FromArgb(24, 24, 24);
        return result;
    }

    private static double Luminance(Color color)
    {
        return 0.2126 * Channel(color.R) + 0.7152 * Channel(color.G) + 0.0722 * Channel(color.B);
    }

    private static double Channel(byte value)
    {
        double channel = value / 255.0;
        return channel <= 0.04045 ? channel / 12.92 : Math.Pow((channel + 0.055) / 1.055, 2.4);
    }
}

public sealed class InlineOverlay : Form
{
    [DllImport("user32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool SetLayeredWindowAttributes(IntPtr window, uint key, byte alpha, uint flags);

    private string[] coloredText;
    private Color[] textColors;
    private Font captionFont = new Font("Segoe UI", 17, FontStyle.Bold, GraphicsUnit.Pixel);
    private const TextFormatFlags CaptionFormat = TextFormatFlags.WordBreak |
        TextFormatFlags.TextBoxControl | TextFormatFlags.NoPrefix;
    private string caption = "";
    private int captionPadding = 8;
    private readonly List<OverlayRow> rows = new List<OverlayRow>();

    private sealed class OverlayRow
    {
        public string Text;
        public Font Font;
        public Rectangle Area;
        public Color Color;
        public Color Background;
        public Rectangle BackgroundArea;
        public TextFormatFlags Flags = CaptionFormat;
    }
    public float[] RenderedSizes { get { return rows.Count > 0 ? rows.ConvertAll(r=>r.Font.Size).ToArray() : new [] { captionFont.Size }; } }
    private TextFormatFlags captionFlags = CaptionFormat;
    private const TextFormatFlags FittedFormat = TextFormatFlags.NoPadding | TextFormatFlags.WordBreak | TextFormatFlags.NoPrefix;
    private static readonly Dictionary<string,float> fittedSizes = new Dictionary<string,float>(StringComparer.Ordinal);
    private static bool Fits(OverlayStyle style, float size, string text, Size area, TextFormatFlags flags)
    {
        using (Font font=GameTypeface.Create(style,size))
        {
            Size measured=TextRenderer.MeasureText(text,font,area,flags);
            return measured.Width<=area.Width && measured.Height<=area.Height;
        }
    }
    private static Font FitFont(OverlayStyle style, string text, Size area, TextFormatFlags flags)
    {
        float requested=Math.Max(5, style.Size);
        string key=style.Family+"\0"+style.Weight+"\0"+style.UseGameFont+"\0"+requested.ToString("R",CultureInfo.InvariantCulture)+"\0"+area.Width+"\0"+area.Height+"\0"+(int)flags+"\0"+text;
        float size;
        if (!fittedSizes.TryGetValue(key,out size))
        {
            size=requested;
            if (!Fits(style,size,text,area,flags))
            {
                float low=5, high=size;
                for (int i=0;i<7 && high-low>.35f;i++)
                {
                    float mid=(low+high)/2;
                    if(Fits(style,mid,text,area,flags)) low=mid; else high=mid;
                }
                size=low;
            }
            if (fittedSizes.Count>=1200) fittedSizes.Clear();
            fittedSizes[key]=size;
        }
        return GameTypeface.Create(style,size);
    }
    // Fit once in the original source area at 100%, then scale the fitted result.
    private static Font ScaledFit(OverlayStyle style,string text,Size original,Size current,TextFormatFlags flags)
    {
        float scale=Math.Max(.6f,Math.Min(2f,style.UserScale));
        var baseline=new OverlayStyle { Family=style.Family, Weight=style.Weight, UseGameFont=style.UseGameFont, Size=style.Size/scale };
        float baseSize;
        using(Font fitted=FitFont(baseline,text,original,flags)) baseSize=fitted.Size;
        var requested=new OverlayStyle { Family=style.Family, Weight=style.Weight, UseGameFont=style.UseGameFont, Size=baseSize*scale };
        return FitFont(requested,text,current,flags);
    }
    private static Rectangle[] ScaleAnchors(Rectangle[] anchors,Rectangle display,float factor)
    {
        if(factor<=1) return anchors;
        Rectangle union=anchors[0];
        foreach(Rectangle a in anchors) union=Rectangle.Union(union,a);
        factor=Math.Min(factor,Math.Min((float)display.Width/Math.Max(1,union.Width),(float)display.Height/Math.Max(1,union.Height)));
        if(factor<=1) return anchors;
        int left=Math.Max(display.Left,Math.Min(union.Left,display.Right-(int)Math.Ceiling(union.Width*factor)));
        int top=Math.Max(display.Top,Math.Min(union.Top,display.Bottom-(int)Math.Ceiling(union.Height*factor)));
        var result=new Rectangle[anchors.Length];
        for(int i=0;i<anchors.Length;i++)
        {
            Rectangle a=anchors[i];
            result[i]=Rectangle.FromLTRB(left+(int)Math.Floor((a.Left-union.Left)*factor),top+(int)Math.Floor((a.Top-union.Top)*factor),
                left+(int)Math.Ceiling((a.Right-union.Left)*factor),top+(int)Math.Ceiling((a.Bottom-union.Top)*factor));
        }
        return result;
    }
    private void SetClipRegion(Region region)
    {
        Region old = Region;
        Region = region;
        if (old != null) old.Dispose();
    }
    private void ClearRows()
    {
        foreach (OverlayRow row in rows) row.Font.Dispose();
        rows.Clear();
    }

    public InlineOverlay()
    {
        AutoScaleMode = AutoScaleMode.None;
        FormBorderStyle = FormBorderStyle.None;
        StartPosition = FormStartPosition.Manual;
        ShowInTaskbar = false;
        TopMost = true;
        BackColor = Color.FromArgb(20, 27, 36);
        ForeColor = Color.FromArgb(255, 240, 190);
        DoubleBuffered = true;
    }

    protected override bool ShowWithoutActivation { get { return true; } }
    protected override CreateParams CreateParams
    {
        get
        {
            CreateParams parameters = base.CreateParams;
            parameters.ExStyle |= 0x08000000 | 0x00000080 | 0x00000020 | 0x00080000;
            return parameters;
        }
    }
    protected override void OnHandleCreated(EventArgs args)
    {
        base.OnHandleCreated(args);
        SetLayeredWindowAttributes(Handle, 0, 255, 2);
    }

    protected override void WndProc(ref Message message)
    {
        if (message.Msg == 0x84) { message.Result = new IntPtr(-1); return; }
        base.WndProc(ref message);
    }

    public void Place(string text, Rectangle anchor, Rectangle display, bool below = false, OverlayStyle style = null, string[] parts = null, Color[] colors = null)
    {
        ClearRows();
        SetClipRegion(null);
        style = style ?? new OverlayStyle();
        captionFlags = below ? CaptionFormat : FittedFormat;
        Rectangle original=anchor;
        if(!below) anchor=ScaleAnchors(new[]{anchor},display,style.UserScale)[0];
        var nextFont=below ? GameTypeface.Create(style,style.Size) :
            ScaledFit(style,text,new Size(Math.Max(1,original.Width),Math.Max(1,original.Height+2)),new Size(Math.Max(1,anchor.Width),Math.Max(1,anchor.Height+2)),captionFlags);
        var previous = captionFont;
        captionFont = nextFont;
        previous.Dispose();
        caption = text;
        coloredText = parts;
        textColors = colors;
        BackColor = style.Background;
        ForeColor = style.Foreground;

        captionPadding = below ? 8 : 2;
        int horizontalPadding = 2 * captionPadding;
        int widthLimit = below ? Math.Max(620, anchor.Width) : anchor.Width;
        widthLimit = Math.Max(1, Math.Min(widthLimit, display.Width - horizontalPadding));
        Size measured = TextRenderer.MeasureText(text, captionFont,
            new Size(widthLimit, Int32.MaxValue), captionFlags);
        int width = Math.Min(display.Width, Math.Max(anchor.Width + horizontalPadding, measured.Width + horizontalPadding));
        int height = Math.Min(display.Height, below ? Math.Max(anchor.Height + horizontalPadding, measured.Height + horizontalPadding) : anchor.Height+horizontalPadding+2);
        if (!below) width = Math.Min(display.Width, anchor.Width+horizontalPadding);
        int x = Math.Max(display.Left, Math.Min(anchor.Left - (below ? 0 : captionPadding), display.Right - width));
        int y = anchor.Top - captionPadding;
        if (below)
        {
            y = anchor.Bottom + captionPadding;
            if (y + height > display.Bottom && anchor.Top - height - captionPadding >= display.Top)
                y = anchor.Top - height - captionPadding;
        }
        y = Math.Max(display.Top, Math.Min(y, display.Bottom - height));
        Bounds = new Rectangle(x, y, width, height);
        Invalidate();
        Show();
        Update();
    }

    public void PlaceList(string[] text, Rectangle[] anchors, Rectangle display, bool below, OverlayStyle[] styles, bool typography = false)
    {
        if (typography && !below) { PlaceTypography(text, anchors, display, styles); return; }
        ClearRows();
        SetClipRegion(null);
        const int padding = 3;
        Rectangle[] original=anchors;
        if(!below) anchors=ScaleAnchors(anchors,display,styles[0].UserScale);
        Rectangle originalUnion=original[0];
        foreach(Rectangle a in original) originalUnion=Rectangle.Union(originalUnion,a);
        Rectangle source = anchors[0];
        foreach (Rectangle anchor in anchors) source = Rectangle.Union(source, anchor);
        int width = Math.Min(display.Width, Math.Max(below ? 430 : 1, source.Width + padding * 2));
        int x = Math.Max(display.Left, Math.Min(source.Left - padding, display.Right - width));
        int top = source.Top - padding;
        int totalHeight = 0;
        for (int i = 0; i < text.Length; i++)
        {
            OverlayStyle style = styles[i];
            int y = below ? totalHeight : Math.Max(0, anchors[i].Top - source.Top);
            int rowHeight = i+1 < text.Length ? anchors[i+1].Top - anchors[i].Top : anchors[i].Height + 2*padding;
            int indent = Math.Max(padding, anchors[i].Left - x);
            int availableWidth = Math.Max(1, width - indent - padding);
            int originalHeight=i+1<text.Length ? original[i+1].Top-original[i].Top : original[i].Height+2*padding;
            int originalWidth=Math.Max(1,originalUnion.Right-original[i].Left);
            Font font=below ? GameTypeface.Create(style,style.Size) :
                ScaledFit(style,text[i],new Size(originalWidth,Math.Max(1,originalHeight)),new Size(availableWidth,Math.Max(1,rowHeight)),CaptionFormat);
            if(below)
            {
                Size measured=TextRenderer.MeasureText(text[i],font,new Size(availableWidth,Int32.MaxValue),CaptionFormat);
                rowHeight=Math.Max(rowHeight,measured.Height+padding);
            }
            rows.Add(new OverlayRow {
                Text = text[i], Font = font, Area = new Rectangle(indent, y, availableWidth, rowHeight),
                Color = style.Foreground, Background = style.Background
            });
            totalHeight = Math.Max(totalHeight, y + rowHeight);
        }
        BackColor = styles[0].Background;
        ForeColor = styles[0].Foreground;
        totalHeight = Math.Min(display.Height, Math.Max(source.Height + padding, totalHeight));
        if (below)
        {
            top = source.Bottom + 8;
            if (top + totalHeight > display.Bottom && source.Top - totalHeight - 8 >= display.Top)
                top = source.Top - totalHeight - 8;
        }
        top = Math.Max(display.Top, Math.Min(top, display.Bottom - totalHeight));
        Bounds = new Rectangle(x, top, width, totalHeight);
        Invalidate();
        Show();
        Update();
    }

    private void PlaceTypography(string[] text, Rectangle[] anchors, Rectangle display, OverlayStyle[] styles)
    {
        ClearRows();
        SetClipRegion(null);
        Rectangle[] original=anchors;
        anchors=ScaleAnchors(anchors,display,styles[0].UserScale);
        Rectangle source = anchors[0];
        foreach (Rectangle anchor in anchors) source = Rectangle.Union(source, anchor);
        Rectangle outer = Rectangle.Intersect(display, Rectangle.Inflate(source,2,2));
        if (outer.Width < 1 || outer.Height < 1) return;
        var clip = new Region();
        clip.MakeEmpty();
        for (int i=0; i<text.Length; ++i)
        {
            Rectangle ink = Rectangle.Intersect(display, Rectangle.Inflate(anchors[i], 2, 2));
            int nextTop = i+1 < anchors.Length ? anchors[i+1].Top-1 : ink.Bottom;
            if (ink.Bottom>nextTop && nextTop>ink.Top) ink.Height=nextTop-ink.Top;
            ink.Offset(-outer.Left,-outer.Top);
            Rectangle area = Rectangle.Inflate(ink,-1,-1);
            if (area.Width<1 || area.Height<1) continue;
            int originalHeight=original[i].Height+2;
            if(i+1<original.Length) originalHeight=Math.Min(originalHeight,Math.Max(1,original[i+1].Top-original[i].Top-1));
            Font font=ScaledFit(styles[i],text[i],new Size(Math.Max(1,original[i].Width+2),Math.Max(1,originalHeight)),area.Size,FittedFormat);
            rows.Add(new OverlayRow { Text=text[i], Font=font, Area=area, BackgroundArea=ink,
                Color=styles[i].Foreground, Background=styles[i].Background, Flags=FittedFormat });
            clip.Union(ink);
        }
        BackColor=styles[0].Background;
        ForeColor=styles[0].Foreground;
        Bounds=outer;
        SetClipRegion(clip);
        Invalidate();
        Show();
        Update();
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        if (rows.Count > 0)
        {
            foreach (OverlayRow row in rows)
            {
                using (var brush = new SolidBrush(row.Background))
                    e.Graphics.FillRectangle(brush, row.BackgroundArea.IsEmpty ? new Rectangle(0,row.Area.Y,ClientSize.Width,row.Area.Height) : row.BackgroundArea);
                TextRenderer.DrawText(e.Graphics, row.Text, row.Font, row.Area, row.Color, row.Flags);
            }
            base.OnPaint(e);
            return;
        }
        var area = Rectangle.Inflate(ClientRectangle, -captionPadding, -captionPadding);
        if (area.Width > 0 && area.Height > 0)
        {
            if (coloredText != null && textColors != null && coloredText.Length == textColors.Length)
                PaintColoredText(e.Graphics, area);
            else
                TextRenderer.DrawText(e.Graphics, caption, captionFont, area, ForeColor, captionFlags);
        }
        base.OnPaint(e);
    }

    private void PaintColoredText(Graphics graphics, Rectangle area)
    {
        const TextFormatFlags flags = TextFormatFlags.NoPrefix | TextFormatFlags.NoPadding | TextFormatFlags.SingleLine;
        int lineHeight = TextRenderer.MeasureText(graphics, "Ag", captionFont, Size.Empty, flags).Height;
        int space = Math.Max(2, (int)Math.Round(captionFont.SizeInPoints * 0.36));
        int x = area.Left;
        int y = area.Top;
        for (int i = 0; i < coloredText.Length; i++)
        {
            foreach (string word in Regex.Split(coloredText[i].Trim(), @"\s+"))
            {
                if (word.Length == 0) continue;
                int width = TextRenderer.MeasureText(graphics, word, captionFont, Size.Empty, flags).Width;
                if (x > area.Left && x + width > area.Right)
                {
                    x = area.Left;
                    y += lineHeight;
                }
                if (y >= area.Bottom) return;
                TextRenderer.DrawText(graphics, word, captionFont, new Point(x,y), textColors[i], flags);
                x += width + space;
            }
        }
    }

    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);
        if (disposing)
        {
            ClearRows();
            captionFont.Dispose();
        }
    }
}

public sealed class StarDictionary
{
    private const int MaxBytes = 128 * 1024 * 1024;
    private readonly Dictionary<string, int[]> index = new Dictionary<string, int[]>(StringComparer.Ordinal);
    private readonly byte[] definitions;
    public int Count { get { return index.Count; } }

    public StarDictionary(string infoPath)
    {
        string info = File.ReadAllText(infoPath);
        if (Regex.IsMatch(info, @"(?im)^idxoffsetbits=64") ||
            !Regex.IsMatch(info, @"(?im)^sametypesequence=[mgh]\s*$"))
            throw new InvalidDataException("Bu StarDict biçimi desteklenmiyor. m, g veya h metin türünde 32 bit sözlük seç.");
        string root = Path.ChangeExtension(infoPath, null);
        definitions = ReadData(root + ".dict", root + ".dict.dz");
        byte[] entries = ReadData(root + ".idx", root + ".idx.gz");
        int start = 0;
        while (start < entries.Length)
        {
            int end = Array.IndexOf(entries, (byte)0, start);
            if (end < start || end > entries.Length - 9) throw new InvalidDataException("StarDict dizini eksik.");
            string key = ScreenTools.Normalize(Encoding.UTF8.GetString(entries, start, end - start));
            uint offset = ReadNumber(entries, end + 1);
            uint size = ReadNumber(entries, end + 5);
            if (offset > definitions.Length || size > definitions.Length - offset)
                throw new InvalidDataException("StarDict dizini ile tanım dosyası eşleşmiyor.");
            if (key.Length > 0 && !index.ContainsKey(key)) index.Add(key, new[]{(int)offset, (int)size});
            start = end + 9;
        }
    }

    private static uint ReadNumber(byte[] data, int position)
    {
        return ((uint)data[position] << 24) | ((uint)data[position+1] << 16) |
               ((uint)data[position+2] << 8) | data[position+3];
    }

    private static byte[] ReadData(string regular, string compressed)
    {
        if (File.Exists(regular))
        {
            if (new FileInfo(regular).Length > MaxBytes) throw new InvalidDataException("Sözlük 128 MB sınırını aşıyor.");
            return File.ReadAllBytes(regular);
        }
        using (var file = File.OpenRead(compressed))
        using (var gzip = new GZipStream(file, CompressionMode.Decompress))
        using (var result = new MemoryStream())
        {
            var block = new byte[32768];
            int length;
            while ((length = gzip.Read(block,0,block.Length)) > 0)
            {
                if (result.Length + length > MaxBytes) throw new InvalidDataException("Sözlük 128 MB sınırını aşıyor.");
                result.Write(block,0,length);
            }
            return result.ToArray();
        }
    }

    public string Lookup(string key)
    {
        int[] location;
        if (!index.TryGetValue(key, out location)) return null;
        string raw = Encoding.UTF8.GetString(definitions, location[0], Math.Min(location[1],4096));
        string text = System.Net.WebUtility.HtmlDecode(Regex.Replace(raw, "<[^>]+>", " "));
        text = Regex.Replace(text, @"[\u0000\s]+", " ").Trim();
        return text.Length > 130 ? text.Substring(0,127) + "…" : text;
    }
}
