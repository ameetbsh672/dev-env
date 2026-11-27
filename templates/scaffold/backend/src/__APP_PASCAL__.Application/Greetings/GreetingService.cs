namespace __APP_PASCAL__.Application.Greetings;

public class GreetingService(IGreetingRepository repository)
{
    public async Task<IReadOnlyList<GreetingDto>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        var greetings = await repository.GetAllAsync(cancellationToken);
        return greetings.Select(g => new GreetingDto(g.Id, g.Message)).ToList();
    }
}
