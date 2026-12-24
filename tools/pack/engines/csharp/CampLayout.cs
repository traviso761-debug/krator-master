// CampLayout.cs: a camp from a head count, as a list of pieces to place. The same rule as Tools/camp_layout.py and
// Tools/camp_layout.gd, so the three give the same camp (checked to a millimetre on every camp in Camps/).
// Plain C# 5 and System only: it runs in Unity (any version with .NET 4.x) and any .NET, and draws nothing.
//
//   var pieces = CampLayout.PiecesFromManifest(File.ReadAllText(pack + "/manifest.json"));
//   var styles = CampLayout.StylesFromJson(File.ReadAllText(pack + "/Camps/styles.json"));
//   CampLayout.Camp camp = CampLayout.Layout(pieces, styles["steppe"], 40, "horseshoe", 2.0);
//   foreach (var r in camp.Records)   // in Unity: Instantiate(prefabFor(r.File), new Vector3((float)r.X, 0,
//       ...                           //   (float)r.Z), Quaternion.Euler(0, (float)(r.Ry * 180 / Math.PI), 0))
//
// Place each record's file at (x, 0, z), turned ry radians about +Y (Unity's Y rotation in degrees is the same turn:
// glTF and Unity both have +Y up; Unity's importer turns a glTF file's +Z to Unity's +Z). The way in is +Z, the hearth
// at the origin. Formations: ring, horseshoe, rows, halt (CAMPS.md). A style names the piece each role takes
// (Camps/styles.json). Nothing is random.

using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;

public static class CampLayout
{
    public const double Gap = 2.0;
    public const double Common = 14.0;
    public const int Household = 5;

    public class Piece
    {
        public string Id, File;
        public double W, D, Cx, Cz;
    }

    public class Record
    {
        public string Id, Role, Piece, File;
        public double X, Z, Ry, W, D, Cx, Cz;

        public Record Copy()
        {
            return (Record)MemberwiseClone();
        }
    }

    public class Camp
    {
        public int Heads;
        public string Formation;
        public double GapM;
        public List<Record> Records = new List<Record>();
        public List<string> Short = new List<string>();
        public int Overlaps;
    }

    static readonly Dictionary<string, int> Rank = new Dictionary<string, int>
    {
        { "leader", 0 }, { "council", 1 }, { "sleep", 3 }, { "guard", 4 }, { "workshop", 5 }, { "store", 5 }, { "mess", 6 }
    };

    static readonly double[,] Tries =
    {
        { 0, 0 }, { 2, 0 }, { 0, 0.03 }, { 0, -0.03 }, { 4, 0 }, { 2, 0.05 }, { 2, -0.05 }, { 6, 0 }, { 4, 0.08 },
        { 4, -0.08 }, { 9, 0 }, { 12, 0 }, { 9, 0.1 }, { 9, -0.1 }, { 16, 0 }, { 20, 0 }, { 26, 0 }, { 32, 0 }
    };

    static bool Outside(string role)
    {
        return role == "latrine" || role == "pickets";
    }

    static int Per(int heads, int k)
    {
        return Math.Max(1, (int)Math.Ceiling(heads / (double)k));
    }

    /// <summary>(role, count) pairs for a head count.</summary>
    public static List<KeyValuePair<string, int>> Program(int heads)
    {
        var o = new List<KeyValuePair<string, int>>();
        o.Add(new KeyValuePair<string, int>("leader", 1));
        if (heads >= 40) o.Add(new KeyValuePair<string, int>("council", 1));
        o.Add(new KeyValuePair<string, int>("sleep", Math.Max(1, (int)Math.Ceiling(Math.Max(0, heads - Household) / (double)Household))));
        o.Add(new KeyValuePair<string, int>("mess", Per(heads, 40)));
        o.Add(new KeyValuePair<string, int>("store", Per(heads, 40)));
        if (heads >= 12) o.Add(new KeyValuePair<string, int>("guard", Per(heads, 30)));
        if (heads >= 40) o.Add(new KeyValuePair<string, int>("workshop", heads >= 120 ? 2 : 1));
        o.Add(new KeyValuePair<string, int>("latrine", Per(heads, 40)));
        o.Add(new KeyValuePair<string, int>("pickets", Per(heads, 40)));
        return o;
    }

