using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OLI_it.Web.Data;
using OLI_it.Web.Models;
using OLI_it.Web.Services;
using OLI_it.Web.Services.Markings;
using OLI_it.Web.Tests.Helpers;

namespace OLI_it.Web.Tests;

/// <summary>Private LocalDB copy of data/null.bak for marking tests. Never touches shared or live data.</summary>
public sealed class MarkingDatabase : IAsyncLifetime
{
    private readonly string _name = "OliItMarkings_" + Guid.NewGuid().ToString("N");
    public string ConnectionString => $"Server=(localdb)\\MSSQLLocalDB;Database={_name};Integrated Security=true;TrustServerCertificate=true;";
    public Task InitializeAsync() => DatabaseHelper.RestoreBackupAsync(Path.Combine(AppContext.BaseDirectory, "data", "null.bak"), _name);
    public Task DisposeAsync() => DatabaseHelper.DropDatabaseAsync(_name);

    public ServiceProvider CreateServices()
    {
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddMemoryCache();
        services.AddDbContext<OliItDbContext>(o => o.UseSqlServer(ConnectionString));
        services.AddSingleton<WortraumCacheService>();
        services.AddSingleton<WortraumGraphService>();
        services.AddScoped<MarkingService>();
        return services.BuildServiceProvider();
    }

    public OliItDbContext Open() => new(new DbContextOptionsBuilder<OliItDbContext>().UseSqlServer(ConnectionString).Options);
}

/// <summary>Shared lookups of real vocabulary and owners in the restored test database.</summary>
internal sealed class MarkingScenario(MarkingDatabase database, ServiceProvider services)
{
    public MarkingService Service(IServiceScope scope) => scope.ServiceProvider.GetRequiredService<MarkingService>();
    public Task<WortraumGraph> Graph() => services.GetRequiredService<WortraumGraphService>().GetAsync();

    /// <summary>Creates a fresh Code on a PostIt of the given author so each test owns isolated rows.</summary>
    public async Task<(Guid Code, Guid Author)> NewCodeAsync(int stammZust = 1)
    {
        await using var db = database.Open();
        var wurzel = await db.Wurzelns.AsNoTracking().Where(w => w.StammZust == stammZust).OrderBy(w => w.PostItGuid).FirstAsync();
        var author = await db.Wurzelns.AsNoTracking().Where(w => w.PostItGuid == wurzel.PostItGuid && w.StammZust == 1).Select(w => w.StammGuid).FirstAsync();
        var code = new Code { CodeGuid = Guid.NewGuid(), PostItGuid = wurzel.PostItGuid, StammGuid = author, Kommentar = "marking test", Gescannt = false };
        db.Codes.Add(code);
        await db.SaveChangesAsync();
        return (code.CodeGuid, stammZust == 1 ? author : wurzel.StammGuid);
    }

    public async Task<(Guid Angler, Guid Owner)> NewAnglerAsync()
    {
        await using var db = database.Open();
        var owner = await db.Anglers.AsNoTracking().OrderBy(a => a.AnglerGuid).Select(a => a.StammGuid).FirstAsync();
        var angler = new Angler { AnglerGuid = Guid.NewGuid(), StammGuid = owner, Angler1 = "marking test", Datum = DateTime.UtcNow, Gescannt = false };
        db.Anglers.Add(angler);
        await db.SaveChangesAsync();
        return (angler.AnglerGuid, owner);
    }

    public async Task<Guid> OtherStammAsync(params Guid[] except)
    {
        await using var db = database.Open();
        return await db.Stamms.AsNoTracking().Where(s => !except.Contains(s.StammGuid)).OrderBy(s => s.StammGuid).Select(s => s.StammGuid).FirstAsync();
    }

    /// <summary>A Knoten that can be marked by itself (it does not open a Baum).</summary>
    public async Task<Knoten> LeafKnotenAsync(Func<Knoten, bool>? filter = null)
    {
        var graph = await Graph();
        return graph.Knoten.Values.Where(k => k.WeiterBaumGuid is null).Where(filter ?? (_ => true)).OrderBy(k => k.KnotenGuid).First();
    }

