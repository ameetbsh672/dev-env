using __APP_PASCAL__.Application.Greetings;
using Microsoft.Extensions.DependencyInjection;

namespace __APP_PASCAL__.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<GreetingService>();
        return services;
    }
}
