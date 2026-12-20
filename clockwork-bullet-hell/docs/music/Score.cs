using System;
using System.IO;
using System.Text;
using System.Linq;
using System.Globalization;
using System.Diagnostics;
using System.Threading.Tasks;
using System.Collections.Generic;
using System.Runtime.InteropServices;

// Writes the scores as MIDI, renders every instrument on its own with FluidSynth,
// balances them by measured loudness and writes loopable OGG layers.
public struct N { public double At, Len; public int Key, Vel; }

public class Part {
    public string Name; public int Layer, Bank, Prog; public double Db, Pan; public int Verb = 45; public bool Swell, Drums;
    public List<N> Notes = new List<N>(); public Song S;
    static double D(string s) { return double.Parse(s, CultureInfo.InvariantCulture); }

    public static int Key(string n) {
        int[] semi = { 9, 11, 0, 2, 4, 5, 7 }; int i = 1, s = semi[n[0] - 'A'];
        if (n[i] == '#') { s++; i++; } else if (n[i] == 'b') { s--; i++; }
        return 12 * (int.Parse(n.Substring(i)) + 1) + s;
    }
    public void Add(double at, double len, int key, int vel) {
        if (vel <= 0) return;
        Notes.Add(new N { At = at, Len = len, Key = key, Vel = Math.Max(1, Math.Min(127, vel)) });
    }
    // "D5:2 F5:1 | A5:3" from bar `bar`; `-` rests. Every bar is checked for its length.
    public Part Sing(int bar, string line, int vel, int shift = 0, double gate = 0.97) {
        double at = bar * S.Bar; int b = bar;
        foreach (string m in line.Split('|')) {
            double t = 0;
            foreach (string tok in m.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)) {
                string[] p = tok.Split(':'); double d = D(p[1]);
                if (p[0] != "-") {
                    int accent = t == 0 ? 8 : (d >= 1 ? 2 : -6);
                    Add(at + t, d * gate, Key(p[0]) + shift, vel + accent);
                    if (d >= 1 && t == 0) S.Check(Name, b, p[0]);
                }
                t += d;
            }
            if (Math.Abs(t - S.Bar) > 1e-6) throw new Exception(S.Name + "/" + Name + " bar " + b + " has " + t + " beats: " + m);
            at += S.Bar; b++;
        }
        return this;
    }
    // "beat/what/len/vel ..." in every bar from..to-1; what: r root, f fifth, o octave, c = 3 tones, d = 4 tones, 0..9 = chord tone above `low`
    public Part Play(int from, int to, int low, string pattern, double gain = 1, double rise = 0) {
        for (int b = from; b < to; b++) {
            double g = gain * (1 + rise * (b - from) / Math.Max(1, to - from - 1));
            string ch = S.Chords[b]; int root = S.Root(ch, low);
            foreach (string tok in pattern.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)) {
                string[] p = tok.Split('/'); double at = b * S.Bar + D(p[0]), len = D(p[2]); int vel = (int)(D(p[3]) * g);
                if (p[1] == "r") Add(at, len, root, vel);
                else if (p[1] == "o") Add(at, len, root + 12, vel);
                else if (p[1] == "f") Add(at, len, root + S.Fifth(ch), vel);
                else if (p[1] == "c" || p[1] == "d") { int n = p[1] == "c" ? 3 : 4; for (int i = 0; i < n; i++) Add(at + i * 0.004, len, S.Tone(ch, low, i), vel); }
                else Add(at, len, S.Tone(ch, low, int.Parse(p[1])), vel);
            }
        }
        return this;
    }
    // drums and other fixed keys: "beat/key/vel ..."
    public Part Hit(int from, int to, string pattern, double gain = 1, int every = 1) {
        for (int b = from; b < to; b += every)
            foreach (string tok in pattern.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)) {
                string[] p = tok.Split('/'); Add(b * S.Bar + D(p[0]), 0.4, int.Parse(p[1]), (int)(D(p[2]) * gain));
            }
        return this;
    }
    // a roll on one key, growing from v0 to v1
    public Part Roll(double at, double beats, double step, int key, int v0, int v1) {
        int n = (int)Math.Round(beats / step);
        for (int i = 0; i < n; i++) Add(at + i * step, step, key, v0 + (v1 - v0) * i / Math.Max(1, n - 1));
        return this;
    }

    static void Var(List<byte> o, int v) { var st = new Stack<byte>(); st.Push((byte)(v & 127)); v >>= 7; while (v > 0) { st.Push((byte)(v & 127 | 128)); v >>= 7; } while (st.Count > 0) o.Add(st.Pop()); }
    public void Midi(string path) {
        const int PPQ = 480; var ev = new List<Tuple<int, int, byte[]>>(); int c = Drums ? 9 : 0; var rnd = new Random(Name.Sum(x => x) * 7 + S.Beats);
        int tempo = (int)Math.Round(60000000.0 / S.Bpm);
        ev.Add(Tuple.Create(0, 0, new byte[] { 0xFF, 0x51, 3, (byte)(tempo >> 16), (byte)(tempo >> 8), (byte)tempo }));
        if (!Drums) ev.Add(Tuple.Create(0, 1, new byte[] { (byte)(0xB0 | c), 0, (byte)Bank }));
        ev.Add(Tuple.Create(0, 2, new byte[] { (byte)(0xC0 | c), (byte)Prog }));
        ev.Add(Tuple.Create(0, 2, new byte[] { (byte)(0xB0 | c), 91, (byte)Verb }));
        ev.Add(Tuple.Create(0, 2, new byte[] { (byte)(0xB0 | c), 10, (byte)(64 + Pan * 63) }));
        ev.Add(Tuple.Create(0, 2, new byte[] { (byte)(0xB0 | c), 11, (byte)110 }));
        double tick = S.Bpm / 60.0 * PPQ;
        foreach (N n in Notes) {
            double late = (rnd.NextDouble() - 0.35) * 0.009 * tick; int v = Math.Max(1, Math.Min(127, n.Vel + rnd.Next(-4, 5)));
            for (int pass = 0; pass < 2; pass++) {
                int on = Math.Max(0, (int)Math.Round((n.At + pass * S.Beats) * PPQ + late)), off = on + Math.Max(12, (int)(n.Len * PPQ));
                ev.Add(Tuple.Create(on, 4, new byte[] { (byte)(0x90 | c), (byte)n.Key, (byte)v }));
                ev.Add(Tuple.Create(off, 3, new byte[] { (byte)(0x80 | c), (byte)n.Key, 0 }));
            }
        }
        if (Swell) foreach (var g in Notes.Where(x => x.Len * 60 / S.Bpm > 0.7).GroupBy(x => Math.Round(x.At, 2)))
            for (int pass = 0; pass < 2; pass++) for (int i = 0; i <= 8; i++) {
                double f = i / 8.0; int x = (int)(84 + 38 * Math.Sin(Math.PI * Math.Min(1, f * 1.15)));
                ev.Add(Tuple.Create((int)((g.Key + pass * S.Beats + f * g.First().Len) * PPQ), 2, new byte[] { (byte)(0xB0 | c), 11, (byte)x }));
            }
        var o = new List<byte>(); int last = 0;
        foreach (var e in ev.OrderBy(x => x.Item1).ThenBy(x => x.Item2)) { Var(o, e.Item1 - last); last = e.Item1; o.AddRange(e.Item3); }
        Var(o, Math.Max(0, S.Beats * 2 * PPQ + PPQ * 2 - last)); o.AddRange(new byte[] { 0xFF, 0x2F, 0 });
        var h = new List<byte>(Encoding.ASCII.GetBytes("MThd")); h.AddRange(new byte[] { 0, 0, 0, 6, 0, 0, 0, 1, PPQ >> 8, PPQ & 255 });
        h.AddRange(Encoding.ASCII.GetBytes("MTrk")); h.AddRange(new byte[] { (byte)(o.Count >> 24), (byte)(o.Count >> 16), (byte)(o.Count >> 8), (byte)o.Count }); h.AddRange(o);
        File.WriteAllBytes(path, h.ToArray());
    }
}