    /// <summary>The footprint's four corners on the ground, turned by ry (+Z local is (sin ry, cos ry)).</summary>
    public static double[][] Corners(Record r, double pad)
    {
        double c = Math.Cos(r.Ry), s = Math.Sin(r.Ry);
        double ox = r.X + c * r.Cx + s * r.Cz;
        double oz = r.Z - s * r.Cx + c * r.Cz;
        double hw = r.W / 2.0 + pad, hd = r.D / 2.0 + pad;
        double[] sa = { -1, 1, 1, -1 }, sb = { -1, -1, 1, 1 };
        var q = new double[4][];
        for (int i = 0; i < 4; i++)
            q[i] = new[] { ox + c * hw * sa[i] + s * hd * sb[i], oz - s * hw * sa[i] + c * hd * sb[i] };
        return q;
    }

    /// <summary>True when two convex quads are separated (an exact test on both quads' edge normals).</summary>
    public static bool Apart(double[][] a, double[][] b)
    {
        foreach (var poly in new[] { a, b })
        {
            for (int j = 0; j < 4; j++)
            {
                double[] p = poly[j], q = poly[(j + 1) % 4];
                double nx = -(q[1] - p[1]), nz = q[0] - p[0];
                double amin = double.MaxValue, amax = double.MinValue, bmin = double.MaxValue, bmax = double.MinValue;
                for (int k = 0; k < 4; k++)
                {
                    double pa = a[k][0] * nx + a[k][1] * nz, pb = b[k][0] * nx + b[k][1] * nz;
                    amin = Math.Min(amin, pa); amax = Math.Max(amax, pa);
                    bmin = Math.Min(bmin, pb); bmax = Math.Max(bmax, pb);
                }
                if (amax <= bmin + 1e-6 || bmax <= amin + 1e-6) return true;
            }
        }
        return false;
    }

    public static bool Overlaps(Record a, Record b, double gap)
    {
        return !Apart(Corners(a, gap / 2.0), Corners(b, gap / 2.0));
    }

    static double Span(Record t)
    {
        return Math.Max(t.W, t.D);
    }

    static Record Face(Record t, double x, double z, double tx, double tz)
    {
        var r = t.Copy();
        r.X = x; r.Z = z; r.Ry = Math.Atan2(tx - x, tz - z);
        return r;
    }

    static bool Fits(Record r, List<Record> placed, double gap)
    {
        foreach (var q in placed)
            if (Overlaps(r, q, gap)) return false;
        return true;
    }

    static int Group(Record t)
    {
        if (t.Role == "leader" || t.Role == "council") return 0;
        if (t.Role == "mess" || t.Role == "store" || t.Role == "workshop") return 2;
        return 1;
    }

