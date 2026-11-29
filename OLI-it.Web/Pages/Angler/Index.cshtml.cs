using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using OLI_it.Web.Data;
using OLI_it.Web.Models;

namespace OLI_it.Web.Pages.Angler
{
    public class IndexModel : MarkingsPageModel
    {
        protected override bool IsAngler => true;

        private readonly OliItDbContext _context;

        public IndexModel(OliItDbContext context, OLI_it.Web.Services.WortraumCacheService vocabulary) : base(context, vocabulary)
        {
            _context = context;
        }

        public Models.Stamm? Stamm { get; set; }
        public Models.PostIt? PostIt { get; set; }
        public Models.Angler? Angler { get; set; }
        public Models.TopLab? TopLab { get; set; }
        public List<Models.Spiegel>? CatchedPostIts { get; set; }

        public async Task<IActionResult> OnGetAsync(Guid? id)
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

            await LoadMarkingsAsync(id.Value);
            ViewData["Sidebar"] = "_SidebarUnified";

            return Page();
        }
    }
}
