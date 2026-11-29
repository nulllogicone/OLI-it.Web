using System.Text.Json;
namespace OliIt.Mcp;

public static class MockTools
{
    static string GuidFor(int n) => $"00000000-0000-4000-8000-{n:D12}";
    static readonly object[] Nodes = Enumerable.Range(1,5).Select(i => (object)new {
        NetzGuid = GuidFor(100), KnotenGuid = GuidFor(i), BaumGuid = GuidFor(200+i), ZweigGuid = GuidFor(300+i),
        label = new[]{"Skills","Azure","DotNet","German","Amsterdam"}[i-1],
        parent = i == 1 ? null : GuidFor(1)
    }).ToArray();
    static object Schema(string name, string description, params string[] args) => new {
        name, description, inputSchema = new { type = "object", properties = args.ToDictionary(a=>a,a=>(object)new {type="string"}), required = args }
    };
    public static object[] List() => new[]{
        Schema("hello_world","Say hello from OLI-it"),
        Schema("get_wortraum_roots","Synthetic WortRaum roots"),
        Schema("get_node_children","Synthetic children","nodeId"),
        Schema("search_wortraum","Search synthetic labels","query"),
        Schema("get_node_details","Resolve synthetic node coordinates","nodeId"),
        Schema("get_marking_schema","Original table field names; weights not yet verified"),
        Schema("get_code_markings","Read synthetic Code markings"),
        Schema("get_angler_markings","Read synthetic Angler markings"),
        Schema("preview_code_markings","Preview synthetic Ringe fixture"),
        Schema("preview_angler_markings","Preview synthetic Löcher fixture"),
        Schema("validate_markings","Check fixture coordinate membership only","nodeId"),
        Schema("preview_match","Illustrative match fixture, not beissen"),
        Schema("explain_match","Explain illustrative fixture, not beissen"),
        Schema("find_matches","Return illustrative match fixture, not fischen")
    };
    static JsonElement Node(object n) => JsonSerializer.SerializeToElement(n);
    static string Field(object n,string field) => Node(n).GetProperty(field).GetString() ?? "";
    static object Mark(bool code) {
        var n=Node(Nodes[1]);
        var d=n.EnumerateObject().Where(p=>p.Name.EndsWith("Guid")).ToDictionary(p=>p.Name,p=>(object)p.Value.GetString()!);
        d[code?"CodeGuid":"AnglerGuid"]=GuidFor(code?501:502);
        d[code?"OLIs":"ILOs"]=3; d[code?"get":"fit"]=1;
        return d;
    }
    public static object Call(JsonElement p) {
        var name=p.GetProperty("name").GetString();
        string Arg(string key) => p.TryGetProperty("arguments",out var a) && a.TryGetProperty(key,out var v) && v.ValueKind==JsonValueKind.String ? v.GetString()! : "";
        if(name=="hello_world") return new {content=new[]{new {type="text",text="Hello World from OLI-it!"}},isError=false};
        object? data=name switch {
            "get_wortraum_roots"=>Nodes.Take(1),
            "get_node_children"=>Nodes.Where(n=>Field(n,"parent")==Arg("nodeId")),
            "search_wortraum"=>Nodes.Where(n=>Field(n,"label").Contains(Arg("query"),StringComparison.OrdinalIgnoreCase)),
            "get_node_details"=>Nodes.Where(n=>Field(n,"KnotenGuid")==Arg("nodeId")),
            "get_marking_schema"=>new {coordinates=new[]{"NetzGuid","KnotenGuid","BaumGuid","ZweigGuid"},code=new[]{"CodeGuid","OLIs","get"},angler=new[]{"AnglerGuid","ILOs","fit"},warning="Weight semantics require legacy verification"},
            "get_code_markings" or "preview_code_markings"=>new[]{Mark(true)},
            "get_angler_markings" or "preview_angler_markings"=>new[]{Mark(false)},
            "validate_markings"=>new {coordinateExists=Nodes.Any(n=>Field(n,"KnotenGuid")==Arg("nodeId")),scope="Node membership only; not full marking validation"},
            "preview_match" or "explain_match" or "find_matches"=>new {simulated=true,match=true,code=Mark(true),angler=Mark(false),explanation="Fixed positive fixture only; not evaluated by beissen or fischen"},
            _=>null
        };
        return new {content=new[]{new {type="text",text=JsonSerializer.Serialize(new {mock=true,data,warning="Synthetic fixtures; no database access or real matching"})}},isError=data is null};
    }
}