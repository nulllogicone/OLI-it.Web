using System.Data;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Data;
using OLI_it.Web.Models;

namespace OLI_it.Web.Services.Markings;

/// <summary>
/// Reads and writes Wortraum markings of a Code (oli.Ringe) or an Angler (oli.Löcher).
/// Reads are public. Every write re-checks ownership against the database:
/// a Code may be changed only by the author (Wurzeln.StammZust = 1) of its PostIt,
/// an Angler only by the Stamm that owns it. Rows are addressed by their own identity,
/// so duplicates and unusual rows are never normalized as a side effect. Writes never run Fischen.
/// </summary>
public sealed class MarkingService(OliItDbContext db, WortraumGraphService graphs, ILogger<MarkingService> logger)
{
    public static Guid? StammOf(ClaimsPrincipal? user) =>
        user?.Identity?.IsAuthenticated == true &&
        Guid.TryParse(user.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : null;

    /// <summary>Server-side ownership check from authoritative relationships. Never trusts client owner IDs.</summary>
    public async Task<bool> CanEditAsync(MarkingKind kind, Guid ownerId, Guid? stammGuid, CancellationToken ct = default)
    {
        if (stammGuid is not { } stamm) return false;
        return kind switch
        {
            MarkingKind.Code => await db.Codes.AsNoTracking()
                .Where(c => c.CodeGuid == ownerId)
                .AnyAsync(c => db.Wurzelns.Any(w => w.PostItGuid == c.PostItGuid && w.StammZust == 1 && w.StammGuid == stamm), ct),
            MarkingKind.Angler => await db.Anglers.AsNoTracking()
                .AnyAsync(a => a.AnglerGuid == ownerId && a.StammGuid == stamm, ct),
            _ => false
        };
    }

    public async Task<MarkingProfile> LoadAsync(MarkingKind kind, Guid ownerId, Guid? stammGuid, CancellationToken ct = default)
    {
        var graph = await graphs.GetAsync();
        var raw = await LoadRawAsync(kind, ownerId, ct);
        var rows = raw.Select(r => Describe(r, graph, kind)).ToList();

        var duplicates = raw.GroupBy(r => (r.Knoten, r.Baum, r.Zweig)).Where(g => g.Count() > 1).SelectMany(g => g).Select(r => r.Id).ToHashSet();
        foreach (var row in rows.Where(r => duplicates.Contains(r.RowGuid)))
            row.Notes.Add("Duplicate coordinate: another row stores the same Knoten and Zweig. Each row is kept and edited separately.");

        var groups = rows
            .GroupBy(r => r.NetzGuid)
            .Select(n => new MarkingNetzGroup(n.Key, n.First().NetzName, n
                .GroupBy(r => r.KnotenGuid)
                .Select(k => new MarkingKnotenGroup(k.Key, k.First().KnotenName, k
                    .OrderBy(r => r.IsBranch ? 1 : 0)
                    .ThenBy(r => r.BaumName, StringComparer.CurrentCultureIgnoreCase)
                    .ThenBy(r => r.ZweigName, StringComparer.CurrentCultureIgnoreCase)
                    .ToList()))
                .OrderBy(k => k.KnotenName, StringComparer.CurrentCultureIgnoreCase)
                .ToList()))
            .OrderBy(n => n.NetzName, StringComparer.CurrentCultureIgnoreCase)
            .ToList();

        return new MarkingProfile(kind, ownerId, groups, rows.Count, await CanEditAsync(kind, ownerId, stammGuid, ct));
    }

    public async Task<MarkingResult> AddAsync(MarkingKind kind, Guid ownerId, Guid? stammGuid, Guid knotenGuid, Guid? zweigGuid, CancellationToken ct = default)
    {
        if (!await CanEditAsync(kind, ownerId, stammGuid, ct)) return Forbidden(kind, ownerId, stammGuid, "add");

        var knoten = await db.Knotens.AsNoTracking().SingleOrDefaultAsync(k => k.KnotenGuid == knotenGuid, ct);
        if (knoten is null) return MarkingResult.Invalid("That Knoten does not exist.");

        Zweig? zweig = null;
        if (zweigGuid is { } zg)
        {
            zweig = await db.Zweigs.AsNoTracking().SingleOrDefaultAsync(z => z.ZweigGuid == zg, ct);
            if (zweig is null) return MarkingResult.Invalid("That Zweig does not exist.");
            var graph = await graphs.GetAsync();
            if (!graph.IsReachable(knotenGuid, zg))
                return MarkingResult.Invalid($"Zweig \"{zweig.Zweig1}\" cannot be reached from Knoten \"{knoten.Knoten1}\". A Zweig is always saved with the Knoten it was reached from.");
        }
        else if (knoten.WeiterBaumGuid is not null)
        {
            return MarkingResult.Invalid($"Knoten \"{knoten.Knoten1}\" opens a Baum. As in the legacy editor, mark one of its Zweige instead.");
        }

        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        var exists = kind == MarkingKind.Code
            ? await db.Ringes.AnyAsync(r => r.CodeGuid == ownerId && r.KnotenGuid == knotenGuid && r.ZweigGuid == zweigGuid, ct)
            : await db.Löchers.AnyAsync(l => l.AnglerGuid == ownerId && l.KnotenGuid == knotenGuid && l.ZweigGuid == zweigGuid, ct);
        if (exists) return MarkingResult.Unchanged("This coordinate is already marked. Change its weight in the list instead.");

        var rowId = Guid.NewGuid();
        if (kind == MarkingKind.Code)
        {
            db.Ringes.Add(new Ringe
            {
                RingGuid = rowId, CodeGuid = ownerId, NetzGuid = knoten.NetzGuid, KnotenGuid = knoten.KnotenGuid,
                BaumGuid = zweig?.BaumGuid, ZweigGuid = zweig?.ZweigGuid, Olis = knoten.VgbOlis, Get = knoten.VgbGet
            });
        }
        else
        {
            db.Löchers.Add(new Löcher
            {
                LochGuid = rowId, AnglerGuid = ownerId, NetzGuid = knoten.NetzGuid, KnotenGuid = knoten.KnotenGuid,
                BaumGuid = zweig?.BaumGuid, ZweigGuid = zweig?.ZweigGuid, Ilos = knoten.VgbIlos, Fit = knoten.VgbFit
            });
        }
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);

        var (verb, attribute) = kind == MarkingKind.Code ? (knoten.VgbOlis, knoten.VgbGet) : (knoten.VgbIlos, knoten.VgbFit);
        logger.LogInformation("Stamm {Stamm} added {Kind} marking {Row} on {Owner}: Knoten {Knoten}, Zweig {Zweig}, weights {Verb}/{Attribute}",
            stammGuid, kind, rowId, ownerId, knotenGuid, zweigGuid, verb, attribute);
        var label = zweig?.Zweig1 ?? knoten.Knoten1;
        return MarkingResult.Ok($"Marked \"{label}\" with the Knoten default {MarkingWeights.Format(verb, attribute)}.", rowId);
    }

