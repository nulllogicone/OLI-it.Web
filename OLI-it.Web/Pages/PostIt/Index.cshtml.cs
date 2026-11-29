using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Data;
using OLI_it.Web.Models;
using OLI_it.Web.Pages.Shared;
using OLI_it.Web.Services.Markings;
using System.Security.Claims;

namespace OLI_it.Web.Pages.PostIt
{
    public class IndexModel : PageModel
    {
        private readonly OliItDbContext _context;
        private readonly MarkingService _markings;

        public IndexModel(OliItDbContext context, MarkingService markings)
        {
            _context = context;
            _markings = markings;
        }

        public Models.Stamm? Stamm { get; set; }
        public Models.PostIt? PostIt { get; set; }
        public Models.Angler? Angler { get; set; }
        public Models.TopLab? TopLab { get; set; }
        public List<Models.Code>? PostItCodes { get; set; }
        public List<Models.TopLab>? PostItTopLabs { get; set; }
        public List<Models.Spiegel>? PostItSpiegel { get; set; }
        public List<Wurzeln>? PostItStamms { get; set; }
        public Guid? AuthorStammGuid { get; set; }
        public List<MarkingPanelModel> CodeMarkings { get; set; } = new();
        public string? MarkingStatus { get; set; }
        public bool MarkingStatusIsError { get; set; }

        public async Task<IActionResult> OnGetAsync(Guid? id, Guid? stamm)
        {
            if (id == null)
            {
                return NotFound();
            }

            PostIt = await _context.PostIts
                .FirstOrDefaultAsync(m => m.PostItGuid == id);

            if (PostIt == null)
            {
                return NotFound();
            }

            // Load parent Stamm (author or follower)
            if (stamm.HasValue)
            {
                // Use provided Stamm (follower)
                Stamm = await _context.Stamms
                    .FirstOrDefaultAsync(s => s.StammGuid == stamm.Value);
            }
            else
            {
                // Find author Stamm (StammZust = 1)
                var authorWurzel = await _context.Wurzelns
                    .Include(w => w.Stamm)
                    .FirstOrDefaultAsync(w => w.PostItGuid == id.Value && w.StammZust == 1);

                Stamm = authorWurzel?.Stamm;
            }

            // Load PostIt's Codes
            PostItCodes = await _context.Codes
                .Where(c => c.PostItGuid == id.Value)
                .OrderByDescending(c => c.Gescannt)
                .Take(20)
                .ToListAsync();

            // Load counts for Codes (Spiegel = receivers)
            foreach (var codeItem in PostItCodes)
            {
                codeItem.Spiegels = await _context.Spiegels
                    .Where(s => s.CodeGuid == codeItem.CodeGuid)
                    .ToListAsync();
            }

            // Load PostIt's TopLabs
            PostItTopLabs = await _context.TopLabs
                .Include(t => t.Stamm)
                .Where(t => t.PostItGuid == id.Value)
                .OrderByDescending(t => t.Datum)
                .Take(20)
                .ToListAsync();

            // Load all Spiegel for this PostIt (via Codes)
            var codeGuids = PostItCodes.Select(c => c.CodeGuid).ToList();
            PostItSpiegel = await _context.Spiegels
                .Include(s => s.Angler)
                .Where(s => codeGuids.Contains(s.CodeGuid))
                .OrderByDescending(s => s.Zeit)
                .Take(50)
                .ToListAsync();

            // Load all Stamms for this PostIt (via Wurzeln)
            PostItStamms = await _context.Wurzelns
                .Include(w => w.Stamm)
                .Where(w => w.PostItGuid == id.Value)
                .OrderBy(w => w.StammZust) // Author (1) first, then followers (2), translators (3)
                .ToListAsync();

            // Store the author StammGuid for display purposes
            var author = await _context.Wurzelns
                .FirstOrDefaultAsync(w => w.PostItGuid == id.Value && w.StammZust == 1);
            AuthorStammGuid = author?.StammGuid;

            // Check if the current user is connected to this PostIt (any role can edit)
            var currentUserGuid = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (!string.IsNullOrEmpty(currentUserGuid) && Guid.TryParse(currentUserGuid, out var userGuid))
            {
                var userIsConnected = await _context.Wurzelns
                    .AnyAsync(w => w.PostItGuid == id.Value && w.StammGuid == userGuid);
                ViewData["UserCanEdit"] = userIsConnected;
            }
            else
            {
                ViewData["UserCanEdit"] = false;
            }

            // Wortraum markings (oli.Ringe) of each Code: public read, author-only edit via the Code page
            var viewer = MarkingService.StammOf(User);
            foreach (var codeItem in PostItCodes)
            {
                CodeMarkings.Add(new MarkingPanelModel
                {
                    Profile = await _markings.LoadAsync(MarkingKind.Code, codeItem.CodeGuid, viewer),
                    EditorUrl = $"/code/{codeItem.CodeGuid}",
                    ReturnUrl = $"/postit/{id.Value}",
                    OwnerLabel = PostItCodes.Count == 1 ? "Code of this PostIt" : $"Code {codeItem.Kommentar}"
                });
            }
            (MarkingStatus, MarkingStatusIsError) = MarkingHandlers.ReadStatus(this);

            ViewData["Sidebar"] = "_SidebarUnified";

            return Page();
        }
    }
}