public class Song {
    public string Name; public double Bpm, Bar, TargetDb; public int Bars; public string[] Chords; public List<Part> Parts = new List<Part>(); public List<string> Notes = new List<string>();
    public int Beats { get { return (int)Math.Round(Bar * Bars); } }
    public Song(string name, double bpm, double bar, double db, string chords) {
        Name = name; Bpm = bpm; Bar = bar; TargetDb = db; Chords = chords.Split(new[] { ' ', '|' }, StringSplitOptions.RemoveEmptyEntries); Bars = Chords.Length;
        if (Math.Abs(Bar * Bars - Beats) > 1e-6) throw new Exception(name + ": no whole number of beats");
    }
    // layer 0 = always, 1 = the hot layer; db = loudness against the tune (0)
    public Part P(int layer, string name, int bank, int prog, double db, double pan, int verb = 45, bool swell = false) {
        var p = new Part { S = this, Layer = layer, Name = name, Bank = bank, Prog = prog, Db = db, Pan = pan, Verb = verb, Swell = swell, Drums = bank == 128 }; Parts.Add(p); return p;
    }
    static void Split(string ch, out int root, out int[] iv) {
        int l = ch.Length > 1 && (ch[1] == '#' || ch[1] == 'b') ? 2 : 1; root = Part.Key(ch.Substring(0, l) + "0") % 12;
        switch (ch.Substring(l)) { case "": iv = new[] { 0, 4, 7 }; break; case "m": iv = new[] { 0, 3, 7 }; break; case "dim": iv = new[] { 0, 3, 6 }; break; case "5": iv = new[] { 0, 7 }; break; default: throw new Exception("chord " + ch); }
    }
    public int Root(string ch, int low) { int r; int[] iv; Split(ch, out r, out iv); return low + ((r - low) % 12 + 12) % 12; }
    public int Fifth(string ch) { int r; int[] iv; Split(ch, out r, out iv); return iv[iv.Length - 1]; }
    public int Tone(string ch, int low, int i) { int r; int[] iv; Split(ch, out r, out iv); for (int k = low; ; k++) if (iv.Contains(((k - r) % 12 + 12) % 12) && i-- == 0) return k; }
    public void Check(string part, int bar, string n) {
        int r; int[] iv; Split(Chords[bar], out r, out iv); if (!iv.Contains(((Part.Key(n) - r) % 12 + 12) % 12)) Notes.Add(part + " bar " + bar + " " + n + " on " + Chords[bar]);
    }
}

