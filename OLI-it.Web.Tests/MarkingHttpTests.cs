using System.Net;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Models;

namespace OLI_it.Web.Tests;

/// <summary>
/// Direct HTTP requests through the real pipeline (cookie login, antiforgery, Razor page handlers)
/// against a private LocalDB copy. Verifies public read-only markings and server-side ownership.
/// </summary>
public sealed partial class MarkingHttpTests(MarkingDatabase database) : IClassFixture<MarkingDatabase>, IDisposable
{
    private readonly WebApplicationFactory<Program> _factory = new WebApplicationFactory<Program>().WithWebHostBuilder(b =>
    {
        b.UseEnvironment("Testing");
        b.UseSetting("DatabaseConnectionName", "OliItMarkingTestDb");
        b.UseSetting("ConnectionStrings:OliItMarkingTestDb", database.ConnectionString);
    });

    public void Dispose() => _factory.Dispose();

    private HttpClient Client() => _factory.CreateClient(new WebApplicationFactoryClientOptions
    {
        BaseAddress = new Uri("https://localhost"),
        AllowAutoRedirect = false,
        HandleCookies = true
    });

    private sealed record Fixture(Guid PostIt, Guid Code, Stamm Author, Guid Angler, Stamm AnglerOwner, Stamm Stranger, Guid Knoten, Guid Ring, Guid Loch);

    private async Task<Fixture> ArrangeAsync()
    {
        await using var db = database.Open();
        bool CanLogin(Stamm s) => !string.IsNullOrEmpty(s.Unterschrift) && !string.IsNullOrEmpty(s.Stamm1);
        var stamms = (await db.Stamms.AsNoTracking().ToListAsync()).Where(CanLogin)
            .GroupBy(s => s.Stamm1).Where(g => g.Count() == 1).Select(g => g.Single()).ToDictionary(s => s.StammGuid);

        var wurzel = (await db.Wurzelns.AsNoTracking().Where(w => w.StammZust == 1).ToListAsync())
            .OrderBy(w => w.PostItGuid).First(w => stamms.ContainsKey(w.StammGuid));
        var author = stamms[wurzel.StammGuid];
        var anglerOwner = stamms.Values.OrderBy(s => s.StammGuid).First(s => s.StammGuid != author.StammGuid);
        var stranger = stamms.Values.OrderBy(s => s.StammGuid).First(s => s.StammGuid != author.StammGuid && s.StammGuid != anglerOwner.StammGuid
            && !db.Wurzelns.Any(w => w.PostItGuid == wurzel.PostItGuid && w.StammGuid == s.StammGuid));
        var knoten = await db.Knotens.AsNoTracking().Where(k => k.WeiterBaumGuid == null).OrderBy(k => k.KnotenGuid).FirstAsync();

        var code = new Code { CodeGuid = Guid.NewGuid(), PostItGuid = wurzel.PostItGuid, StammGuid = author.StammGuid, Kommentar = "http test", Gescannt = false };
        var angler = new Angler { AnglerGuid = Guid.NewGuid(), StammGuid = anglerOwner.StammGuid, Angler1 = "http test", Datum = DateTime.UtcNow, Gescannt = false };
        var ring = new Ringe { RingGuid = Guid.NewGuid(), CodeGuid = code.CodeGuid, NetzGuid = knoten.NetzGuid, KnotenGuid = knoten.KnotenGuid, Olis = 3, Get = 2 };
        var loch = new Löcher { LochGuid = Guid.NewGuid(), AnglerGuid = angler.AnglerGuid, NetzGuid = knoten.NetzGuid, KnotenGuid = knoten.KnotenGuid, Ilos = 2, Fit = 0 };
        db.AddRange(code, angler, ring, loch);
        await db.SaveChangesAsync();
        return new Fixture(wurzel.PostItGuid, code.CodeGuid, author, angler.AnglerGuid, anglerOwner, stranger, knoten.KnotenGuid, ring.RingGuid, loch.LochGuid);
    }

    private static async Task LoginAsync(HttpClient client, Stamm stamm)
    {
        var response = await client.PostAsync("/api/login", new FormUrlEncodedContent(new Dictionary<string, string>
        {
            ["StammName"] = stamm.Stamm1,
            ["Unterschrift"] = stamm.Unterschrift!
        }));
        Assert.Contains("\"success\":true", await response.Content.ReadAsStringAsync());
    }

    private static async Task<(string Html, string Token)> GetAsync(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var html = await response.Content.ReadAsStringAsync();
        var token = TokenPattern().Match(html).Groups[1].Value;
        return (html, token);
    }

    private static Task<HttpResponseMessage> PostAsync(HttpClient client, string url, string token, params (string, string)[] fields)
    {
        var form = fields.ToDictionary(f => f.Item1, f => f.Item2);
        if (token.Length > 0) form["__RequestVerificationToken"] = token;
        return client.PostAsync(url, new FormUrlEncodedContent(form));
    }