    public async Task<MarkingResult> UpdateAsync(MarkingKind kind, Guid ownerId, Guid? stammGuid, Guid rowGuid, string? weight, CancellationToken ct = default)
    {
        if (!await CanEditAsync(kind, ownerId, stammGuid, ct)) return Forbidden(kind, ownerId, stammGuid, "update");
        if (!MarkingWeights.TryParse(weight, out var verb, out var attribute))
            return MarkingResult.Invalid($"Choose one of the supported weights: {string.Join(", ", MarkingWeights.Options)}.");

        if (kind == MarkingKind.Code)
        {
            var ring = await db.Ringes.SingleOrDefaultAsync(r => r.RingGuid == rowGuid && r.CodeGuid == ownerId, ct);
            if (ring is null) return MarkingResult.NotFound();
            if (ring.Olis == verb && ring.Get == attribute) return MarkingResult.Unchanged("The weight was already " + weight + ".");
            logger.LogInformation("Stamm {Stamm} changed Ring {Row} on Code {Owner} from {OldVerb}/{OldAttribute} to {Verb}/{Attribute}",
                stammGuid, rowGuid, ownerId, ring.Olis, ring.Get, verb, attribute);
            ring.Olis = verb;
            ring.Get = attribute;
        }
        else
        {
            var loch = await db.Löchers.SingleOrDefaultAsync(l => l.LochGuid == rowGuid && l.AnglerGuid == ownerId, ct);
            if (loch is null) return MarkingResult.NotFound();
            if (loch.Ilos == verb && loch.Fit == attribute) return MarkingResult.Unchanged("The weight was already " + weight + ".");
            logger.LogInformation("Stamm {Stamm} changed Loch {Row} on Angler {Owner} from {OldVerb}/{OldAttribute} to {Verb}/{Attribute}",
                stammGuid, rowGuid, ownerId, loch.Ilos, loch.Fit, verb, attribute);
            loch.Ilos = verb;
            loch.Fit = attribute;
        }

        await db.SaveChangesAsync(ct);
        return MarkingResult.Ok($"Saved weight {weight}.", rowGuid);
    }

