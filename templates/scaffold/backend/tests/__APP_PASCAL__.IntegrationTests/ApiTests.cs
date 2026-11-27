using System.Net;
using System.Net.Http.Json;

namespace __APP_PASCAL__.IntegrationTests;

[Collection(ApiCollection.Name)]
public class ApiTests(ApiFactory factory)
{
    private readonly HttpClient _client = factory.CreateClient();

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
