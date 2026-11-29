using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Data;
using OLI_it.Web.Models;
using OLI_it.Web.Pages.Shared;
using OLI_it.Web.Services.Markings;

namespace OLI_it.Web.Pages.Angler
{
    public class IndexModel : PageModel
    {
        private readonly OliItDbContext _context;
        private readonly MarkingService _markings;
        private readonly WortraumGraphService _graphs;

        public IndexModel(OliItDbContext context, MarkingService markings, WortraumGraphService graphs)
        {
            _context = context;
            _markings = markings;
            _graphs = graphs;
        }

        public Models.Stamm? Stamm { get; set; }
        public Models.PostIt? PostIt { get; set; }
        public Models.Angler? Angler { get; set; }
        public Models.TopLab? TopLab { get; set; }
        public List<Models.Spiegel>? CatchedPostIts { get; set; }
        public MarkingPanelModel? Markings { get; set; }

        public async Task<IActionResult> OnGetAsync(Guid? id, string? q = null)
        {
            if (id == null)
            {
                return NotFound();
            }

            Angler = await _context.Anglers
                .Include(a => a.Stamm)
                .FirstOrDefaultAsync(m => m.AnglerGuid == id);

            if (Angler == null)
            {
                return NotFound();
            }

            // Load parent Stamm
            Stamm = Angler.Stamm;

            // Load catched PostIts via Spiegel -> Code -> PostIt
            CatchedPostIts = await _context.Spiegels
                .Include(s => s.Code)
                    .ThenInclude(c => c.PostIt)
                .Where(s => s.AnglerGuid == id.Value)
                .OrderByDescending(s => s.Zeit)
                .Take(50)
                .ToListAsync();

            // Wortraum markings (oli.Löcher): public read, owner-only edit
            var profile = await _markings.LoadAsync(MarkingKind.Angler, Angler.AnglerGuid, MarkingService.StammOf(User));
            var (status, isError) = MarkingHandlers.ReadStatus(this);
            Markings = new MarkingPanelModel
            {
                Profile = profile,
                EditorUrl = $"/angler/{Angler.AnglerGuid}",
                ReturnUrl = $"/angler/{Angler.AnglerGuid}",
                OwnerLabel = "this Angler",
                Query = q,
                SearchHits = profile.CanEdit && !string.IsNullOrWhiteSpace(q) ? (await _graphs.GetAsync()).Search(q) : [],
                Status = status,
                StatusIsError = isError
            };

            ViewData["Sidebar"] = "_SidebarUnified";

            return Page();
        }

        public Task<IActionResult> OnPostAddMarkingAsync(Guid id, Guid knoten, Guid? zweig, string? returnUrl) =>
            MarkingHandlers.RunAsync(this, stamm => _markings.AddAsync(MarkingKind.Angler, id, stamm, knoten, zweig), $"/angler/{id}", returnUrl);

        public Task<IActionResult> OnPostUpdateMarkingAsync(Guid id, Guid row, string? weight, string? returnUrl) =>
            MarkingHandlers.RunAsync(this, stamm => _markings.UpdateAsync(MarkingKind.Angler, id, stamm, row, weight), $"/angler/{id}", returnUrl);

        public Task<IActionResult> OnPostRemoveMarkingAsync(Guid id, Guid row, string? returnUrl) =>
            MarkingHandlers.RunAsync(this, stamm => _markings.RemoveAsync(MarkingKind.Angler, id, stamm, row), $"/angler/{id}", returnUrl);
    }
}