    public async Task<List<RowSnapshot>> SnapshotAsync()
    {
        await using var db = database.Open();
        var rings = await db.Ringes.AsNoTracking().Select(r => new RowSnapshot(r.RingGuid, r.CodeGuid, r.NetzGuid, r.KnotenGuid, r.BaumGuid, r.ZweigGuid, r.Olis, r.Get)).ToListAsync();
        var holes = await db.Löchers.AsNoTracking().Select(l => new RowSnapshot(l.LochGuid, l.AnglerGuid, l.NetzGuid, l.KnotenGuid, l.BaumGuid, l.ZweigGuid, l.Ilos, l.Fit)).ToListAsync();
        return rings.Concat(holes).OrderBy(r => r.Id).ToList();
    }
}

internal sealed record RowSnapshot(Guid Id, Guid? Owner, Guid Netz, Guid Knoten, Guid? Baum, Guid? Zweig, int Verb, int Attribute);

public sealed class MarkingServiceTests(MarkingDatabase database) : IClassFixture<MarkingDatabase>, IDisposable
{
    private readonly ServiceProvider _services = database.CreateServices();
    private MarkingScenario Scenario => new(database, _services);
    public void Dispose() => _services.Dispose();

    private async Task<T> With<T>(Func<MarkingService, Task<T>> action)
    {
        using var scope = _services.CreateScope();
        return await action(scope.ServiceProvider.GetRequiredService<MarkingService>());
    }

    [Fact]
    public async Task ReadsCompleteRealProfileWithContextAndUnusualRows()
    {
        await using var db = database.Open();
        // The Code that stores the single -1/-1 Ring in the backup.
        var unusual = await db.Ringes.AsNoTracking().Where(r => r.Olis == -1).Select(r => r.CodeGuid).FirstAsync();
        var expected = await db.Ringes.CountAsync(r => r.CodeGuid == unusual);

        var profile = await With(s => s.LoadAsync(MarkingKind.Code, unusual, null));

        Assert.Equal(expected, profile.Count);
        Assert.False(profile.CanEdit);
        var row = Assert.Single(profile.Rows, r => r.Verb == -1);
        Assert.False(row.IsOffered);
        Assert.Contains(row.Notes, n => n.Contains("Non-standard weight -1/-1"));
        Assert.All(profile.Rows, r => Assert.False(string.IsNullOrEmpty(r.NetzName)));
    }

    [Fact]
    public async Task EmptyProfileIsDistinctFromZeroThreshold()
    {
        var (code, author) = await Scenario.NewCodeAsync();
        var empty = await With(s => s.LoadAsync(MarkingKind.Code, code, author));
        Assert.Equal(0, empty.Count);
        Assert.True(empty.CanEdit);

        var knoten = await Scenario.LeafKnotenAsync(k => k.VgbOlis == 2 && k.VgbGet == 0);
        Assert.Equal(MarkingStatus.Ok, (await With(s => s.AddAsync(MarkingKind.Code, code, author, knoten.KnotenGuid, null))).Status);
        var profile = await With(s => s.LoadAsync(MarkingKind.Code, code, author));
        var row = Assert.Single(profile.Rows);
        Assert.Equal((2, 0), (row.Verb, row.Attribute));
        Assert.Contains("demands nothing", row.Meaning);
    }

    [Fact]
    public async Task AddNodeMarkingCopiesKnotenDefaultsAndChangesNothingElse()
    {
        var (code, author) = await Scenario.NewCodeAsync();
        var knoten = await Scenario.LeafKnotenAsync(k => k.VgbOlis == 3 && k.VgbGet == 2);
        var before = await Scenario.SnapshotAsync();

        var result = await With(s => s.AddAsync(MarkingKind.Code, code, author, knoten.KnotenGuid, null));

        Assert.Equal(MarkingStatus.Ok, result.Status);
        var after = await Scenario.SnapshotAsync();
        var added = Assert.Single(after.Except(before));
        Assert.Equal(new RowSnapshot(result.RowGuid!.Value, code, knoten.NetzGuid, knoten.KnotenGuid, null, null, 3, 2), added);
        Assert.Equal(before, after.Where(r => r.Id != added.Id).ToList());
    }

