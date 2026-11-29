namespace OLI_it.Web.Services.Markings;

/// <summary>Which side of Magic Match a marking belongs to.</summary>
public enum MarkingKind
{
    /// <summary>A Code's marking, stored in oli.Ringe as OLIs/Get.</summary>
    Code,
    /// <summary>An Angler's marking, stored in oli.Löcher as ILOs/Fit.</summary>
    Angler
}

/// <summary>
/// The five weight pairs offered by the legacy editor (33, 32, 22, 20, 10) and their
/// side-aware, plain-language meaning according to the observed matching SQL.
/// See docs/magic-match/semantic-spec.md.
/// </summary>
public static class MarkingWeights
{
    public static readonly IReadOnlyList<string> Options = ["33", "32", "22", "20", "10"];

    /// <summary>Parses one of the five offered options. Anything else is rejected.</summary>
    public static bool TryParse(string? value, out int verb, out int attribute)
    {
        verb = attribute = 0;
        if (value is null || !Options.Contains(value)) return false;
        verb = value[0] - '0';
        attribute = value[1] - '0';
        return true;
    }

    public static bool IsOffered(int verb, int attribute) =>
        verb is >= 0 and <= 9 && attribute is >= 0 and <= 9 && Options.Contains($"{verb}{attribute}");

    public static string Format(int verb, int attribute) =>
        IsOffered(verb, attribute) ? $"{verb}{attribute}" : $"{verb}/{attribute}";

    public static string VerbName(int verb) => verb switch
    {
        3 => "Muss",
        2 => "Sollte",
        1 => "Nicht",
        _ => "Unusual"
    };

    public static string VerbEnglish(int verb) => verb switch
    {
        3 => "must",
        2 => "should",
        1 => "not",
        _ => "non-standard"
    };

    /// <summary>Compact label for the weight picker; both numbers stay visible.</summary>
    public static string OptionLabel(string option, MarkingKind kind)
    {
        var other = kind == MarkingKind.Code ? "Angler" : "Code";
        return option switch
        {
            "33" => $"3-3 · Muss · {other} must mark it with 3",
            "32" => $"3-2 · Muss · {other} must mark it with 2+",
            "22" => $"2-2 · Sollte · needs {other} support in the group",
            "20" => "2-0 · Sollte · no demand",
            "10" => "1-0 · Nicht · no demand (see Q1)",
            _ => option
        };
    }

    /// <summary>One short sentence describing what the stored pair does in the current matching SQL.</summary>
    public static string Summary(int verb, int attribute, MarkingKind kind, bool branch)
    {
        var other = kind == MarkingKind.Code ? "Angler" : "Code";
        if (!IsOffered(verb, attribute))
            return "Non-standard stored value; shown as stored and not interpreted.";

        return verb switch
        {
            3 => $"Strict: a matching {other} must mark this exact {(branch ? "Knoten and Zweig" : "Knoten")} with {Threshold(attribute)}.",
            2 when attribute >= 2 => $"Loose: a matching {other} must support this {(branch ? "Baum" : "Netz")} group with Sollte-level markings.",
            2 => $"Offered: describes this side; demands nothing from the {other}.",
            1 => $"Stored as negative. Current matching applies no exclusion (open question Q1); it only satisfies demands of 0.",
            _ => "Non-standard stored value."
        };
    }

    private static string Threshold(int attribute) => attribute switch
    {
        3 => "Muss (3)",
        2 => "Sollte or Muss (2 or more)",
        _ => $"at least {attribute}"
    };
}
