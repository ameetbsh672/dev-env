using __APP_PASCAL__.Domain.Greetings;

namespace __APP_PASCAL__.UnitTests;

public class GreetingTests
{
    [Fact]
    public void Constructor_TrimsMessage()
    {
        var greeting = new Greeting("  hi there  ");

        Assert.Equal("hi there", greeting.Message);
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public void Constructor_BlankMessage_Throws(string message)
    {
        Assert.Throws<ArgumentException>(() => new Greeting(message));
    }
}