    [Fact]
    public async Task ReusedBaumCreatesOneCoordinatePerAnchorWithEachAnchorsDefaults()
    {
        var graph = await Scenario.Graph();
        var (baum, anchors) = graph.Baums.Keys.Select(b => (b, graph.AnchorsFor(b))).First(x => x.Item2.Count >= 2 && graph.Baums[x.b].Zweigs.Count > 0);
        var zweig = graph.Baums[baum].Zweigs.OrderBy(z => z.ZweigGuid).First();
        var (angler, owner) = await Scenario.NewAnglerAsync();

        foreach (var anchor in anchors.Take(2))
            Assert.Equal(MarkingStatus.Ok, (await With(s => s.AddAsync(MarkingKind.Angler, angler, owner, anchor, zweig.ZweigGuid))).Status);

        await using var db = database.Open();
        var rows = await db.Löchers.AsNoTracking().Where(l => l.AnglerGuid == angler).ToListAsync();
        Assert.Equal(2, rows.Count);
        foreach (var anchor in anchors.Take(2))
        {
            var k = graph.Knoten[anchor];
            var row = Assert.Single(rows, r => r.KnotenGuid == anchor);
            Assert.Equal((k.NetzGuid, baum, zweig.ZweigGuid, k.VgbIlos, k.VgbFit), (row.NetzGuid, row.BaumGuid!.Value, row.ZweigGuid!.Value, row.Ilos, row.Fit));
        }
    }

    [Fact]
    public async Task NestedBranchRetainsAnchorKnoten()
    {
        // fixtures.v1.json persistence case "nested-branch-retains-anchor" on real vocabulary.
        var graph = await Scenario.Graph();
        var (anchor, zweig) = graph.Knoten.Values.Where(k => k.WeiterBaumGuid is not null)
            .SelectMany(k => graph.ReachableBaums(k.KnotenGuid).Where(b => b != k.WeiterBaumGuid && graph.Baums.ContainsKey(b))
                .SelectMany(b => graph.Baums[b].Zweigs.Select(z => (k, z))))
            .First();
        var (code, author) = await Scenario.NewCodeAsync();

        var result = await With(s => s.AddAsync(MarkingKind.Code, code, author, anchor.KnotenGuid, zweig.ZweigGuid));

        Assert.Equal(MarkingStatus.Ok, result.Status);
        await using var db = database.Open();
        var row = await db.Ringes.AsNoTracking().SingleAsync(r => r.RingGuid == result.RowGuid);
        Assert.Equal((anchor.NetzGuid, anchor.KnotenGuid, zweig.BaumGuid, zweig.ZweigGuid, anchor.VgbOlis, anchor.VgbGet),
            (row.NetzGuid, row.KnotenGuid, row.BaumGuid!.Value, row.ZweigGuid!.Value, row.Olis, row.Get));
    }

    [Fact]
    public async Task InvalidCoordinatesAreRejectedWithoutWrites()
    {
        var graph = await Scenario.Graph();
        var (code, author) = await Scenario.NewCodeAsync();
        var opensBaum = graph.Knoten.Values.First(k => k.WeiterBaumGuid is not null);
        var unreachable = graph.Zweige.Values.First(z => !graph.ReachableBaums(opensBaum.KnotenGuid).Contains(z.BaumGuid));
        var before = await Scenario.SnapshotAsync();

        // fixtures.v1.json "knoten-opens-baum": opening such a Knoten creates no row; it cannot be marked by itself.
        Assert.Equal(MarkingStatus.Invalid, (await With(s => s.AddAsync(MarkingKind.Code, code, author, opensBaum.KnotenGuid, null))).Status);
        Assert.Equal(MarkingStatus.Invalid, (await With(s => s.AddAsync(MarkingKind.Code, code, author, opensBaum.KnotenGuid, unreachable.ZweigGuid))).Status);
        Assert.Equal(MarkingStatus.Invalid, (await With(s => s.AddAsync(MarkingKind.Code, code, author, Guid.NewGuid(), null))).Status);
        Assert.Equal(MarkingStatus.Invalid, (await With(s => s.AddAsync(MarkingKind.Code, code, author, opensBaum.KnotenGuid, Guid.NewGuid()))).Status);

        Assert.Equal(before, await Scenario.SnapshotAsync());
    }

    [Fact]
    public async Task DuplicateAddIsSuppressedButNodeAndBranchMayCoexist()
    {
        var graph = await Scenario.Graph();
        var anchor = graph.Knoten.Values.First(k => k.WeiterBaumGuid is { } b && graph.Baums.TryGetValue(b, out var baum) && baum.Zweigs.Count > 0);
        var zweig = graph.Baums[anchor.WeiterBaumGuid!.Value].Zweigs.First();
        var leaf = await Scenario.LeafKnotenAsync();
        var (code, author) = await Scenario.NewCodeAsync();

        Assert.Equal(MarkingStatus.Ok, (await With(s => s.AddAsync(MarkingKind.Code, code, author, leaf.KnotenGuid, null))).Status);
        Assert.Equal(MarkingStatus.Unchanged, (await With(s => s.AddAsync(MarkingKind.Code, code, author, leaf.KnotenGuid, null))).Status);
        Assert.Equal(MarkingStatus.Ok, (await With(s => s.AddAsync(MarkingKind.Code, code, author, anchor.KnotenGuid, zweig.ZweigGuid))).Status);
        Assert.Equal(MarkingStatus.Unchanged, (await With(s => s.AddAsync(MarkingKind.Code, code, author, anchor.KnotenGuid, zweig.ZweigGuid))).Status);

        await using var db = database.Open();
        Assert.Equal(2, await db.Ringes.CountAsync(r => r.CodeGuid == code));
    }

