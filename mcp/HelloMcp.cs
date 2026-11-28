using System.Net;
using System.Text.Json;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Http;

namespace OliIt.Mcp;

public class HelloMcpEndpoint
{
    [Function("Mcp")]
    public async Task<HttpResponseData> Run([HttpTrigger(AuthorizationLevel.Function, "post", "get", Route = "mcp")] HttpRequestData req)
    {
        if (req.Method == "GET") return req.CreateResponse(HttpStatusCode.MethodNotAllowed);
        using var doc = await JsonDocument.ParseAsync(req.Body);
        var root = doc.RootElement;
        var method = root.GetProperty("method").GetString();
        if (!root.TryGetProperty("id", out var id)) return req.CreateResponse(HttpStatusCode.Accepted);
        object? result = method switch
        {
            "initialize" => new { protocolVersion = "2025-03-26", capabilities = new { tools = new {} }, serverInfo = new { name = "OLI-it", version = "0.1.0" } },
            "ping" => new {},
            "tools/list" => new { tools = new[] { new { name = "hello_world", description = "Say hello from OLI-it", inputSchema = new { type = "object", properties = new {} } } } },
            "tools/call" when root.GetProperty("params").GetProperty("name").GetString() == "hello_world" => new { content = new[] { new { type = "text", text = "Hello World from OLI-it!" } }, isError = false },
            _ => null
        };
        var response = req.CreateResponse(HttpStatusCode.OK);
        response.Headers.Add("Content-Type", "application/json");
        object payload = result is null ? new { jsonrpc = "2.0", id, error = new { code = -32601, message = "Method or tool not found" } } : new { jsonrpc = "2.0", id, result };
        await response.WriteStringAsync(JsonSerializer.Serialize(payload));
        return response;
    }
}