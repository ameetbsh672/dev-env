using __APP_PASCAL__.Application.Greetings;
using Microsoft.AspNetCore.Mvc;

namespace __APP_PASCAL__.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class GreetingsController(GreetingService greetings) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<GreetingDto>>> GetAll(CancellationToken cancellationToken)
        => Ok(await greetings.GetAllAsync(cancellationToken));
}