    [Fact]
    public async Task UpdateChangesOnlyTheAddressedRowAndValidatesWeights()
    {
        // fixtures.v1.json "change-selected-branch": 32 -> 33 on the selected branch row only.
        var graph = await Scenario.Graph();
        var anchor = graph.Knoten.Values.First(k => k.WeiterBaumGuid is { } b && graph.Baums.TryGetValue(b, out var baum) && baum.Zweigs.Count > 0);
        var zweig = graph.Baums[anchor.WeiterBaumGuid!.Value].Zweigs.First();
        var (code, author) = await Scenario.NewCodeAsync();
        var branch = (await With(s => s.AddAsync(MarkingKind.Code, code, author, anchor.KnotenGuid, zweig.ZweigGuid))).RowGuid!.Value;
        var leaf = await Scenario.LeafKnotenAsync();
        await With(s => s.AddAsync(MarkingKind.Code, code, author, leaf.KnotenGuid, null));
        await With(s => s.UpdateAsync(MarkingKind.Code, code, author, branch, "32"));
        var before = await Scenario.SnapshotAsync();

        foreach (var bad in new[] { "34", "", null, "-1", "3-3", "00", "333" })
            Assert.Equal(MarkingStatus.Invalid, (await With(s => s.UpdateAsync(MarkingKind.Code, code, author, branch, bad))).Status);
        Assert.Equal(before, await Scenario.SnapshotAsync());

        Assert.Equal(MarkingStatus.Ok, (await With(s => s.UpdateAsync(MarkingKind.Code, code, author, branch, "33"))).Status);
        var after = await Scenario.SnapshotAsync();
        var changed = Assert.Single(after.Except(before));
        Assert.Equal(branch, changed.Id);
        Assert.Equal((3, 3, zweig.ZweigGuid, (Guid?)zweig.BaumGuid), (changed.Verb, changed.Attribute, changed.Zweig!.Value, changed.Baum));
        Assert.Equal(MarkingStatus.Unchanged, (await With(s => s.UpdateAsync(MarkingKind.Code, code, author, branch, "33"))).Status);
    }

    [Fact]
    public async Task RemoveDeletesExactlyOneRowEvenUnderTheSameKnoten()
    {
        // Documented departure from fixtures.v1.json "clear-knoten-includes-branches":
        // legacy ClearKnoten deletes every row sharing K; this prototype removes only the addressed row (open question Q7).
        var graph = await Scenario.Graph();
        var anchor = graph.Knoten.Values.First(k => k.WeiterBaumGuid is { } b && graph.Baums.TryGetValue(b, out var baum) && baum.Zweigs.Count > 1);
        var zweige = graph.Baums[anchor.WeiterBaumGuid!.Value].Zweigs.Take(2).ToList();
        var (code, author) = await Scenario.NewCodeAsync();
        var first = (await With(s => s.AddAsync(MarkingKind.Code, code, author, anchor.KnotenGuid, zweige[0].ZweigGuid))).RowGuid!.Value;
        await With(s => s.AddAsync(MarkingKind.Code, code, author, anchor.KnotenGuid, zweige[1].ZweigGuid));
        var before = await Scenario.SnapshotAsync();

        Assert.Equal(MarkingStatus.Ok, (await With(s => s.RemoveAsync(MarkingKind.Code, code, author, first))).Status);

        var after = await Scenario.SnapshotAsync();
        Assert.Equal(before.Where(r => r.Id != first).ToList(), after);
        Assert.Equal(MarkingStatus.NotFound, (await With(s => s.RemoveAsync(MarkingKind.Code, code, author, first))).Status);
    }

