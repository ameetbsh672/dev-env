using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;

namespace __APP_PASCAL__.IntegrationTests;

// Runs the real API against the shared SQL Server (devenv-sqlserver). Set TEST_CONNECTION_STRING to override.
public class ApiTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;

    public ApiTests(WebApplicationFactory<Program> factory)
    {
        var testConnection = Environment.GetEnvironmentVariable("TEST_CONNECTION_STRING")
            ?? $"Server=devenv-sqlserver,1433;Database=__APP_TEST_DB__;User Id=sa;Password={Environment.GetEnvironmentVariable("MSSQL_SA_PASSWORD")};TrustServerCertificate=True";

        _client = factory.WithWebHostBuilder(builder =>
            builder.UseSetting("ConnectionStrings:Default", testConnection)).CreateClient();
    }

    [Fact]
    public async Task Health_ReturnsOk()
    {
        var response = await _client.GetAsync("/api/health");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Greetings_ReturnsSeededGreetings()
    {
        var greetings = await _client.GetFromJsonAsync<List<GreetingResponse>>("/api/greetings");

        Assert.NotNull(greetings);
        Assert.NotEmpty(greetings);
        Assert.All(greetings, g => Assert.False(string.IsNullOrWhiteSpace(g.Message)));
    }

    private sealed record GreetingResponse(int Id, string Message);
}
