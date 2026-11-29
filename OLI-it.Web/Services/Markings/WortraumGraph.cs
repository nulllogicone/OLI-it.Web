using System.Collections.Concurrent;
using System.Globalization;
using System.Text;
using OLI_it.Web.Models;

namespace OLI_it.Web.Services.Markings;

/// <summary>
/// Read-only view of the Wortraum vocabulary graph used to validate and present marking coordinates.
/// Navigation follows the legacy editor (AjaxWortraumControl.MakeWeiterKnoten/MakeWeiterZweig):
/// a Knoten with an onward Baum opens that Baum with itself as anchor, otherwise it opens its onward Netz;
/// a Zweig prefers its onward Netz (new anchors) over its onward Baum (same anchor).
/// No transitive matching is inferred from this graph; it only answers which coordinates exist.
/// </summary>
public sealed class WortraumGraph
{
    public static readonly Guid RootNetzGuid = Guid.Parse("76035F19-F4AE-4D58-A388-4BBC72C51CEF");

    private readonly ConcurrentDictionary<Guid, IReadOnlySet<Guid>> _reachable = new();
    private readonly Lazy<IReadOnlyDictionary<Guid, IReadOnlyList<Guid>>> _anchorsByBaum;

    public WortraumGraph(IReadOnlyDictionary<Guid, Netz> netze, IReadOnlyDictionary<Guid, Baum> baums)
    {
        Netze = netze;
        Baums = baums;
        Knoten = netze.Values.SelectMany(n => n.Knotens).GroupBy(k => k.KnotenGuid).ToDictionary(g => g.Key, g => g.First());
        Zweige = baums.Values.SelectMany(b => b.Zweigs).GroupBy(z => z.ZweigGuid).ToDictionary(g => g.Key, g => g.First());
        _anchorsByBaum = new(BuildAnchorIndex);
    }

    public IReadOnlyDictionary<Guid, Netz> Netze { get; }
    public IReadOnlyDictionary<Guid, Baum> Baums { get; }
    public IReadOnlyDictionary<Guid, Knoten> Knoten { get; }
    public IReadOnlyDictionary<Guid, Zweig> Zweige { get; }

    /// <summary>Bäume reachable from an anchor Knoten without passing through another Netz.</summary>
    public IReadOnlySet<Guid> ReachableBaums(Guid anchorKnoten) => _reachable.GetOrAdd(anchorKnoten, k =>
    {
        var result = new HashSet<Guid>();
        if (!Knoten.TryGetValue(k, out var knoten) || knoten.WeiterBaumGuid is not { } start) return result;
        var queue = new Queue<Guid>([start]);
        while (queue.Count > 0)
        {
            var baumGuid = queue.Dequeue();
            if (!result.Add(baumGuid) || !Baums.TryGetValue(baumGuid, out var baum)) continue;
            foreach (var zweig in baum.Zweigs)
                if (zweig.WeiterNetzGuid is null && zweig.WeiterBaumGuid is { } next) queue.Enqueue(next);
        }
        return result;
    });

    /// <summary>True when the legacy navigation can reach this Zweig from this anchor Knoten.</summary>
    public bool IsReachable(Guid anchorKnoten, Guid zweig) =>
        Zweige.TryGetValue(zweig, out var z) && ReachableBaums(anchorKnoten).Contains(z.BaumGuid);

    /// <summary>All anchor Knoten from which a Baum can be reached. A reused Baum has several.</summary>
    public IReadOnlyList<Guid> AnchorsFor(Guid baumGuid) =>
        _anchorsByBaum.Value.TryGetValue(baumGuid, out var anchors) ? anchors : [];

    public string NetzName(Guid id) => Netze.TryGetValue(id, out var n) ? n.Netz1 : "Unknown Netz";
    public string KnotenName(Guid id) => Knoten.TryGetValue(id, out var k) ? k.Knoten1 : "Unknown Knoten";
    public string BaumName(Guid id) => Baums.TryGetValue(id, out var b) ? b.Baum1 : "Unknown Baum";
    public string ZweigName(Guid id) => Zweige.TryGetValue(id, out var z) ? z.Zweig1 : "Unknown Zweig";

    /// <summary>
    /// Finds markable coordinates by name. A Zweig hit is listed once per anchor Knoten,
    /// because the same Zweig under two anchors is two different coordinates.
    /// </summary>
    public IReadOnlyList<CoordinateHit> Search(string? query, int limit = 40)
    {
        var needle = Normalize(query);
        if (needle.Length < 2) return [];

        var hits = new List<CoordinateHit>();
        foreach (var k in Knoten.Values.Where(k => k.WeiterBaumGuid is null && Normalize(k.Knoten1).Contains(needle)))
            hits.Add(new CoordinateHit(k.NetzGuid, k.KnotenGuid, null, null, NetzName(k.NetzGuid), k.Knoten1, null, null));

        foreach (var z in Zweige.Values.Where(z => Normalize(z.Zweig1).Contains(needle)))
            foreach (var anchor in AnchorsFor(z.BaumGuid))
            {
                var k = Knoten[anchor];
                hits.Add(new CoordinateHit(k.NetzGuid, k.KnotenGuid, z.BaumGuid, z.ZweigGuid,
                    NetzName(k.NetzGuid), k.Knoten1, BaumName(z.BaumGuid), z.Zweig1));
            }

        return hits
            .OrderBy(h => Normalize(h.Label).StartsWith(needle) ? 0 : 1)
            .ThenBy(h => h.Label, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(h => h.NetzName, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(h => h.KnotenName, StringComparer.CurrentCultureIgnoreCase)
            .Take(limit)
            .ToList();
    }

    private IReadOnlyDictionary<Guid, IReadOnlyList<Guid>> BuildAnchorIndex()
    {
        var index = new Dictionary<Guid, List<Guid>>();
        foreach (var k in Knoten.Values.Where(k => k.WeiterBaumGuid is not null))
            foreach (var baum in ReachableBaums(k.KnotenGuid))
            {
                if (!index.TryGetValue(baum, out var list)) index[baum] = list = [];
                list.Add(k.KnotenGuid);
            }
        return index.ToDictionary(e => e.Key, e => (IReadOnlyList<Guid>)e.Value);
    }

    private static string Normalize(string? value)
    {
        if (string.IsNullOrWhiteSpace(value)) return string.Empty;
        var decomposed = value.Trim().ToLowerInvariant().Normalize(NormalizationForm.FormD);
        var sb = new StringBuilder(decomposed.Length);
        foreach (var c in decomposed)
            if (CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark) sb.Append(c);
        return sb.ToString().Normalize(NormalizationForm.FormC);
    }
}

/// <summary>A markable coordinate: a Knoten alone, or a Zweig with its anchor Knoten.</summary>
public sealed record CoordinateHit(Guid NetzGuid, Guid KnotenGuid, Guid? BaumGuid, Guid? ZweigGuid,
    string NetzName, string KnotenName, string? BaumName, string? ZweigName)
{
    public bool IsBranch => ZweigGuid is not null;
    public string Label => ZweigName ?? KnotenName;
}

/// <summary>Builds and reuses one <see cref="WortraumGraph"/> per cached vocabulary snapshot.</summary>
public sealed class WortraumGraphService(WortraumCacheService cache)
{
    private volatile WortraumGraph? _graph;

    public async Task<WortraumGraph> GetAsync()
    {
        var (netze, baums) = await cache.GetAllWortraumDataAsync();
        var current = _graph;
        if (current is not null && ReferenceEquals(current.Netze, netze) && ReferenceEquals(current.Baums, baums)) return current;
        return _graph = new WortraumGraph(netze, baums);
    }
}