    /// <summary>The camp for `heads` people. `roles` is one style of Camps/styles.json (role to piece id). The way in
    /// is +Z, the wind blows toward (0.7071, -0.7071) in (x, z).</summary>
    public static Camp Layout(Dictionary<string, Piece> pieces, Dictionary<string, string> roles, int heads,
        string formation, double gap)
    {
        double ux = 0.0, uz = 1.0, wx = 0.7071, wz = -0.7071;
        var want = new List<Record>();
        foreach (var rn in Program(heads))
        {
            string pid = roles[rn.Key];
            Piece p;
            if (!pieces.TryGetValue(pid, out p))
                throw new ArgumentException("the style names " + pid + ", which the pack does not have");
            for (int k = 0; k < rn.Value; k++)
                want.Add(new Record
                {
                    Id = rn.Key + "_" + (k + 1).ToString(CultureInfo.InvariantCulture), Role = rn.Key, Piece = pid,
                    File = p.File, W = p.W, D = p.D, Cx = p.Cx, Cz = p.Cz
                });
        }
        var placed = new List<Record>();
        var shortList = new List<string>();
        var inner = want.FindAll(t => !Outside(t.Role));
        var outer = want.FindAll(t => Outside(t.Role));
        var order = new List<Record>(inner);
        order.Sort((a, b) =>
        {
            if (Rank[a.Role] != Rank[b.Role]) return Rank[a.Role].CompareTo(Rank[b.Role]);
            if (a.W != b.W) return b.W.CompareTo(a.W);
            return string.CompareOrdinal(a.Id, b.Id);
        });
        double reach;
        double ox = 0, oz = 0;
        if (formation == "ring" || formation == "horseshoe")
        {
            double opening = formation == "horseshoe" ? Math.PI / 2 : 0.55;
            double total = 0, maxd = 0;
            foreach (var t in order) { total += Span(t) + gap + 1.5; maxd = Math.Max(maxd, Span(t)); }
            double R = Math.Max(Common + maxd / 2.0, total / (2 * Math.PI - opening));
            double a0 = Math.Atan2(-uz, -ux);
            var left = new List<Record>();
            var right = new List<Record>();
            double ul = 0, ur = 0;
            for (int i = 1; i < order.Count; i++)
            {
                var t = order[i];
                if (ul <= ur) { left.Add(t); ul += Span(t) + gap + 1.5; }
                else { right.Add(t); ur += Span(t) + gap + 1.5; }
            }
            var slots = new List<KeyValuePair<Record, double>>();
            slots.Add(new KeyValuePair<Record, double>(order[0], a0));
            foreach (var sd in new[] { new KeyValuePair<List<Record>, double>(left, 1), new KeyValuePair<List<Record>, double>(right, -1) })
            {
                double a = (Span(order[0]) + gap + 1.5) / 2.0 / R;
                foreach (var t in sd.Key)
                {
                    double da = (Span(t) + gap + 1.5) / R;
                    slots.Add(new KeyValuePair<Record, double>(t, a0 + sd.Value * (a + da / 2.0)));
                    a += da;
                }
            }
            foreach (var sl in slots)
            {
                var t = sl.Key;
                bool done = false;
                for (int i = 0; i < Tries.GetLength(0); i++)
                {
                    double half = Span(t) / 2.0;
                    double r0 = R + half + Tries[i, 0];
                    if (r0 - half < Common) continue;
                    double ang = sl.Value + Tries[i, 1];
                    var r = Face(t, Math.Cos(ang) * r0, Math.Sin(ang) * r0, 0, 0);
                    if (Fits(r, placed, gap)) { placed.Add(r); done = true; break; }
                }
                if (!done) shortList.Add(t.Id);
            }
            reach = R + maxd + 6.0;
        }
        else if (formation == "rows")
        {
            const double street = 6.0;
            var lines = new List<Record>(order);
            lines.Sort((a, b) =>
            {
                int ga = Group(a), gb = Group(b);
                if (ga != gb) return ga.CompareTo(gb);
                return string.CompareOrdinal(a.Id, b.Id);
            });
            int perLine = Math.Max(4, (int)Math.Ceiling(Math.Sqrt(lines.Count * 1.5)));
            double width = 0;
            foreach (var t in lines) width = Math.Max(width, Span(t));
            width += gap;
            int col = 0, k = 0;
            while (k < lines.Count)
            {
                double sx = col * (2 * width + street + gap);
                double zl = 0, zr = 0;
                for (int n = 0; n < perLine * 2; n++)
                {
                    if (k >= lines.Count) break;
                    var t = lines[k];
                    int side = n % 2 == 0 ? 1 : -1;
                    double zz = side == 1 ? zl : zr;
                    double half = Span(t) / 2.0;
                    bool done = false;
                    for (int step = 0; step < 60; step++)
                    {
                        double x = sx + side * (street / 2.0 + half);
                        double z = -(zz + half + step * 0.5);
                        var r = Face(t, x, z, sx, z);
                        if (Fits(r, placed, gap))
                        {
                            placed.Add(r);
                            if (side == 1) zl = zz + 2 * half + step * 0.5 + gap;
                            else zr = zz + 2 * half + step * 0.5 + gap;
                            done = true;
                            break;
                        }
                    }
                    if (!done) shortList.Add(t.Id);
                    k++;
                }
                col++;
            }
            foreach (var r in placed) { r.X = -r.X; r.Z = -r.Z; r.Ry = r.Ry + Math.PI; }
            // the arcs for the latrines and pickets centre on the lines' middle, not on the hearth at their head
            if (placed.Count > 0)
            {
                double x0 = double.MaxValue, x1 = double.MinValue, z0 = double.MaxValue, z1 = double.MinValue;
                foreach (var r in placed)
                {
                    double h = Span(r) / 2.0;
                    x0 = Math.Min(x0, r.X - h); x1 = Math.Max(x1, r.X + h);
                    z0 = Math.Min(z0, r.Z - h); z1 = Math.Max(z1, r.Z + h);
                }
                ox = (x0 + x1) / 2.0;
                oz = (z0 + z1) / 2.0;
            }
            reach = placed.Count == 0 ? 10.0 : double.MinValue;
            foreach (var r in placed)
                reach = Math.Max(reach, Math.Sqrt((r.X - ox) * (r.X - ox) + (r.Z - oz) * (r.Z - oz)) + Span(r));
        }
        else if (formation == "halt")
        {
            const double road = 5.0;
            var guards = order.FindAll(t => t.Role == "guard");
            var rest = order.FindAll(t => t.Role != "guard");
            var line = new List<Record>();
            if (guards.Count > 0) line.Add(guards[0]);
            line.AddRange(rest);
            if (guards.Count > 1) line.AddRange(guards.GetRange(1, guards.Count - 1));
            double zl = 0, zr = 0;
            for (int n = 0; n < line.Count; n++)
            {
                var t = line[n];
                int side = n % 2 == 0 ? 1 : -1;
                double zz = side == 1 ? zl : zr;
                double half = Span(t) / 2.0;
                bool done = false;
                for (int step = 0; step < 80; step++)
                {
                    double x = side * (road / 2.0 + half);
                    double zc = zz + half + step * 0.5;
                    var r = Face(t, x, zc, 0, zc);
                    if (Fits(r, placed, gap))
                    {
                        placed.Add(r);
                        if (side == 1) zl = zc + half + gap; else zr = zc + half + gap;
                        done = true;
                        break;
                    }
                }
                if (!done) shortList.Add(t.Id);
            }
            if (placed.Count > 0)
            {
                double zmin = double.MaxValue, zmax = double.MinValue;
                foreach (var r in placed) { zmin = Math.Min(zmin, r.Z); zmax = Math.Max(zmax, r.Z); }
                double mid = (zmin + zmax) / 2.0;
                foreach (var r in placed) r.Z -= mid;
            }
            reach = placed.Count == 0 ? 10.0 : double.MinValue;
            foreach (var r in placed) reach = Math.Max(reach, Math.Abs(r.X) + Span(r));
        }
        else
        {
            throw new ArgumentException("no formation " + formation);
        }
        // the latrines and pickets: outside, downwind, the first fit on arcs out from the camp
        double aw = Math.Atan2(wz, wx);
        foreach (var t in outer)
        {
            bool done = false;
            for (int ring = 0; ring < 12 && !done; ring++)
            {
                double r0 = reach + ring * 7.0 + Span(t) / 2.0;
                int n = Math.Max(3, (int)(r0 * 2.2 / 6));
                for (int j = 0; j <= n; j++)
                {
                    int s = j == 0 ? 0 : (j % 2 == 1 ? 1 : -1) * (int)Math.Ceiling(j / 2.0);
                    if (Math.Abs(s * 6.0 / r0) > 1.4) continue;
                    double a = aw + s * 6.0 / r0;
                    var r = Face(t, ox + Math.Cos(a) * r0, oz + Math.Sin(a) * r0, ox, oz);
                    if (Fits(r, placed, gap)) { placed.Add(r); done = true; break; }
                }
            }
            if (!done) shortList.Add(t.Id);
        }
        var camp = new Camp { Heads = heads, Formation = formation, GapM = gap, Records = placed, Short = shortList };
        for (int i = 0; i < placed.Count; i++)
            for (int j = i + 1; j < placed.Count; j++)
                if (Overlaps(placed[i], placed[j], gap - 0.01)) camp.Overlaps++;
        return camp;
    }

