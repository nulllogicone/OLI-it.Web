using System.Data;
using System.Text.Json;
using Microsoft.Data.SqlClient;
namespace OliIt.Mcp;

public static class DatabaseTools
{
    const string Vocabulary = """
        SELECT 'Netz' AS kind, NetzGuid AS id, CAST(NULL AS uniqueidentifier) AS parentId, Netz AS label, en_name AS englishLabel, Beschreibung AS description, en_description AS englishDescription, CAST(NULL AS uniqueidentifier) AS weiterNetzGuid, CAST(NULL AS uniqueidentifier) AS weiterBaumGuid FROM oli.Netz
        UNION ALL SELECT 'Baum', BaumGuid, NULL, Baum, en_name, Beschreibung, en_description, NULL, NULL FROM oli.Baum
        UNION ALL SELECT 'Knoten', KnotenGuid, NetzGuid, Knoten, en_name, Beschreibung, en_description, weiterNetzGuid, weiterBaumGuid FROM oli.Knoten
        UNION ALL SELECT 'Zweig', ZweigGuid, BaumGuid, Zweig, en_name, NULL, NULL, weiterNetzGuid, weiterBaumGuid FROM oli.Zweig
        """;
    static readonly Dictionary<string,string> Queries = new() {
        ["get_wortraum_roots"] = "parentId IS NULL",
        ["get_node_children"] = "parentId = @id OR id IN (SELECT weiterNetzGuid FROM vocabulary WHERE id = @id UNION SELECT weiterBaumGuid FROM vocabulary WHERE id = @id)",
        ["get_node_details"] = "id = @id",
        ["search_wortraum"] = "CHARINDEX(@query,label) > 0 OR CHARINDEX(@query,englishLabel) > 0"
    };
    public static object[] List() => MockTools.List().Where(t => !Queries.ContainsKey(JsonSerializer.SerializeToElement(t).GetProperty("name").GetString()!)).Concat(
        Queries.Keys.Select(n => (object)new {name=n, description="Read actual test database WortRaum; up to 100 results", inputSchema=new {type="object",properties=(n=="get_wortraum_roots"?Array.Empty<string>():new[]{n=="search_wortraum"?"query":"nodeId"}).ToDictionary(k=>k,k=>new {type="string"}),required=n=="get_wortraum_roots"?Array.Empty<string>():new[]{n=="search_wortraum"?"query":"nodeId"}}})
    ).Append(new {name="check_database_connection",description="Test SQL connection with SELECT 1",inputSchema=new {type="object",properties=new {}}}).ToArray();
    static object Result(object data,bool error=false) => new {content=new[]{new {type="text",text=JsonSerializer.Serialize(data)}},isError=error};
    public static async Task<object> Call(JsonElement p)
    {
        var name=p.GetProperty("name").GetString() ?? "";
        if(name!="check_database_connection" && !Queries.ContainsKey(name)) return MockTools.Call(p);
        string Arg(string key) => p.TryGetProperty("arguments",out var a) && a.ValueKind==JsonValueKind.Object && a.TryGetProperty(key,out var v) && v.ValueKind==JsonValueKind.String ? v.GetString()! : "";
        try {
            var raw=Environment.GetEnvironmentVariable("ConnectionStrings__OliItDb");
            if(string.IsNullOrWhiteSpace(raw)) return Result(new {mock=false,error="Database connection not configured"},true);
            var builder=new SqlConnectionStringBuilder(raw){ConnectTimeout=15};
            using var timeout=new CancellationTokenSource(TimeSpan.FromSeconds(30));
            await using var connection=new SqlConnection(builder.ConnectionString);
            await connection.OpenAsync(timeout.Token);
            await using var command=connection.CreateCommand();
            command.CommandTimeout=15;
            if(name=="check_database_connection"){
                command.CommandText="SELECT 1";
                return Result(new {mock=false,connected=Convert.ToInt32(await command.ExecuteScalarAsync(timeout.Token))==1});
            }
            if(name=="search_wortraum"){
                var q=Arg("query").Trim();
                if(q.Length==0 || q.Length>255) return Result(new {mock=false,error="Query must contain 1–255 characters"},true);
                command.Parameters.Add("@query",SqlDbType.NVarChar,255).Value=q;
            } else if(name!="get_wortraum_roots"){
                if(!Guid.TryParse(Arg("nodeId"),out var id)) return Result(new {mock=false,error="Valid nodeId GUID required"},true);
                command.Parameters.Add("@id",SqlDbType.UniqueIdentifier).Value=id;
            }
            command.CommandText="WITH vocabulary AS ("+Vocabulary+") SELECT TOP (101) * FROM vocabulary WHERE "+Queries[name]+" ORDER BY kind,label,id";
            await using var reader=await command.ExecuteReaderAsync(timeout.Token);
            var rows=new List<Dictionary<string,object?>>();
            while(await reader.ReadAsync(timeout.Token)){
                var row=new Dictionary<string,object?>();
                for(int i=0;i<reader.FieldCount;i++) row[reader.GetName(i)]=reader.IsDBNull(i)?null:reader.GetValue(i);
                rows.Add(row);
            }
            return Result(new {mock=false,source="test database",data=rows.Take(100),truncated=rows.Count>100});
        } catch(SqlException ex){return Result(new {mock=false,error="SQL operation failed",sqlErrorNumber=ex.Number},true);}
          catch(Exception){return Result(new {mock=false,error="Database operation failed"},true);}
    }
}
