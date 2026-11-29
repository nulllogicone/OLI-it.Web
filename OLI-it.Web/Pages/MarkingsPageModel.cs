using System.Data;
using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Data;
using OLI_it.Web.Models;
using OLI_it.Web.Services;

namespace OLI_it.Web.Pages;

public abstract class MarkingsPageModel(OliItDbContext db, WortraumCacheService vocabulary) : PageModel
{
    protected abstract bool IsAngler { get; }
    public MarkingsView? Markings { get; private set; }

    private Guid? UserId => User.Identity?.IsAuthenticated == true &&
        Guid.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ? id : null;

    private Task<bool> IsOwnerAsync(Guid id)
    {
        if (UserId is not Guid user)
            return Task.FromResult(false);

        return IsAngler
            ? db.Anglers.AnyAsync(a => a.AnglerGuid == id && a.StammGuid == user)
            : db.Wurzelns.AnyAsync(w => w.PostItGuid == id && w.StammGuid == user && w.StammZust == 1);
    }

    protected async Task LoadMarkingsAsync(Guid id)
    {
        var targets = IsAngler ? new List<Guid> { id } : await db.Codes
            .Where(c => c.PostItGuid == id).OrderByDescending(c => c.Gescannt)
            .ThenBy(c => c.CodeGuid).Select(c => c.CodeGuid).ToListAsync();
        var rows = IsAngler
            ? await db.Löchers.Where(r => r.AnglerGuid == id)
                .Select(r => new MarkingRow(r.LochGuid, id, r.NetzGuid, r.KnotenGuid, r.BaumGuid, r.ZweigGuid, r.Ilos, r.Fit)).ToListAsync()
            : await db.Ringes.Where(r => targets.Contains(r.CodeGuid))
                .Select(r => new MarkingRow(r.RingGuid, r.CodeGuid, r.NetzGuid, r.KnotenGuid, r.BaumGuid, r.ZweigGuid, r.Olis, r.Get)).ToListAsync();

        var (netze, baums) = await vocabulary.GetAllWortraumDataAsync();
        var groups = rows.ToLookup(r => (r.Target, r.Netz, r.Knoten, r.Baum, r.Zweig));
        foreach (var row in rows)
        {
            var netz = netze.GetValueOrDefault(row.Netz);
            var knoten = netz?.Knotens.FirstOrDefault(k => k.KnotenGuid == row.Knoten);
            var baum = row.Baum is Guid b ? baums.GetValueOrDefault(b) : null;
            var zweig = baum?.Zweigs.FirstOrDefault(z => z.ZweigGuid == row.Zweig);
            row.Label = $"Netz {netz?.Netz1 ?? row.Netz.ToString()} / Knoten {knoten?.Knoten1 ?? row.Knoten.ToString()}";
            if (row.Baum.HasValue || row.Zweig.HasValue)
                row.Label += $" / Baum {baum?.Baum1 ?? row.Baum?.ToString() ?? "missing"} / Zweig {zweig?.Zweig1 ?? row.Zweig?.ToString() ?? "missing"}";
            row.CanEdit = knoten != null && (row.Baum == null && row.Zweig == null || zweig != null &&
                ReachableBranches(knoten, baums).Any(z => z.ZweigGuid == zweig.ZweigGuid)) &&
                WeightOptions.Contains(row.Weight) && groups[(row.Target, row.Netz, row.Knoten, row.Baum, row.Zweig)].Count() == 1;
        }

        var owner = await IsOwnerAsync(id);
        var target = QueryGuid("markTarget");
        var netzChoice = QueryGuid("markNetz");
        var nodeChoice = QueryGuid("markKnoten");
        var selectedNetz = netzChoice is Guid netzId ? netze.GetValueOrDefault(netzId) : null;
        var anchor = selectedNetz?.Knotens.FirstOrDefault(k => k.KnotenGuid == nodeChoice);
        Markings = new MarkingsView(id, IsAngler, owner, targets, rows.OrderBy(r => r.Label).ToList(),
            owner && target.HasValue && targets.Contains(target.Value) ? target : null,
            owner ? netze.Values.OrderBy(n => n.Netz1).ToList() : [],
            selectedNetz, anchor, owner && anchor != null ? ReachableBranches(anchor, baums)
                .OrderBy(z => z.Baum.Baum1).ThenBy(z => z.Zweig1).ToList() : []);
    }

    private Guid? QueryGuid(string key) => Guid.TryParse(Request.Query[key], out var value) ? value : null;

    private static IEnumerable<Zweig> ReachableBranches(Knoten anchor, Dictionary<Guid, Baum> baums)
    {
        var pending = new Queue<Guid>();
        var visited = new HashSet<Guid>();
        if (anchor.WeiterBaumGuid is Guid first)
            pending.Enqueue(first);

        while (pending.TryDequeue(out var id))
        {
            if (!visited.Add(id) || !baums.TryGetValue(id, out var baum))
                continue;

            foreach (var branch in baum.Zweigs)
            {
                yield return branch;
                if (branch.WeiterNetzGuid == null && branch.WeiterBaumGuid is Guid next)
                    pending.Enqueue(next);
            }
        }
    }

    public static IReadOnlyList<string> WeightOptions { get; } = ["33", "32", "22", "20", "10"];