public static class Studio {
    const int SR = 44100;
    [DllImport("kernel32", CharSet = CharSet.Unicode)] public static extern IntPtr LoadLibrary(string f);
    [StructLayout(LayoutKind.Sequential)] struct Info { public long Frames; public int Rate, Channels, Format, Sections, Seekable; }
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi)] static extern IntPtr sf_open(string p, int mode, ref Info i);
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl)] static extern long sf_writef_float(IntPtr f, float[] d, long n);
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl)] static extern long sf_readf_float(IntPtr f, float[] d, long n);
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl)] static extern int sf_command(IntPtr f, int c, ref double d, int s);
    [DllImport("sndfile.dll", CallingConvention = CallingConvention.Cdecl)] static extern int sf_close(IntPtr f);

    public static float[] Read(string path) {
        var i = new Info(); IntPtr f = sf_open(path, 0x10, ref i); if (f == IntPtr.Zero) throw new Exception("can't read " + path);
        if (i.Channels != 2 || i.Rate != SR) throw new Exception("format " + path);
        var o = new float[i.Frames * 2]; var b = new float[8192]; long at = 0, n;
        while ((n = sf_readf_float(f, b, 4096)) > 0) { Array.Copy(b, 0, o, at * 2, n * 2); at += n; } sf_close(f); return o;
    }
    static void Write(string path, float[] d) {
        var i = new Info { Rate = SR, Channels = 2, Format = 0x200000 | 0x60 }; IntPtr f = sf_open(path, 0x20, ref i); if (f == IntPtr.Zero) throw new Exception("can't write " + path);
        double q = 0.5; sf_command(f, 0x1300, ref q, 8); var b = new float[2048];
        for (int at = 0; at < d.Length; at += 2048) { int n = Math.Min(2048, d.Length - at); Array.Copy(d, at, b, 0, n); sf_writef_float(f, b, n / 2); } sf_close(f);
    }
    // the second of two passes, so tails of the end ring into the start; the last 30 ms melt into what came before the start
    static float[] Loop(float[] x, int len) {
        var o = new float[len * 2]; Array.Copy(x, len * 2, o, 0, Math.Min(o.Length, x.Length - len * 2)); int fade = SR * 30 / 1000;
        for (int i = 0; i < fade; i++) { float k = i / (float)fade; for (int c = 0; c < 2; c++) { int e = (len - fade + i) * 2 + c, b = (2 * len - fade + i) * 2 + c - len * 2; o[e] = o[e] * (1 - k) + x[b] * k; } }
        return o;
    }
    // loudness of the loud part: without the deep end our ears hardly hear, blocks near the loudest one only
    public static double Loud(float[] x) {
        double k = 1 - Math.Exp(-2 * Math.PI * 110 / SR), lo = 0, sum = 0; var bl = new List<double>(); int n = SR * 4 / 10;
        for (int i = 0; i < x.Length / 2; i++) { double v = (x[i * 2] + x[i * 2 + 1]) * 0.5; lo += k * (v - lo); v -= lo * 0.8; sum += v * v; if ((i + 1) % n == 0) { bl.Add(sum / n); sum = 0; } }
        double m = bl.Max(); if (m <= 0) return -120; return 10 * Math.Log10(bl.Where(b => b > m * 0.02).Average());
    }
    static double Db(double v) { return Math.Round(20 * Math.Log10(Math.Max(v, 1e-9)), 1); }
    static double Rms(float[] x, int a, int b) { double s = 0; for (int i = a; i < b; i++) s += x[i] * x[i]; return Math.Sqrt(s / Math.Max(1, b - a)); }

    // share of the energy below 120 Hz, to 500, to 2k, to 6k and above
    static string Tone(float[] x) {
        double[] cut = { 120, 500, 2000, 6000 }, e = new double[5]; var a = new double[4]; var b = new double[4];
        for (int i = 0; i < x.Length; i += 2) { double v = (x[i] + x[i + 1]) / 2, under = 0; for (int c = 0; c < 4; c++) { double k = 1 - Math.Exp(-2 * Math.PI * cut[c] / SR); a[c] += k * (v - a[c]); b[c] += k * (a[c] - b[c]); double d = b[c] - under; e[c] += d * d; under = b[c]; } e[4] += (v - under) * (v - under); }
        return string.Join("/", e.Select(q => Math.Round(100 * q / e.Sum()).ToString()));
    }

    public static string Make(Song s, string exe, string font, string tmp, string outDir) {
        LoadLibrary(Path.Combine(Path.GetDirectoryName(exe), "sndfile.dll"));
        int len = (int)Math.Round(s.Beats * 60.0 / s.Bpm * SR); var log = new StringBuilder(); var stems = new float[s.Parts.Count][]; var info = new string[s.Parts.Count];
        Parallel.For(0, s.Parts.Count, new ParallelOptions { MaxDegreeOfParallelism = 5 }, i => {
            Part p = s.Parts[i]; string b = Path.Combine(tmp, s.Name + "_" + p.Name); p.Midi(b + ".mid");
            var si = new ProcessStartInfo(exe, "-ni -q -g 0.4 -r 44100 -T wav -O float -o synth.dynamic-sample-loading=1 -o synth.polyphony=400 -o synth.chorus.active=0 -o synth.reverb.room-size=0.75 -o synth.reverb.damp=0.35 -o synth.reverb.width=0.9 -o synth.reverb.level=0.75 -F \"" + b + ".wav\" \"" + font + "\" \"" + b + ".mid\"");
            si.UseShellExecute = false; si.CreateNoWindow = true; si.RedirectStandardError = true; si.RedirectStandardOutput = true;
            using (var pr = Process.Start(si)) { pr.OutputDataReceived += (a, e) => { }; pr.BeginOutputReadLine(); string err = pr.StandardError.ReadToEnd(); pr.WaitForExit(); if (!File.Exists(b + ".wav")) throw new Exception(p.Name + ": " + err); }
            float[] x = Loop(Read(b + ".wav"), len); File.Delete(b + ".wav"); double l = Loud(x); float g = (float)Math.Pow(10, (p.Db - 20 - l) / 20);
            for (int k = 0; k < x.Length; k++) x[k] *= g; stems[i] = x;
            info[i] = (p.Layer == 0 ? " " : "+") + p.Name + " raw " + Math.Round(l, 1) + (l < -70 ? " SILENT!" : "") + " keys " + p.Notes.Min(n => n.Key) + "-" + p.Notes.Max(n => n.Key) + " n" + p.Notes.Count;
        });
        int layers = s.Parts.Max(p => p.Layer) + 1; var mix = new float[layers][]; var all = new float[len * 2];
        for (int l = 0; l < layers; l++) { mix[l] = new float[len * 2]; for (int i = 0; i < stems.Length; i++) if (s.Parts[i].Layer == l) for (int k = 0; k < len * 2; k++) mix[l][k] += stems[i][k]; }
        for (int l = 0; l < layers; l++) for (int k = 0; k < all.Length; k++) all[k] += mix[l][k];
        float gain = (float)Math.Pow(10, (s.TargetDb - Loud(all)) / 20); double peak = 0;
        for (int l = 0; l < layers; l++) for (int k = 0; k < all.Length; k++) { double v = mix[l][k] * gain; if (Math.Abs(v) > 0.5) v = Math.Sign(v) * (0.5 + 0.4 * Math.Tanh((Math.Abs(v) - 0.5) / 0.4)); mix[l][k] = (float)v; }
        for (int k = 0; k < all.Length; k++) { all[k] = 0; for (int l = 0; l < layers; l++) all[k] += mix[l][k]; peak = Math.Max(peak, Math.Abs(all[k])); }
        for (int l = 0; l < layers; l++) Write(Path.Combine(outDir, s.Name + (l == 0 ? "" : "_hot") + ".ogg"), mix[l]);
        log.AppendLine("== " + s.Name + " " + Math.Round(len / (double)SR, 1) + " s, peak " + Db(peak) + ", base " + Math.Round(Loud(mix[0]), 1) + (layers > 1 ? " with hot " + Math.Round(Loud(all), 1) : "") + ", seam " + Math.Round(Math.Abs(all[0] - all[all.Length - 2]), 4));
        log.Append("   every 8 bars:"); for (int b = 0; b < s.Bars; b += 8) { int a = (int)((long)len * b / s.Bars) * 2, e = (int)((long)len * Math.Min(s.Bars, b + 8) / s.Bars) * 2; log.Append(" " + Db(Rms(mix[0], a, e)) + (layers > 1 ? "/" + Db(Rms(all, a, e)) : "")); } log.AppendLine(", tone % " + Tone(mix[0]) + " full " + Tone(all));
        foreach (string q in info) if (q.Contains("SILENT")) log.AppendLine("   " + q);
        for (int l = 0; l < layers; l++) { float[] back = Read(Path.Combine(outDir, s.Name + (l == 0 ? "" : "_hot") + ".ogg")); if (back.Length != len * 2) log.AppendLine("   LENGTH " + back.Length / 2 + " instead of " + len); } if (s.Notes.Count > 0) log.AppendLine("   off-chord downbeats: " + string.Join("; ", s.Notes.Distinct()));
        return log.ToString();
    }
}
