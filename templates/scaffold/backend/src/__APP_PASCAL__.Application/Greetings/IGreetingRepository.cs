using __APP_PASCAL__.Domain.Greetings;

namespace __APP_PASCAL__.Application.Greetings;

public interface IGreetingRepository
{
    Task<IReadOnlyList<Greeting>> GetAllAsync(CancellationToken cancellationToken = default);
}
