// CheckCamps.cs: every camp a pack ships (Camps/*.json), laid out again by CampLayout.cs and held against the file.
// Built and run by tools/pack/csharp_check.py, not shipped. Exit 1 on any difference.
using System;
using System.Collections.Generic;
using System.IO;

public static class CheckCamps
{
    static double Turn(double a)
    {
        a = a % (2 * Math.PI);
        if (a > Math.PI) a -= 2 * Math.PI;
        if (a < -Math.PI) a += 2 * Math.PI;
        return a;
    }

    public static int Main(string[] args)
    {
        string pack = args[0];
        var pieces = CampLayout.PiecesFromManifest(File.ReadAllText(Path.Combine(pack, "manifest.json")));
        var styles = CampLayout.StylesFromJson(File.ReadAllText(Path.Combine(pack, "Camps", "styles.json")));
        int camps = 0, bad = 0;
        foreach (var path in Directory.GetFiles(Path.Combine(pack, "Camps"), "*.json"))
        {
            if (Path.GetFileName(path) == "styles.json") continue;
            camps++;
            var want = (Dictionary<string, object>)CampLayout.Json.Parse(File.ReadAllText(path));
            var got = CampLayout.Layout(pieces, styles[(string)want["style"]], (int)(double)want["heads"],
                (string)want["formation"], (double)want["gap"]);
            var recs = (List<object>)want["records"];
            var problems = new List<string>();
            if (got.Records.Count != recs.Count)
                problems.Add(got.Records.Count + " pieces, the file has " + recs.Count);
            for (int i = 0; i < Math.Min(got.Records.Count, recs.Count); i++)
            {
                var w = (Dictionary<string, object>)recs[i];
                var g = got.Records[i];
                if (g.Id != (string)w["id"] || g.Piece != (string)w["piece"])
                    problems.Add("piece " + i + " is " + g.Id + " " + g.Piece + ", the file has " + w["id"] + " " + w["piece"]);
                else if (Math.Abs(g.X - (double)w["x"]) > 0.002 || Math.Abs(g.Z - (double)w["z"]) > 0.002 ||
                         Math.Abs(Turn(g.Ry - (double)w["ry"])) > 1e-4)
                    problems.Add(g.Id + " at " + g.X + ", " + g.Z + ", " + g.Ry + "; the file has " + w["x"] + ", " + w["z"] + ", " + w["ry"]);
            }
            if (got.Short.Count != ((List<object>)want["short"]).Count) problems.Add("not placed: " + string.Join(", ", got.Short.ToArray()));
            if (got.Overlaps != 0) problems.Add(got.Overlaps + " overlaps");
            if (problems.Count > 0)
            {
                bad++;
                foreach (var p in problems) Console.WriteLine("FAIL " + Path.GetFileName(path) + ": " + p);
            }
        }
        Console.WriteLine("check_camps (C#): " + camps + " camps laid out again, " + bad + " differ");
        return bad > 0 || camps == 0 ? 1 : 0;
    }
}
