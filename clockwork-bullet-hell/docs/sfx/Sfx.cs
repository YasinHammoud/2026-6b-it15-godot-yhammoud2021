using System; using System.IO; using System.Linq; using System.Text; using System.Globalization; using System.Diagnostics; using System.Threading.Tasks; using System.Collections.Generic;

// Mixes every sound effect from recordings (CC0 packs) and sampled instruments, after the list in sfx.txt.
public static class Sfx {
    const int SR = 44100;
    static double D(string s) { return double.Parse(s, CultureInfo.InvariantCulture); }
    static readonly Dictionary<string, float[]> Cache = new Dictionary<string, float[]>();

    // m:bank:prog:key:vel:seconds played by FluidSynth, dry
    static float[] Instrument(string src, string exe, string font, string tmp) {
        string[] p = src.Split(':'); string b = Path.Combine(tmp, "sfx_" + src.Replace(':', '_'));
        var song = new Song("sfx", 60, 6, 0, "C"); var part = song.P(0, "x", int.Parse(p[1]), int.Parse(p[2]), 0, 0, 0); part.Add(0, D(p[5]), int.Parse(p[3]), int.Parse(p[4])); part.Midi(b + ".mid");
        var si = new ProcessStartInfo(exe, "-ni -q -g 0.5 -r 44100 -T wav -O float -o synth.dynamic-sample-loading=1 -o synth.reverb.active=0 -o synth.chorus.active=0 -F \"" + b + ".wav\" \"" + font + "\" \"" + b + ".mid\"") { UseShellExecute = false, CreateNoWindow = true };
        using (var pr = Process.Start(si)) pr.WaitForExit();
        return Snd.Read(b + ".wav").Take(SR * 6).ToArray();
    }
    // nz:from:to:seconds  air: noise through a band that glides from one pitch to another
    static float[] Air(string src) {
        string[] p = src.Split(':'); double f0 = D(p[1]), f1 = D(p[2]), s = D(p[3]); var r = new Random(5); var o = new float[(int)(s * SR)]; double lo = 0, bd = 0;
        for (int i = 0; i < o.Length; i++) { double t = i / (double)o.Length, f = 2 * Math.Sin(Math.PI * f0 * Math.Pow(f1 / f0, t) / SR), hi = (r.NextDouble() * 2 - 1) - lo - 0.7 * bd; bd += f * hi; lo += f * bd; o[i] = (float)(bd * Math.Pow(Math.Sin(Math.PI * Math.Pow(t, 0.6)), 2)); }
        return o;
    }
    // fx:wave:from:to:seconds  a retro tone (sq square, tr triangle, si sine) or stepped noise (nz) gliding in pitch, fading out
    static float[] Chip(string src) {
        string[] p = src.Split(':'); double f0 = D(p[2]), f1 = D(p[3]), s = D(p[4]), ph = 0; var r = new Random(9); var o = new float[(int)(s * SR)]; double hold = 0;
        for (int i = 0; i < o.Length; i++) { double t = i / (double)o.Length, f = f0 * Math.Pow(f1 / f0, t), before = ph; ph += f / SR; double q = ph - Math.Floor(ph), v;
            if (p[1] == "nz") { if (Math.Floor(ph) != Math.Floor(before) || i == 0) hold = r.NextDouble() * 2 - 1; v = hold; } else if (p[1] == "sq") v = q < 0.5 ? 0.7 : -0.7; else if (p[1] == "tr") v = 1 - 4 * Math.Abs(q - 0.5); else v = Math.Sin(2 * Math.PI * ph);
            o[i] = (float)(v * Math.Pow(1 - t, 0.7)); }
        return o;
    }
    static float[] Layer(string spec, double[] at) {
        string[] w = spec.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries); var o = w.Skip(1).ToDictionary(kv => kv.Split('=')[0], kv => D(kv.Split('=')[1]));
        Func<string, double, double> get = (k, d) => o.ContainsKey(k) ? o[k] : d; float[] x = Cache[w[0]]; double s = get("s", 1); if (s != 1) x = Snd.Speed(x, s);
        double peak = x.Max(v => Math.Abs(v)); int from = 0; while (from < x.Length - 1 && Math.Abs(x[from]) < peak * 0.06) from++;  // starts with the sound, not with the silence before it
        from = Math.Max(0, from - SR / 500) + (int)(get("a", 0) * SR); int n = Math.Min(x.Length - from, (int)(get("d", 9) * SR)); var y = new float[n];
        double kl = 1 - Math.Exp(-2 * Math.PI * get("lp", 20000) / SR), kh = 1 - Math.Exp(-2 * Math.PI * get("hp", 25) / SR), a1 = 0, a2 = 0, h = 0; int inn = (int)(get("in", 0.001) * SR), fo = Math.Max(1, (int)(n * get("out", 0.4)));
        for (int i = 0; i < n; i++) { double v = x[from + i]; a1 += kl * (v - a1); a2 += kl * (a1 - a2); v = o.ContainsKey("lp") ? a2 : v; h += kh * (v - h); v -= h; if (i < inn) v *= i / (double)inn; if (i > n - fo) { double q = (n - i) / (double)fo; v *= q * q; } y[i] = (float)v; }
        float g = (float)Math.Pow(10, (get("g", 0) - 12 - Snd.Loud(y)) / 20); for (int i = 0; i < n; i++) y[i] *= g; at[0] = get("t", 0); return y;
    }
    static float[] Room(float[] x, double wet) {
        var r = new float[x.Length]; foreach (int len in new[] { 1557, 1617, 1491, 1422, 1277, 1356 }) { var l = new float[len]; float lp = 0; int p = 0; for (int i = 0; i < x.Length; i++) { float o = l[p]; lp += 0.6f * (o - lp); l[p] = x[i] + lp * 0.84f; r[i] += o; p = (p + 1) % len; } }
        foreach (int len in new[] { 556, 441, 341 }) { var l = new float[len]; int p = 0; for (int i = 0; i < r.Length; i++) { float o = l[p], v = r[i] + o * 0.5f; l[p] = v; r[i] = o - v * 0.5f; p = (p + 1) % len; } }
        var y = new float[x.Length]; for (int i = 0; i < y.Length; i++) y[i] = (float)(x[i] + r[i] * wet * 0.22); return y;
    }
    static void Write(string path, float[] x) {
        using (var w = new BinaryWriter(File.Create(path))) { w.Write(Encoding.ASCII.GetBytes("RIFF")); w.Write(36 + x.Length * 2); w.Write(Encoding.ASCII.GetBytes("WAVEfmt ")); w.Write(16); w.Write((short)1); w.Write((short)1); w.Write(SR); w.Write(SR * 2); w.Write((short)2); w.Write((short)16); w.Write(Encoding.ASCII.GetBytes("data")); w.Write(x.Length * 2); foreach (float v in x) w.Write((short)(v * 32767)); }
    }
    // a line: name | loudness | seconds | room | layer ; layer ...      "source*0,0.1,0.2" puts a layer at several times
    public static string Make(string list, string packs, string exe, string font, string tmp, string outDir) {
        Snd.LoadLibrary(Path.Combine(Path.GetDirectoryName(exe), "sndfile.dll")); var lines = list.Split('\n').Select(l => l.Trim()).Where(l => l != "" && l[0] != '#').ToArray(); var log = new StringBuilder();
        var jobs = new List<Tuple<string, double, double, double, List<string>>>();
        foreach (string l in lines) {
            string[] c = l.Split('|'); if (c.Length != 5) throw new Exception("line " + l); var ls = new List<string>();
            foreach (string q in c[4].Split(';')) { string z = q.Trim(); int s = z.IndexOf('*'); if (s < 0) { ls.Add(z); continue; } int e = z.IndexOf(' ', s); if (e < 0) e = z.Length; int nr = 0; foreach (string t in z.Substring(s + 1, e - s - 1).Split(',')) ls.Add(z.Substring(0, s) + z.Substring(e) + " t=" + t + (z.Contains(" s=") ? "" : " s=" + (1 + (nr++ * 7 % 5 - 2) * 0.02).ToString(CultureInfo.InvariantCulture))); }
            jobs.Add(Tuple.Create(c[0].Trim(), D(c[1]), D(c[2]), D(c[3]), ls));
        }
        string[] src = jobs.SelectMany(j => j.Item5).Select(l => l.Split(' ')[0]).Distinct().ToArray(); var got = new float[src.Length][];
        Parallel.For(0, src.Length, new ParallelOptions { MaxDegreeOfParallelism = 5 }, i => { string q = src[i];
            if (q.StartsWith("m:")) got[i] = Instrument(q, exe, font, tmp); else if (q.StartsWith("nz:")) got[i] = Air(q); else if (q.StartsWith("fx:")) got[i] = Chip(q);
            else { string[] p = q.Split('/'); string f = Directory.GetFiles(Path.Combine(packs, "dl_" + p[0], "files"), p[1] + ".*").FirstOrDefault(); if (f == null) throw new Exception("no " + q); got[i] = Snd.Read(f); } });
        for (int i = 0; i < src.Length; i++) { if (got[i].Length == 0 || got[i].Max(v => Math.Abs(v)) < 1e-4) throw new Exception("silent " + src[i]); Cache[src[i]] = got[i]; }
        foreach (var j in jobs) {
            var x = new float[(int)(j.Item3 * SR)]; foreach (string l in j.Item5) { var at = new double[1]; float[] y = Layer(l, at); int o = (int)(at[0] * SR); for (int i = 0; i < y.Length && o + i < x.Length; i++) x[o + i] += y[i]; }
            if (j.Item4 > 0) x = Room(x, j.Item4); int f = (int)(x.Length * 0.2); for (int i = 0; i < f; i++) { float q = i / (float)f; x[x.Length - 1 - i] *= q; }
            float g = (float)Math.Pow(10, (j.Item2 - Snd.Loud(x)) / 20); double peak = 0; for (int i = 0; i < x.Length; i++) { double v = x[i] * g; if (Math.Abs(v) > 0.6) v = Math.Sign(v) * (0.6 + 0.35 * Math.Tanh((Math.Abs(v) - 0.6) / 0.35)); x[i] = (float)v; peak = Math.Max(peak, Math.Abs(v)); }
            int on = 0; while (Math.Abs(x[on]) < peak * 0.3) on++; Write(Path.Combine(outDir, j.Item1 + ".wav"), x);
            log.AppendLine(j.Item1 + " " + Snd.Describe(x) + " starts " + Math.Round(on * 1000.0 / SR) + "ms peak " + Math.Round(20 * Math.Log10(peak), 1));
        }
        return log.ToString();
    }
}
