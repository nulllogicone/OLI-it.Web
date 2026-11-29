using Microsoft.AspNetCore.Mvc;
using OLI_it.Web.Services.Markings;

namespace OLI_it.Web.Endpoints;

/// <summary>
/// Public, read-only vocabulary browsing for the marking explorer. Opening an item never writes;
/// marking is a separate, explicit, owner-only POST on the Code or Angler page.
/// </summary>
public static class MarkingEndpoints
{
    public static void MapMarkingEndpoints(this IEndpointRouteBuilder app)
    {
        app.MapGet("/markings/wortraum", BrowseAsync);
    }

    private static async Task<IResult> BrowseAsync(
        [FromQuery] string kind, [FromQuery] Guid owner, [FromQuery] string type, [FromQuery] Guid? guid, [FromQuery] Guid? anchor,
        MarkingService markings, WortraumGraphService graphs, HttpContext http, CancellationToken ct)
    {
        if (!Enum.TryParse<MarkingKind>(kind, ignoreCase: true, out var markingKind)) return Results.BadRequest();

        var graph = await graphs.GetAsync();
        var profile = await markings.LoadAsync(markingKind, owner, MarkingService.StammOf(http.User), ct);
        var rows = profile.Rows.ToList();

        if (type is "root" or "netz")
        {
            var netzGuid = type == "root" ? WortraumGraph.RootNetzGuid : guid ?? Guid.Empty;
            if (!graph.Netze.TryGetValue(netzGuid, out var netz)) return Results.NotFound();
            var items = netz.Knotens.OrderBy(k => k.Knoten1, StringComparer.CurrentCultureIgnoreCase).Select(k => new ExplorerItem(
                Kind: "knoten",
                Guid: k.KnotenGuid,
                Anchor: k.KnotenGuid,
                Name: k.Knoten1,
                Description: k.Beschreibung,
                Context: netz.Netz1,
                Markable: k.WeiterBaumGuid is null,
                Opens: k.WeiterBaumGuid is not null ? "baum" : k.WeiterNetzGuid is not null ? "netz" : null,
                OpensGuid: k.WeiterBaumGuid ?? k.WeiterNetzGuid,
                OpensName: k.WeiterBaumGuid is { } b ? graph.BaumName(b) : k.WeiterNetzGuid is { } n ? graph.NetzName(n) : null,
                Marks: rows.Where(r => r.KnotenGuid == k.KnotenGuid && !r.IsBranch).Select(Mark).ToList(),
                MarkedInside: k.WeiterBaumGuid is not null
                    ? rows.Count(r => r.KnotenGuid == k.KnotenGuid && r.IsBranch)
                    : k.WeiterNetzGuid is { } wn ? rows.Count(r => r.NetzGuid == wn) : 0)).ToList();
            return Results.Json(new { title = netz.Netz1, items }, JsonOptions);
        }

        if (type == "baum" && guid is { } baumGuid && anchor is { } anchorKnoten)
        {
            if (!graph.Baums.TryGetValue(baumGuid, out var baum) || !graph.ReachableBaums(anchorKnoten).Contains(baumGuid))
                return Results.NotFound();
            var items = baum.Zweigs.OrderBy(z => z.Zweig1, StringComparer.CurrentCultureIgnoreCase).Select(z => new ExplorerItem(
                Kind: "zweig",
                Guid: z.ZweigGuid,
                Anchor: anchorKnoten,
                Name: z.Zweig1,
                Description: null,
                Context: $"{baum.Baum1} · via {graph.KnotenName(anchorKnoten)}",
                Markable: true,
                Opens: z.WeiterNetzGuid is not null ? "netz" : z.WeiterBaumGuid is not null ? "baum" : null,
                OpensGuid: z.WeiterNetzGuid ?? z.WeiterBaumGuid,
                OpensName: z.WeiterNetzGuid is { } n ? graph.NetzName(n) : z.WeiterBaumGuid is { } b ? graph.BaumName(b) : null,
                Marks: rows.Where(r => r.KnotenGuid == anchorKnoten && r.ZweigGuid == z.ZweigGuid).Select(Mark).ToList(),
                MarkedInside: z.WeiterNetzGuid is { } wn ? rows.Count(r => r.NetzGuid == wn)
                    : z.WeiterBaumGuid is { } wb ? rows.Count(r => r.KnotenGuid == anchorKnoten && r.BaumGuid == wb) : 0)).ToList();
            return Results.Json(new { title = baum.Baum1, items }, JsonOptions);
        }

        return Results.BadRequest();
    }

    private static object Mark(MarkingRow r) => new { weight = r.Weight, verb = MarkingWeights.VerbName(r.Verb), meaning = r.Meaning };

    private static readonly System.Text.Json.JsonSerializerOptions JsonOptions = new(System.Text.Json.JsonSerializerDefaults.Web);

    private sealed record ExplorerItem(string Kind, Guid Guid, Guid Anchor, string Name, string? Description, string Context,
        bool Markable, string? Opens, Guid? OpensGuid, string? OpensName, IReadOnlyList<object> Marks, int MarkedInside);
}