    public async Task<MarkingResult> RemoveAsync(MarkingKind kind, Guid ownerId, Guid? stammGuid, Guid rowGuid, CancellationToken ct = default)
    {
        if (!await CanEditAsync(kind, ownerId, stammGuid, ct)) return Forbidden(kind, ownerId, stammGuid, "remove");

        if (kind == MarkingKind.Code)
        {
            var ring = await db.Ringes.SingleOrDefaultAsync(r => r.RingGuid == rowGuid && r.CodeGuid == ownerId, ct);
            if (ring is null) return MarkingResult.NotFound();
            db.Ringes.Remove(ring);
        }
        else
        {
            var loch = await db.Löchers.SingleOrDefaultAsync(l => l.LochGuid == rowGuid && l.AnglerGuid == ownerId, ct);
            if (loch is null) return MarkingResult.NotFound();
            db.Löchers.Remove(loch);
        }

        await db.SaveChangesAsync(ct);
        logger.LogInformation("Stamm {Stamm} removed {Kind} marking {Row} on {Owner}", stammGuid, kind, rowGuid, ownerId);
        return MarkingResult.Ok("Removed the marking.", rowGuid);
    }

    private MarkingResult Forbidden(MarkingKind kind, Guid ownerId, Guid? stammGuid, string action)
    {
        logger.LogWarning("Rejected {Action} of {Kind} marking on {Owner} by Stamm {Stamm}: not the owner", action, kind, ownerId, stammGuid);
        return MarkingResult.Forbidden();
    }

    private async Task<List<RawRow>> LoadRawAsync(MarkingKind kind, Guid ownerId, CancellationToken ct) => kind == MarkingKind.Code
        ? await db.Ringes.AsNoTracking().Where(r => r.CodeGuid == ownerId)
            .Select(r => new RawRow(r.RingGuid, r.NetzGuid, r.KnotenGuid, r.BaumGuid, r.ZweigGuid, r.Olis, r.Get)).ToListAsync(ct)
        : await db.Löchers.AsNoTracking().Where(l => l.AnglerGuid == ownerId)
            .Select(l => new RawRow(l.LochGuid, l.NetzGuid, l.KnotenGuid, l.BaumGuid, l.ZweigGuid, l.Ilos, l.Fit)).ToListAsync(ct);