    /// <summary>Each piece's footprint from the pack's manifest.json.</summary>
    public static Dictionary<string, Piece> PiecesFromManifest(string json)
    {
        var man = (Dictionary<string, object>)Json.Parse(json);
        var o = new Dictionary<string, Piece>();
        foreach (var po in (List<object>)man["pieces"])
        {
            var p = (Dictionary<string, object>)po;
            var b = (Dictionary<string, object>)p["bounds"];
            var lo = (List<object>)b["min"];
            var hi = (List<object>)b["max"];
            double l0 = (double)lo[0], l2 = (double)lo[2], h0 = (double)hi[0], h2 = (double)hi[2];
            o[(string)p["id"]] = new Piece
            {
                Id = (string)p["id"], File = (string)p["file"], W = h0 - l0, D = h2 - l2, Cx = (l0 + h0) / 2.0, Cz = (l2 + h2) / 2.0
            };
        }
        return o;
    }

    /// <summary>Camps/styles.json: style name to (role to piece id).</summary>
    public static Dictionary<string, Dictionary<string, string>> StylesFromJson(string json)
    {
        var o = new Dictionary<string, Dictionary<string, string>>();
        foreach (var kv in (Dictionary<string, object>)Json.Parse(json))
        {
            var roles = new Dictionary<string, string>();
            foreach (var rv in (Dictionary<string, object>)kv.Value) roles[rv.Key] = (string)rv.Value;
            o[kv.Key] = roles;
        }
        return o;
    }

