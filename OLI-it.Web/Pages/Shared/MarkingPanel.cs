using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using OLI_it.Web.Services.Markings;

namespace OLI_it.Web.Pages.Shared;

/// <summary>Everything the _MarkingPanel partial needs to render one Code or Angler profile.</summary>
public sealed class MarkingPanelModel
{
    public required MarkingProfile Profile { get; init; }
    /// <summary>Page that owns the mutation handlers and the search: /code/{id} or /angler/{id}.</summary>
    public required string EditorUrl { get; init; }
    /// <summary>Local URL to return to after a change, e.g. the PostIt page.</summary>
    public required string ReturnUrl { get; init; }
    public required string OwnerLabel { get; init; }
    public string? Query { get; init; }
    public IReadOnlyList<CoordinateHit> SearchHits { get; init; } = [];
    public string? Status { get; init; }
    public bool StatusIsError { get; init; }
    /// <summary>Unique prefix so two panels on one page get distinct element IDs.</summary>
    public string IdPrefix => "mk-" + Profile.OwnerGuid.ToString("N")[..8];
}

/// <summary>Shared POST handling for marking changes on the Code and Angler pages.</summary>
public static class MarkingHandlers
{
    public const string StatusKey = "MarkingStatus";
    public const string StatusErrorKey = "MarkingStatusError";

    public static async Task<IActionResult> RunAsync(PageModel page, Func<Guid?, Task<MarkingResult>> change, string fallbackUrl, string? returnUrl)
    {
        var result = await change(MarkingService.StammOf(page.User));
        if (result.Status == MarkingStatus.Forbidden) return new StatusCodeResult(StatusCodes.Status403Forbidden);

        page.TempData[StatusKey] = result.Message;
        page.TempData[StatusErrorKey] = result.Status is MarkingStatus.Invalid or MarkingStatus.NotFound;
        var target = !string.IsNullOrEmpty(returnUrl) && page.Url.IsLocalUrl(returnUrl) ? returnUrl : fallbackUrl;
        var hash = target.Contains('#') ? string.Empty : "#markings";
        return new RedirectResult(target + hash);
    }

    public static (string? Status, bool IsError) ReadStatus(PageModel page) =>
        (page.TempData[StatusKey] as string, page.TempData[StatusErrorKey] is true);
}