    [Fact]
    public async Task UnusualExistingRowsSurviveEditsOfTheSameProfile()
    {
        await using var db = database.Open();
        var unusual = await db.Ringes.AsNoTracking().FirstAsync(r => r.Olis == -1);
        var code = await db.Codes.AsNoTracking().SingleAsync(c => c.CodeGuid == unusual.CodeGuid);
        var author = await db.Wurzelns.AsNoTracking().Where(w => w.PostItGuid == code.PostItGuid && w.StammZust == 1).Select(w => w.StammGuid).FirstAsync();
        var existing = await db.Ringes.AsNoTracking().Where(r => r.CodeGuid == code.CodeGuid).Select(r => new { r.KnotenGuid, r.ZweigGuid }).ToListAsync();
        var leaf = await Scenario.LeafKnotenAsync(k => !existing.Any(e => e.KnotenGuid == k.KnotenGuid && e.ZweigGuid == null));

        var added = await With(s => s.AddAsync(MarkingKind.Code, code.CodeGuid, author, leaf.KnotenGuid, null));
        Assert.Equal(MarkingStatus.Ok, added.Status);
        Assert.Equal(MarkingStatus.Invalid, (await With(s => s.UpdateAsync(MarkingKind.Code, code.CodeGuid, author, unusual.RingGuid, ""))).Status);
        Assert.Equal(MarkingStatus.Ok, (await With(s => s.RemoveAsync(MarkingKind.Code, code.CodeGuid, author, added.RowGuid!.Value))).Status);

        await using var verify = database.Open();
        var stillThere = await verify.Ringes.AsNoTracking().SingleAsync(r => r.RingGuid == unusual.RingGuid);
        Assert.Equal((-1, -1, unusual.KnotenGuid, unusual.ZweigGuid), (stillThere.Olis, stillThere.Get, stillThere.KnotenGuid, stillThere.ZweigGuid));
    }

    [Fact]
    public async Task OnlyTheAuthorCanChangeCodeMarkings()
    {
        var (code, follower) = await Scenario.NewCodeAsync(stammZust: 2);
        await using var db = database.Open();
        var postIt = await db.Codes.Where(c => c.CodeGuid == code).Select(c => c.PostItGuid).SingleAsync();
        var author = await db.Wurzelns.Where(w => w.PostItGuid == postIt && w.StammZust == 1).Select(w => w.StammGuid).FirstAsync();
        Assert.NotEqual(author, follower);
        var stranger = await Scenario.OtherStammAsync(author, follower);
        var leaf = await Scenario.LeafKnotenAsync();
        var row = (await With(s => s.AddAsync(MarkingKind.Code, code, author, leaf.KnotenGuid, null))).RowGuid!.Value;
        var before = await Scenario.SnapshotAsync();

        foreach (Guid? who in new Guid?[] { null, follower, stranger })
        {
            Assert.False(await With(s => s.CanEditAsync(MarkingKind.Code, code, who)));
            Assert.Equal(MarkingStatus.Forbidden, (await With(s => s.AddAsync(MarkingKind.Code, code, who, leaf.KnotenGuid, null))).Status);
            Assert.Equal(MarkingStatus.Forbidden, (await With(s => s.UpdateAsync(MarkingKind.Code, code, who, row, "33"))).Status);
            Assert.Equal(MarkingStatus.Forbidden, (await With(s => s.RemoveAsync(MarkingKind.Code, code, who, row))).Status);
        }
        Assert.Equal(before, await Scenario.SnapshotAsync());
        Assert.True(await With(s => s.CanEditAsync(MarkingKind.Code, code, author)));
    }

    [Fact]
    public async Task OnlyTheOwningStammCanChangeAnglerMarkingsAndRowsCannotCrossProfiles()
    {
        var (angler, owner) = await Scenario.NewAnglerAsync();
        var (otherCode, otherAuthor) = await Scenario.NewCodeAsync();
        var stranger = await Scenario.OtherStammAsync(owner);
        var leaf = await Scenario.LeafKnotenAsync(k => k.VgbIlos == 3 && k.VgbFit == 2);
        var hole = await With(s => s.AddAsync(MarkingKind.Angler, angler, owner, leaf.KnotenGuid, null));
        Assert.Equal(MarkingStatus.Ok, hole.Status);
        var ring = (await With(s => s.AddAsync(MarkingKind.Code, otherCode, otherAuthor, leaf.KnotenGuid, null))).RowGuid!.Value;
        var before = await Scenario.SnapshotAsync();

        Assert.Equal(MarkingStatus.Forbidden, (await With(s => s.UpdateAsync(MarkingKind.Angler, angler, stranger, hole.RowGuid!.Value, "20"))).Status);
        Assert.Equal(MarkingStatus.Forbidden, (await With(s => s.RemoveAsync(MarkingKind.Angler, angler, null, hole.RowGuid!.Value))).Status);
        // The owner of the Angler cannot reach a Ring (or another owner's row) through their own profile.
        Assert.Equal(MarkingStatus.NotFound, (await With(s => s.UpdateAsync(MarkingKind.Angler, angler, owner, ring, "20"))).Status);
        Assert.Equal(MarkingStatus.NotFound, (await With(s => s.RemoveAsync(MarkingKind.Angler, angler, owner, ring))).Status);
        Assert.Equal(before, await Scenario.SnapshotAsync());

        await using var db = database.Open();
        var stored = await db.Löchers.AsNoTracking().SingleAsync(l => l.LochGuid == hole.RowGuid);
        Assert.Equal((leaf.NetzGuid, 3, 2, (Guid?)null), (stored.NetzGuid, stored.Ilos, stored.Fit, stored.ZweigGuid));
    }

