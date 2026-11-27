using __APP_PASCAL__.Application.Greetings;
using __APP_PASCAL__.Domain.Greetings;
using __APP_PASCAL__.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace __APP_PASCAL__.Infrastructure.Greetings;

public class GreetingRepository(AppDbContext db) : IGreetingRepository
{
    public async Task<IReadOnlyList<Greeting>> GetAllAsync(CancellationToken cancellationToken = default)
        => await db.Greetings.AsNoTracking().OrderBy(g => g.Id).ToListAsync(cancellationToken);
}
