using System; using System.IO; using System.Linq; using System.Collections.Generic; using System.Runtime.InteropServices;

// Reads any sound as 44.1 kHz mono and measures it.
public static class Snd {
    public const int SR = 44100;
    [DllImport("kernel32", CharSet = CharSet.Unicode)] public static extern IntPtr LoadLibrary(string f);
    [StructLayout(LayoutKind.Sequential)] struct Info { public long Frames; public int Rate, Channels, Format, Sections, Seekable; }
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi)] static extern IntPtr sf_open(string p, int mode, ref Info i);
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl)] static extern long sf_readf_float(IntPtr f, float[] d, long n);
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl)] static extern int sf_close(IntPtr f);

    public static float[] Read(string path) {
        var i = new Info(); IntPtr f = sf_open(path, 0x10, ref i); if (f == IntPtr.Zero) return null;
        var all = new List<float>(); var b = new float[4096 * i.Channels]; long n;
        while ((n = sf_readf_float(f, b, 4096)) > 0) for (int k = 0; k < n; k++) { float v = 0; for (int c = 0; c < i.Channels; c++) v += b[k * i.Channels + c]; all.Add(v / i.Channels); }
        sf_close(f); if (i.Rate == SR) return all.ToArray();
        return Speed(all.ToArray(), i.Rate / (double)SR);
    }
    // plays it `by` times faster (and higher)
    public static float[] Speed(float[] x, double by) {
        if (by > 1) { double k = 1 - Math.Exp(-2 * Math.PI * 0.42 / by), a = 0, c = 0; var y = new float[x.Length]; for (int i = 0; i < x.Length; i++) { a += k * (x[i] - a); c += k * (a - c); y[i] = (float)c; } x = y; }
        var o = new float[(int)(x.Length / by)]; for (int i = 0; i < o.Length; i++) { double p = i * by; int q = (int)p; double f = p - q; float u = x[Math.Min(q, x.Length - 1)], v = x[Math.Min(q + 1, x.Length - 1)]; o[i] = (float)(u + (v - u) * f); } return o;
    }
    public static double Loud(float[] x) { int w = SR / 20; double best = 1e-12, e = 0; for (int i = 0; i < x.Length; i++) { e += x[i] * x[i]; if ((i + 1) % w == 0 || i == x.Length - 1) { best = Math.Max(best, e / w); e = 0; } } return 10 * Math.Log10(best); }
    // length, loudest 50 ms, share of energy below 250 / to 1k / to 4k / above, when the peak comes, how many hits
    public static string Describe(float[] x) {
        double[] cut = { 250, 1000, 4000 }, e = new double[4]; var a = new double[3]; double peak = 0; int at = 0;
        for (int i = 0; i < x.Length; i++) { double v = x[i], under = 0; for (int c = 0; c < 3; c++) { a[c] += (1 - Math.Exp(-2 * Math.PI * cut[c] / SR)) * (v - a[c]); double d = a[c] - under; e[c] += d * d; under = a[c]; } e[3] += (v - under) * (v - under); if (Math.Abs(v) > peak) { peak = Math.Abs(v); at = i; } }
        int w = SR / 100, hits = 0; double last = 0; for (int i = 0; i + w < x.Length; i += w) { double m = 0; for (int k = 0; k < w; k++) m = Math.Max(m, Math.Abs(x[i + k])); if (m > peak * 0.35 && m > last * 2.2) hits++; last = last * 0.75 + m * 0.25; }
        double s = e.Sum() + 1e-12; return Math.Round(x.Length / (double)SR, 2) + "s " + Math.Round(Loud(x)) + "dB " + string.Join("/", e.Select(q => Math.Round(100 * q / s))) + " pk" + Math.Round(at / (double)SR, 2) + " h" + hits;
    }
}
