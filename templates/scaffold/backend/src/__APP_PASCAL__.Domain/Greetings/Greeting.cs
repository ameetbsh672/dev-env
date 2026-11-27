namespace __APP_PASCAL__.Domain.Greetings;

// Example entity. Replace with your domain model.
public class Greeting
{
    public int Id { get; private set; }
    public string Message { get; private set; } = string.Empty;

    private Greeting() { } // EF Core

    public Greeting(string message)
    {
        if (string.IsNullOrWhiteSpace(message))
            throw new ArgumentException("Message is required.", nameof(message));

        Message = message.Trim();
    }
}