    public async Task<IActionResult> OnPostMarkingAsync([FromRoute] Guid id, Guid target, Guid? rowId,
        Guid? knoten, Guid? zweig, string? weight, string? operation, Guid? stamm)
    {
        if (UserId == null)
            return Unauthorized();

        await using var transaction = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
        if (!await IsOwnerAsync(id))
            return StatusCode(403);
        if (IsAngler ? target != id : !await db.Codes.AnyAsync(c => c.CodeGuid == target && c.PostItGuid == id))
            return NotFound();
        if (!ModelState.IsValid || operation is not ("add" or "save" or "remove") ||
            operation != "remove" && !WeightOptions.Contains(weight ?? ""))
            return BadRequest("Choose a supported weight pair and action.");

        var rings = db.Ringes.Where(r => r.CodeGuid == target);
        var holes = db.Löchers.Where(r => r.AnglerGuid == target);
        var ring = !IsAngler && operation != "add" ? await rings.SingleOrDefaultAsync(r => r.RingGuid == rowId) : null;
        var hole = IsAngler && operation != "add" ? await holes.SingleOrDefaultAsync(r => r.LochGuid == rowId) : null;
        if (operation != "add" && ring == null && hole == null)
            return NotFound();

        var nodeId = ring?.KnotenGuid ?? hole?.KnotenGuid ?? knoten;
        var branchId = operation == "add" ? zweig : ring?.ZweigGuid ?? hole?.ZweigGuid;
        var anchor = await db.Knotens.SingleOrDefaultAsync(k => k.KnotenGuid == nodeId);
        if (anchor == null)
            return new ConflictObjectResult("The anchor Knoten is unavailable.");

        Guid? baumId = null;
        if (branchId is Guid branch)
        {
            // Read current topology in the same transaction as the write.
            var baums = await db.Baums.Include(b => b.Zweigs).ToDictionaryAsync(b => b.BaumGuid);
            var selected = ReachableBranches(anchor, baums).FirstOrDefault(z => z.ZweigGuid == branch);
            if (selected == null)
                return new ConflictObjectResult("The Zweig is unreachable from this anchor.");
            baumId = selected.BaumGuid;
        }

        if (operation != "add")
        {
            var saved = ring != null ? $"{ring.Olis}:{ring.Get}" : $"{hole!.Ilos}:{hole.Fit}";
            if ((ring?.NetzGuid ?? hole!.NetzGuid) != anchor.NetzGuid ||
                (ring?.BaumGuid ?? hole?.BaumGuid) != baumId ||
                !WeightOptions.Any(w => $"{w[0]}:{w[1]}" == saved))
                return new ConflictObjectResult("This marking has unusual saved coordinates or weights and needs review.");
        }

        var count = IsAngler
            ? await holes.CountAsync(r => r.NetzGuid == anchor.NetzGuid && r.KnotenGuid == nodeId && r.BaumGuid == baumId && r.ZweigGuid == branchId)
            : await rings.CountAsync(r => r.NetzGuid == anchor.NetzGuid && r.KnotenGuid == nodeId && r.BaumGuid == baumId && r.ZweigGuid == branchId);
        if (count != (operation == "add" ? 0 : 1))
            return new ConflictObjectResult("A marking already exists at this coordinate, or duplicate rows need review.");

        if (operation == "remove")
        {
            if (ring != null) db.Ringes.Remove(ring);
            else db.Löchers.Remove(hole!);
        }
        else
        {
            int verb = weight![0] - '0', threshold = weight[1] - '0';
            if (ring != null)
            {
                ring.Olis = verb;
                ring.Get = threshold;
            }
            else if (hole != null)
            {
                hole.Ilos = verb;
                hole.Fit = threshold;
            }
            else if (IsAngler)
                db.Löchers.Add(new Löcher { LochGuid = Guid.NewGuid(), AnglerGuid = target, NetzGuid = anchor.NetzGuid,
                    KnotenGuid = anchor.KnotenGuid, BaumGuid = baumId, ZweigGuid = branchId, Ilos = verb, Fit = threshold });
            else
                db.Ringes.Add(new Ringe { RingGuid = Guid.NewGuid(), CodeGuid = target, NetzGuid = anchor.NetzGuid,
                    KnotenGuid = anchor.KnotenGuid, BaumGuid = baumId, ZweigGuid = branchId, Olis = verb, Get = threshold });
        }

        await db.SaveChangesAsync();
        await transaction.CommitAsync();
        TempData["MarkingStatus"] = operation == "remove" ? "Marking removed." : "Marking saved.";
        return RedirectToPage(null, null, new { id, stamm }, "wortraum-markings");
    }
}

public sealed record MarkingRow(Guid Id, Guid Target, Guid Netz, Guid Knoten, Guid? Baum, Guid? Zweig, int Verb, int Threshold)
{
    public string Weight => Verb is >= 0 and <= 9 && Threshold is >= 0 and <= 9 ? $"{Verb}{Threshold}" : "";
    public string Label { get; set; } = "";
    public bool CanEdit { get; set; }
}

public sealed record MarkingsView(Guid Id, bool IsAngler, bool IsOwner, List<Guid> Targets, List<MarkingRow> Rows,
    Guid? Target, List<Netz> Netze, Netz? Netz, Knoten? Anchor, List<Zweig> Branches);
