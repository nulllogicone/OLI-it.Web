using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.AspNetCore.Mvc.ViewFeatures;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OLI_it.Web.Data;
using OLI_it.Web.Models;
using OLI_it.Web.Pages;
using OLI_it.Web.Services;
using AnglerDetails = OLI_it.Web.Pages.Angler.IndexModel;
using PostItDetails = OLI_it.Web.Pages.PostIt.IndexModel;

namespace OLI_it.Web.Tests;

public sealed class MarkingTests(PostItCreationDatabase database) : IClassFixture<PostItCreationDatabase>
{
    internal static ServiceProvider VocabularyServices(PostItCreationDatabase database) => new ServiceCollection()
        .AddDbContext<OliItDbContext>(options => options.UseSqlServer(database.ConnectionString))
        .AddMemoryCache().AddLogging().AddSingleton<WortraumCacheService>().BuildServiceProvider();

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task DetailReadsAndOwnerWritesUseExactSavedRows(bool isAngler)
    {
        await using var db = database.Open();
        using var services = VocabularyServices(database);
        var vocabulary = services.GetRequiredService<WortraumCacheService>();
        var owner = await db.Stamms.Select(s => s.StammGuid).FirstAsync();
        var other = await db.Stamms.Where(s => s.StammGuid != owner).Select(s => s.StammGuid).FirstAsync();
        var id = Guid.NewGuid();
        var target = id;
        if (isAngler)
            db.Anglers.Add(new Angler { AnglerGuid = id, StammGuid = owner, Angler1 = "Experiment profile", Datum = DateTime.UtcNow });
        else
        {
            var post = new PostIt { PostItGuid = id, Titel = "Experiment message", Typ = "txt", PostIt1 = "Body", Datum = DateTime.UtcNow };
            db.PostIts.Add(post);
            target = Guid.NewGuid();
            db.Codes.Add(new Code { CodeGuid = target, StammGuid = owner, PostIt = post, Kommentar = "Experiment Code" });
            db.Wurzelns.Add(new Wurzeln { StammGuid = owner, PostIt = post, StammZust = 1 });
            db.Wurzelns.Add(new Wurzeln { StammGuid = other, PostIt = post, StammZust = 2 });
        }

        var group = new Netz { NetzGuid = Guid.NewGuid(), Netz1 = "Experiment Netz", Datum = DateTime.UtcNow };
        var tree = new Baum { BaumGuid = Guid.NewGuid(), Baum1 = "Reused Baum", Datum = DateTime.UtcNow };
        var first = new Knoten { KnotenGuid = Guid.NewGuid(), Netz = group, Knoten1 = "First anchor", WeiterBaumGuid = tree.BaumGuid, Datum = DateTime.UtcNow, VgbOlis = 3, VgbGet = 2, VgbIlos = 2 };
        var second = new Knoten { KnotenGuid = Guid.NewGuid(), Netz = group, Knoten1 = "Second anchor", WeiterBaumGuid = tree.BaumGuid, Datum = DateTime.UtcNow };
        var branch = new Zweig { ZweigGuid = Guid.NewGuid(), Baum = tree, Zweig1 = "Experiment branch", Datum = DateTime.UtcNow };
        db.AddRange(first, second, branch);
        await db.SaveChangesAsync();

        MarkingsPageModel PageFor(Guid? user)
        {
            MarkingsPageModel page = isAngler ? new AnglerDetails(db, vocabulary) : new PostItDetails(db, vocabulary);
            var http = new DefaultHttpContext
            {
                User = user.HasValue ? new ClaimsPrincipal(new ClaimsIdentity(
                    [new Claim(ClaimTypes.NameIdentifier, user.Value.ToString())], "test")) : new ClaimsPrincipal()
            };
            page.PageContext = new PageContext { HttpContext = http, ViewData = new(new EmptyModelMetadataProvider(), new ModelStateDictionary()) };
            page.TempData = new TempDataDictionary(http, new TestTempData());
            return page;
        }

        Task<IActionResult> Read(MarkingsPageModel page) => page is AnglerDetails angler
            ? angler.OnGetAsync(id) : ((PostItDetails)page).OnGetAsync(id, null);

        Task<IActionResult> Write(MarkingsPageModel page, string operation, Guid? row = null,
            Guid? node = null, Guid? twig = null, string? weight = null) =>
            page.OnPostMarkingAsync(id, target, row, node, twig, weight, operation, null);

        var editor = PageFor(owner);
        await Read(editor);
        Assert.Empty(editor.Markings!.Rows);
        editor.Request.QueryString = QueryString.Create(new Dictionary<string, string?>
        {
            ["markTarget"] = target.ToString(), ["markNetz"] = group.NetzGuid.ToString(), ["markKnoten"] = first.KnotenGuid.ToString()
        });
        await Read(editor);
        Assert.Equal(branch.ZweigGuid, Assert.Single(editor.Markings!.Branches).ZweigGuid);
        Assert.Empty(editor.Markings.Rows);
        Assert.IsType<UnauthorizedResult>(await Write(PageFor(null), "add", node: first.KnotenGuid, weight: "20"));
        Assert.Equal(403, Assert.IsType<StatusCodeResult>(await Write(PageFor(other), "add", node: first.KnotenGuid, weight: "20")).StatusCode);
        Assert.IsType<BadRequestObjectResult>(await Write(editor, "add", node: first.KnotenGuid, weight: "99"));
        Assert.IsType<ConflictObjectResult>(await Write(editor, "add", node: first.KnotenGuid, twig: Guid.NewGuid(), weight: "20"));

        Assert.IsType<RedirectToPageResult>(await Write(editor, "add", node: first.KnotenGuid, weight: "20"));
        var defaultPair = isAngler ? "20" : "32";
        Assert.IsType<RedirectToPageResult>(await Write(editor, "add", node: first.KnotenGuid, twig: branch.ZweigGuid, weight: defaultPair));
        Assert.IsType<RedirectToPageResult>(await Write(editor, "add", node: second.KnotenGuid, twig: branch.ZweigGuid, weight: "10"));
        Assert.IsType<ConflictObjectResult>(await Write(editor, "add", node: first.KnotenGuid, twig: branch.ZweigGuid, weight: "33"));

        var anonymous = PageFor(null);
        var nonOwner = PageFor(other);
        foreach (var viewer in new[] { anonymous, nonOwner })
        {
            Assert.IsType<PageResult>(await Read(viewer));
            Assert.False(viewer.Markings!.IsOwner);
            Assert.Equal(3, viewer.Markings.Rows.Count);
        }
        var selected = anonymous.Markings!.Rows.Single(r => r.Knoten == first.KnotenGuid && r.Zweig != null);
        Assert.Equal((group.NetzGuid, tree.BaumGuid, branch.ZweigGuid, defaultPair),
            (selected.Netz, selected.Baum!.Value, selected.Zweig!.Value, selected.Weight));
        var nodeOnly = anonymous.Markings.Rows.Single(r => r.Zweig == null);
        Assert.Null(nodeOnly.Baum);
        Assert.Equal(0, nodeOnly.Threshold);
        Assert.IsType<UnauthorizedResult>(await Write(anonymous, "remove", selected.Id));
        Assert.Equal(403, Assert.IsType<StatusCodeResult>(await Write(nonOwner, "save", selected.Id, weight: "33")).StatusCode);
        Assert.IsType<RedirectToPageResult>(await Write(editor, "save", selected.Id, weight: "33"));
        await Read(anonymous);
        Assert.Equal("33", anonymous.Markings!.Rows.Single(r => r.Id == selected.Id).Weight);
        Assert.IsType<RedirectToPageResult>(await Write(editor, "remove", nodeOnly.Id));
        await Read(anonymous);
        Assert.Equal(2, anonymous.Markings!.Rows.Count);
        Assert.Contains(anonymous.Markings.Rows, r => r.Id == selected.Id && r.Weight == "33");
        Assert.Contains(anonymous.Markings.Rows, r => r.Knoten == second.KnotenGuid && r.Zweig == branch.ZweigGuid && r.Weight == "10");
        var unusualId = Guid.NewGuid();
        if (isAngler)
            db.Löchers.Add(new Löcher { LochGuid = unusualId, AnglerGuid = target, NetzGuid = group.NetzGuid,
                KnotenGuid = first.KnotenGuid, ZweigGuid = branch.ZweigGuid, Ilos = 3, Fit = 0 });
        else
            db.Ringes.Add(new Ringe { RingGuid = unusualId, CodeGuid = target, NetzGuid = group.NetzGuid,
                KnotenGuid = first.KnotenGuid, ZweigGuid = branch.ZweigGuid, Olis = 3, Get = 0 });
        await db.SaveChangesAsync();
        await Read(anonymous);
        var unusual = anonymous.Markings!.Rows.Single(r => r.Id == unusualId);
        Assert.Equal((3, 0, false), (unusual.Verb, unusual.Threshold, unusual.CanEdit));
        Assert.IsType<ConflictObjectResult>(await Write(editor, "remove", unusualId));
        await Read(anonymous);
        Assert.Contains(anonymous.Markings!.Rows, r => r.Id == unusualId);
    }

    private sealed class TestTempData : ITempDataProvider
    {
        public IDictionary<string, object> LoadTempData(HttpContext context) => new Dictionary<string, object>();
        public void SaveTempData(HttpContext context, IDictionary<string, object> values) { }
    }
}