    /// <summary>A small JSON reader: objects to Dictionary&lt;string, object&gt;, arrays to List&lt;object&gt;,
    /// numbers to double, and strings, true, false and null as themselves.</summary>
    public static class Json
    {
        public static object Parse(string s)
        {
            int i = 0;
            object v = Value(s, ref i);
            Ws(s, ref i);
            if (i != s.Length) throw new FormatException("JSON: text after the value at " + i);
            return v;
        }

        static void Ws(string s, ref int i)
        {
            while (i < s.Length && char.IsWhiteSpace(s[i])) i++;
        }

        static object Value(string s, ref int i)
        {
            Ws(s, ref i);
            if (i >= s.Length) throw new FormatException("JSON: unexpected end");
            char c = s[i];
            if (c == '{')
            {
                var d = new Dictionary<string, object>();
                i++; Ws(s, ref i);
                if (s[i] == '}') { i++; return d; }
                while (true)
                {
                    Ws(s, ref i);
                    string k = Str(s, ref i);
                    Ws(s, ref i);
                    if (s[i++] != ':') throw new FormatException("JSON: ':' expected at " + i);
                    d[k] = Value(s, ref i);
                    Ws(s, ref i);
                    if (s[i] == ',') { i++; continue; }
                    if (s[i] == '}') { i++; return d; }
                    throw new FormatException("JSON: ',' or '}' expected at " + i);
                }
            }
            if (c == '[')
            {
                var l = new List<object>();
                i++; Ws(s, ref i);
                if (s[i] == ']') { i++; return l; }
                while (true)
                {
                    l.Add(Value(s, ref i));
                    Ws(s, ref i);
                    if (s[i] == ',') { i++; continue; }
                    if (s[i] == ']') { i++; return l; }
                    throw new FormatException("JSON: ',' or ']' expected at " + i);
                }
            }
            if (c == '"') return Str(s, ref i);
            if (string.CompareOrdinal(s, i, "true", 0, 4) == 0) { i += 4; return true; }
            if (string.CompareOrdinal(s, i, "false", 0, 5) == 0) { i += 5; return false; }
            if (string.CompareOrdinal(s, i, "null", 0, 4) == 0) { i += 4; return null; }
            int st = i;
            while (i < s.Length && "+-0123456789.eE".IndexOf(s[i]) >= 0) i++;
            if (st == i) throw new FormatException("JSON: unexpected '" + c + "' at " + i);
            return double.Parse(s.Substring(st, i - st), NumberStyles.Float, CultureInfo.InvariantCulture);
        }

        static string Str(string s, ref int i)
        {
            if (s[i] != '"') throw new FormatException("JSON: string expected at " + i);
            i++;
            var sb = new StringBuilder();
            while (s[i] != '"')
            {
                char c = s[i++];
                if (c != '\\') { sb.Append(c); continue; }
                char e = s[i++];
                switch (e)
                {
                    case 'n': sb.Append('\n'); break;
                    case 't': sb.Append('\t'); break;
                    case 'r': sb.Append('\r'); break;
                    case 'b': sb.Append('\b'); break;
                    case 'f': sb.Append('\f'); break;
                    case 'u': sb.Append((char)int.Parse(s.Substring(i, 4), NumberStyles.HexNumber)); i += 4; break;
                    default: sb.Append(e); break;
                }
            }
            i++;
            return sb.ToString();
        }
    }
}
