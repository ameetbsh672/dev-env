using __APP_PASCAL__.Infrastructure.Persistence;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace __APP_PASCAL__.IntegrationTests;

// The real API against the shared SQL Server (devenv-sqlserver). Set TEST_CONNECTION_STRING to override.
// The test database is deleted once per test run; the API migrates it again on startup.
// Tests share it, so each test creates its own uniquely named data.
public class ApiFactory : WebApplicationFactory<Program>
{
    private static readonly string ConnectionString =
        Environment.GetEnvironmentVariable("TEST_CONNECTION_STRING")
        ?? $"Server=devenv-sqlserver,1433;Database=__APP_TEST_DB__;User Id=sa;Password={Environment.GetEnvironmentVariable("MSSQL_SA_PASSWORD")};TrustServerCertificate=True";

    public ApiFactory()
    {
        var database = new SqlConnectionStringBuilder(ConnectionString).InitialCatalog;
        if (!database.EndsWith("_test_db", StringComparison.Ordinal))
            throw new InvalidOperationException($"Refusing to delete '{database}': test database names must end in _test_db.");

        var options = new DbContextOptionsBuilder<AppDbContext>().UseSqlServer(ConnectionString).Options;
        using var db = new AppDbContext(options);
        db.Database.EnsureDeleted();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
        => builder.UseSetting("ConnectionStrings:Default", ConnectionString);
}

// One factory (and one database reset) for all test classes marked [Collection(ApiCollection.Name)].
[CollectionDefinition(Name)]
public class ApiCollection : ICollectionFixture<ApiFactory>
{
    public const string Name = "api";
}