    private async Task<string> RowsAsync(Fixture f)
    {
        await using var db = database.Open();
        var rings = await db.Ringes.AsNoTracking().Where(r => r.CodeGuid == f.Code).OrderBy(r => r.RingGuid).Select(r => $"{r.RingGuid}:{r.KnotenGuid}:{r.ZweigGuid}:{r.Olis}{r.Get}").ToListAsync();
        var holes = await db.Löchers.AsNoTracking().Where(l => l.AnglerGuid == f.Angler).OrderBy(l => l.LochGuid).Select(l => $"{l.LochGuid}:{l.KnotenGuid}:{l.ZweigGuid}:{l.Ilos}{l.Fit}").ToListAsync();
        return string.Join("|", rings) + "#" + string.Join("|", holes);
    }

    [Fact]
    public async Task AnonymousVisitorSeesCompleteReadOnlyMarkingsOnBothPages()
    {
        var f = await ArrangeAsync();
        var client = Client();

        var (postIt, _) = await GetAsync(client, $"/postit/{f.PostIt}");
        Assert.Contains("Wortraum markings", postIt);
        Assert.Contains("Read-only", postIt);
        Assert.Contains("3-2", postIt);
        Assert.DoesNotContain("handler=UpdateMarking", postIt);

        var (code, _) = await GetAsync(client, $"/code/{f.Code}");
        Assert.Contains("1 marking", code);
        Assert.DoesNotContain("handler=RemoveMarking", code);

        var (angler, _) = await GetAsync(client, $"/angler/{f.Angler}");
        Assert.Contains("Markings (1)", angler);
        Assert.Contains("2-0", angler);
        Assert.DoesNotContain("handler=UpdateMarking", angler);

        var browse = await client.GetAsync($"/markings/wortraum?kind=Angler&owner={f.Angler}&type=root");
        Assert.Equal(HttpStatusCode.OK, browse.StatusCode);
        Assert.Contains("\"items\"", await browse.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task AnonymousAndNonOwnerMutationsAreRejectedServerSide()
    {
        var f = await ArrangeAsync();
        var before = await RowsAsync(f);

        var anonymous = Client();
        var (_, anonToken) = await GetAsync(anonymous, $"/code/{f.Code}");
        var stranger = Client();
        await LoginAsync(stranger, f.Stranger);
        var (strangerHtml, strangerToken) = await GetAsync(stranger, $"/code/{f.Code}");
        Assert.Contains("Read-only", strangerHtml);
        var anglerOwnerOnCode = Client();
        await LoginAsync(anglerOwnerOnCode, f.AnglerOwner);
        var (_, ownerToken) = await GetAsync(anglerOwnerOnCode, $"/code/{f.Code}");

        foreach (var (client, token) in new[] { (anonymous, anonToken), (stranger, strangerToken), (anglerOwnerOnCode, ownerToken) })
        {
            Assert.Equal(HttpStatusCode.Forbidden, (await PostAsync(client, $"/code/{f.Code}?handler=AddMarking", token, ("knoten", f.Knoten.ToString()))).StatusCode);
            Assert.Equal(HttpStatusCode.Forbidden, (await PostAsync(client, $"/code/{f.Code}?handler=UpdateMarking", token, ("row", f.Ring.ToString()), ("weight", "33"))).StatusCode);
            Assert.Equal(HttpStatusCode.Forbidden, (await PostAsync(client, $"/code/{f.Code}?handler=RemoveMarking", token, ("row", f.Ring.ToString()))).StatusCode);
        }

        // The Code author is not the Angler owner.
        var author = Client();
        await LoginAsync(author, f.Author);
        var (_, authorToken) = await GetAsync(author, $"/angler/{f.Angler}");
        foreach (var (client, token) in new[] { (anonymous, anonToken), (stranger, strangerToken), (author, authorToken) })
        {
            Assert.Equal(HttpStatusCode.Forbidden, (await PostAsync(client, $"/angler/{f.Angler}?handler=AddMarking", token, ("knoten", f.Knoten.ToString()))).StatusCode);
            Assert.Equal(HttpStatusCode.Forbidden, (await PostAsync(client, $"/angler/{f.Angler}?handler=UpdateMarking", token, ("row", f.Loch.ToString()), ("weight", "33"))).StatusCode);
            Assert.Equal(HttpStatusCode.Forbidden, (await PostAsync(client, $"/angler/{f.Angler}?handler=RemoveMarking", token, ("row", f.Loch.ToString()))).StatusCode);
        }

        Assert.Equal(before, await RowsAsync(f));
    }

    [Fact]
    public async Task MutationWithoutAntiforgeryTokenIsRejectedEvenForTheOwner()
    {
        var f = await ArrangeAsync();
        var before = await RowsAsync(f);
        var owner = Client();
        await LoginAsync(owner, f.Author);

        var response = await PostAsync(owner, $"/code/{f.Code}?handler=UpdateMarking", "", ("row", f.Ring.ToString()), ("weight", "33"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal(before, await RowsAsync(f));
    }

    [Fact]
    public async Task OwnersCanAddEditRemoveAndReloadOnBothPages()
    {
        var f = await ArrangeAsync();
        await using var db = database.Open();
        var other = await db.Knotens.AsNoTracking().Where(k => k.WeiterBaumGuid == null && k.KnotenGuid != f.Knoten).OrderBy(k => k.KnotenGuid).FirstAsync();

        var author = Client();
        await LoginAsync(author, f.Author);
        var (html, token) = await GetAsync(author, $"/postit/{f.PostIt}");
        Assert.Contains("You can edit these markings", html);

        var add = await PostAsync(author, $"/code/{f.Code}?handler=AddMarking", token, ("knoten", other.KnotenGuid.ToString()), ("returnUrl", $"/postit/{f.PostIt}"));
        Assert.Equal(HttpStatusCode.Redirect, add.StatusCode);
        Assert.Equal($"/postit/{f.PostIt}#markings", add.Headers.Location!.OriginalString);
        var update = await PostAsync(author, $"/code/{f.Code}?handler=UpdateMarking", token, ("row", f.Ring.ToString()), ("weight", "22"));
        Assert.Equal(HttpStatusCode.Redirect, update.StatusCode);
        var (reloaded, _) = await GetAsync(author, $"/code/{f.Code}");
        Assert.Contains("2 markings", reloaded);
        Assert.Contains("Saved weight 22.", reloaded);

        await using (var verify = database.Open())
        {
            var rings = await verify.Ringes.AsNoTracking().Where(r => r.CodeGuid == f.Code).ToListAsync();
            Assert.Equal(2, rings.Count);
            Assert.Equal((2, 2), rings.Where(r => r.RingGuid == f.Ring).Select(r => (r.Olis, r.Get)).Single());
            var added = rings.Single(r => r.RingGuid != f.Ring);
            Assert.Equal((other.NetzGuid, other.KnotenGuid, (Guid?)null, (Guid?)null, other.VgbOlis, other.VgbGet),
                (added.NetzGuid, added.KnotenGuid, added.BaumGuid, added.ZweigGuid, added.Olis, added.Get));
        }

        var remove = await PostAsync(author, $"/code/{f.Code}?handler=RemoveMarking", token, ("row", f.Ring.ToString()), ("returnUrl", "https://evil.example/"));
        Assert.Equal($"/code/{f.Code}#markings", remove.Headers.Location!.OriginalString);

        var anglerOwner = Client();
        await LoginAsync(anglerOwner, f.AnglerOwner);
        var (_, anglerToken) = await GetAsync(anglerOwner, $"/angler/{f.Angler}");
        Assert.Equal(HttpStatusCode.Redirect, (await PostAsync(anglerOwner, $"/angler/{f.Angler}?handler=UpdateMarking", anglerToken, ("row", f.Loch.ToString()), ("weight", "33"))).StatusCode);
        Assert.Equal(HttpStatusCode.Redirect, (await PostAsync(anglerOwner, $"/angler/{f.Angler}?handler=AddMarking", anglerToken, ("knoten", other.KnotenGuid.ToString()))).StatusCode);
        var (anglerPage, _) = await GetAsync(anglerOwner, $"/angler/{f.Angler}");
        Assert.Contains("Markings (2)", anglerPage);

        await using var final = database.Open();
        Assert.False(await final.Ringes.AnyAsync(r => r.RingGuid == f.Ring));
        Assert.Equal((3, 3), await final.Löchers.Where(l => l.LochGuid == f.Loch).Select(l => ValueTuple.Create(l.Ilos, l.Fit)).SingleAsync());
        Assert.Equal(2, await final.Löchers.CountAsync(l => l.AnglerGuid == f.Angler));
    }

    [Fact]
    public async Task BrowsingTheWortraumNeverWrites()
    {
        var f = await ArrangeAsync();
        var before = await RowsAsync(f);
        var owner = Client();
        await LoginAsync(owner, f.Author);

        var root = await owner.GetStringAsync($"/markings/wortraum?kind=Code&owner={f.Code}&type=root");
        var links = OpensPattern().Matches(root).Take(5).ToList();
        Assert.NotEmpty(links);
        foreach (var m in links)
        {
            var query = m.Groups[2].Value == "baum"
                ? $"type=baum&guid={m.Groups[3].Value}&anchor={m.Groups[1].Value}"
                : $"type=netz&guid={m.Groups[3].Value}";
            Assert.Equal(HttpStatusCode.OK, (await owner.GetAsync($"/markings/wortraum?kind=Code&owner={f.Code}&{query}")).StatusCode);
        }

        Assert.Equal(before, await RowsAsync(f));
    }

    [GeneratedRegex("name=\"__RequestVerificationToken\" type=\"hidden\" value=\"([^\"]+)\"")]
    private static partial Regex TokenPattern();

    [GeneratedRegex("\"anchor\":\"([0-9a-f-]+)\"[^{}]*?\"opens\":\"(baum|netz)\",\"opensGuid\":\"([0-9a-f-]+)\"")]
    private static partial Regex OpensPattern();
}