    private static MarkingRow Describe(RawRow r, WortraumGraph graph, MarkingKind kind)
    {
        var notes = new List<string>();
        graph.Knoten.TryGetValue(r.Knoten, out var knoten);
        if (knoten is null) notes.Add("Unknown Knoten: the stored Knoten is not in the vocabulary.");
        else if (knoten.NetzGuid != r.Netz) notes.Add("The stored Netz is not the Netz of this Knoten.");

        if (r.Baum is null != r.Zweig is null)
            notes.Add("Only one of the branch fields is stored (Baum or Zweig). Matching treats this row unusually.");
        if (r.Zweig is { } zweigGuid)
        {
            if (!graph.Zweige.TryGetValue(zweigGuid, out var zweig)) notes.Add("Unknown Zweig: the stored Zweig is not in the vocabulary.");
            else
            {
                if (zweig.BaumGuid != r.Baum) notes.Add("The stored Baum is not the Baum of this Zweig.");
                if (knoten is not null && !graph.IsReachable(r.Knoten, zweigGuid))
                    notes.Add("This Zweig is not reachable from the stored anchor Knoten in the current vocabulary.");
            }
        }
        if (!MarkingWeights.IsOffered(r.Verb, r.Attribute))
            notes.Add($"Non-standard weight {r.Verb}/{r.Attribute}. It is shown as stored and only changes if the owner picks a supported weight.");

        // Not an error: presets (ShortCuts) and older data contain these, but the tree editor never creates them.
        string? info = r.Zweig is null && knoten?.WeiterBaumGuid is not null
            ? "Marks the Knoten itself although it opens a Baum. The tree editor does not create such rows (they come from presets or older data); matching treats it as a node-level row."
            : null;

        return new MarkingRow(r.Id, r.Netz, r.Knoten, r.Baum, r.Zweig, r.Verb, r.Attribute,
            graph.NetzName(knoten?.NetzGuid ?? r.Netz), graph.KnotenName(r.Knoten),
            r.Baum is { } b ? graph.BaumName(b) : null, r.Zweig is { } z ? graph.ZweigName(z) : null,
            MarkingWeights.Summary(r.Verb, r.Attribute, kind, r.Zweig is not null), notes, info);
    }

    private sealed record RawRow(Guid Id, Guid Netz, Guid Knoten, Guid? Baum, Guid? Zweig, int Verb, int Attribute);
}

public sealed record MarkingRow(Guid RowGuid, Guid NetzGuid, Guid KnotenGuid, Guid? BaumGuid, Guid? ZweigGuid,
    int Verb, int Attribute, string NetzName, string KnotenName, string? BaumName, string? ZweigName,
    string Meaning, List<string> Notes, string? Info = null)
{
    public bool IsBranch => ZweigGuid is not null;
    public bool IsOffered => MarkingWeights.IsOffered(Verb, Attribute);
    public string Weight => MarkingWeights.Format(Verb, Attribute);
}

public sealed record MarkingKnotenGroup(Guid KnotenGuid, string KnotenName, IReadOnlyList<MarkingRow> Rows)
{
    public bool HasNodeAndBranchRows => Rows.Any(r => r.IsBranch) && Rows.Any(r => !r.IsBranch);
}

public sealed record MarkingNetzGroup(Guid NetzGuid, string NetzName, IReadOnlyList<MarkingKnotenGroup> Knoten);

public sealed record MarkingProfile(MarkingKind Kind, Guid OwnerGuid, IReadOnlyList<MarkingNetzGroup> Groups, int Count, bool CanEdit)
{
    public IEnumerable<MarkingRow> Rows => Groups.SelectMany(g => g.Knoten).SelectMany(k => k.Rows);
}

public enum MarkingStatus { Ok, Unchanged, Invalid, NotFound, Forbidden }

public sealed record MarkingResult(MarkingStatus Status, string Message, Guid? RowGuid = null)
{
    public static MarkingResult Ok(string message, Guid row) => new(MarkingStatus.Ok, message, row);
    public static MarkingResult Unchanged(string message) => new(MarkingStatus.Unchanged, message);
    public static MarkingResult Invalid(string message) => new(MarkingStatus.Invalid, message);
    public static MarkingResult NotFound() => new(MarkingStatus.NotFound, "That marking does not belong to this profile.");
    public static MarkingResult Forbidden() => new(MarkingStatus.Forbidden, "Only the owner can change these markings.");
}