    [Fact]
    public async Task ScopedFischenReflectsEditsOnlyWhenRunExplicitly()
    {
        // Recomputation stays separate from persistence: edits never touch Spiegel; an explicit,
        // pair-scoped oli.fischen in this private database shows the effect.
        var (code, author) = await Scenario.NewCodeAsync();
        var (angler, owner) = await Scenario.NewAnglerAsync();
        var leaf = await Scenario.LeafKnotenAsync();
        var ring = (await With(s => s.AddAsync(MarkingKind.Code, code, author, leaf.KnotenGuid, null))).RowGuid!.Value;
        var hole = (await With(s => s.AddAsync(MarkingKind.Angler, angler, owner, leaf.KnotenGuid, null))).RowGuid!.Value;
        await With(s => s.UpdateAsync(MarkingKind.Code, code, author, ring, "32"));
        await With(s => s.UpdateAsync(MarkingKind.Angler, angler, owner, hole, "20"));
        var otherSpiegel = await SpiegelAsync(code, angler);

        Assert.False(await PairInSpiegelAsync(code, angler));
        Assert.Equal(0, await BeissenAsync(code, angler));
        await FischenAsync(code, angler);
        Assert.True(await PairInSpiegelAsync(code, angler));

        await With(s => s.UpdateAsync(MarkingKind.Code, code, author, ring, "33"));
        Assert.True(await PairInSpiegelAsync(code, angler)); // saving alone does not recompute
        Assert.Equal(-1, await BeissenAsync(code, angler));
        await FischenAsync(code, angler);
        Assert.False(await PairInSpiegelAsync(code, angler));
        Assert.Equal(otherSpiegel, await SpiegelAsync(code, angler));
    }

    private async Task<bool> PairInSpiegelAsync(Guid code, Guid angler)
    {
        await using var db = database.Open();
        return await db.Spiegels.AnyAsync(s => s.CodeGuid == code && s.AnglerGuid == angler);
    }

    private async Task<List<string>> SpiegelAsync(Guid code, Guid angler)
    {
        await using var db = database.Open();
        return (await db.Spiegels.AsNoTracking().Where(s => !(s.CodeGuid == code && s.AnglerGuid == angler))
            .Select(s => new { s.CodeGuid, s.AnglerGuid, s.Zeit, s.Status }).ToListAsync())
            .Select(s => $"{s.CodeGuid}|{s.AnglerGuid}|{s.Zeit:O}|{s.Status}").OrderBy(s => s).ToList();
    }

    private async Task FischenAsync(Guid code, Guid angler)
    {
        await using var conn = new SqlConnection(database.ConnectionString);
        await conn.OpenAsync();
        await using var cmd = new SqlCommand("EXEC oli.fischen @CodeGuid = @c, @AnglerGuid = @a", conn);
        cmd.Parameters.AddWithValue("@c", code);
        cmd.Parameters.AddWithValue("@a", angler);
        await cmd.ExecuteNonQueryAsync();
    }

    private async Task<int> BeissenAsync(Guid code, Guid angler)
    {
        await using var conn = new SqlConnection(database.ConnectionString);
        await conn.OpenAsync();
        await using var cmd = new SqlCommand("DECLARE @rc int; EXEC @rc = oli.beissen @c, @a; SELECT @rc;", conn);
        cmd.Parameters.AddWithValue("@c", code);
        cmd.Parameters.AddWithValue("@a", angler);
        return (int)(await cmd.ExecuteScalarAsync())!;
    }
}
