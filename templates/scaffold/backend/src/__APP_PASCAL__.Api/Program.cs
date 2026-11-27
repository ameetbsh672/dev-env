using __APP_PASCAL__.Application;
using __APP_PASCAL__.Infrastructure;
using __APP_PASCAL__.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddHealthChecks();
builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);

var app = builder.Build();

// Apply migrations on startup in Development so a fresh database is ready.
if (app.Environment.IsDevelopment())
{
    using var scope = app.Services.CreateScope();
    scope.ServiceProvider.GetRequiredService<AppDbContext>().Database.Migrate();
}

app.MapControllers();
app.MapHealthChecks("/api/health");

app.Run();

// Lets the integration test project reference this entry point.
public partial class Program { }
