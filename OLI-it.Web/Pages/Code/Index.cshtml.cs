using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Data;
using OLI_it.Web.Models;
using OLI_it.Web.Pages.Shared;
using OLI_it.Web.Services.Markings;

namespace OLI_it.Web.Pages.Code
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
        public Models.Code? Code { get; set; }
        public MarkingPanelModel? Markings { get; set; }

        public async Task<IActionResult> OnGetAsync(Guid? id, string? q = null)
        {
            if (id == null)
            {
                return NotFound();
            }

            Code = await _context.Codes
                .Include(c => c.PostIt)
                .FirstOrDefaultAsync(m => m.CodeGuid == id);

            if (Code == null)
            {
                return NotFound();
            }

            // Load parent PostIt
            PostIt = Code.PostIt;

            // Load parent Stamm (author of the PostIt)
            if (PostIt != null)
            {
                var authorWurzel = await _context.Wurzelns
                    .Include(w => w.Stamm)
                    .FirstOrDefaultAsync(w => w.PostItGuid == PostIt.PostItGuid && w.StammZust == 1);

                Stamm = authorWurzel?.Stamm;
            }

            var profile = await _markings.LoadAsync(MarkingKind.Code, Code.CodeGuid, MarkingService.StammOf(User));
            var (status, isError) = MarkingHandlers.ReadStatus(this);
            Markings = new MarkingPanelModel
            {
                Profile = profile,
                EditorUrl = $"/code/{Code.CodeGuid}",
                ReturnUrl = $"/code/{Code.CodeGuid}",
                OwnerLabel = "this Code",
                Query = q,
                SearchHits = profile.CanEdit && !string.IsNullOrWhiteSpace(q) ? (await _graphs.GetAsync()).Search(q) : [],
                Status = status,
                StatusIsError = isError
            };

            ViewData["Sidebar"] = "_SidebarUnified";

            return Page();
        }

        public Task<IActionResult> OnPostAddMarkingAsync(Guid id, Guid knoten, Guid? zweig, string? returnUrl) =>
            MarkingHandlers.RunAsync(this, stamm => _markings.AddAsync(MarkingKind.Code, id, stamm, knoten, zweig), $"/code/{id}", returnUrl);

        public Task<IActionResult> OnPostUpdateMarkingAsync(Guid id, Guid row, string? weight, string? returnUrl) =>
            MarkingHandlers.RunAsync(this, stamm => _markings.UpdateAsync(MarkingKind.Code, id, stamm, row, weight), $"/code/{id}", returnUrl);

        public Task<IActionResult> OnPostRemoveMarkingAsync(Guid id, Guid row, string? returnUrl) =>
            MarkingHandlers.RunAsync(this, stamm => _markings.RemoveAsync(MarkingKind.Code, id, stamm, row), $"/code/{id}", returnUrl);
    }
}
