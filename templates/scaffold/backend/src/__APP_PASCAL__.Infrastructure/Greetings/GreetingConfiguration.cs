using __APP_PASCAL__.Domain.Greetings;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace __APP_PASCAL__.Infrastructure.Greetings;

public class GreetingConfiguration : IEntityTypeConfiguration<Greeting>
{
    public void Configure(EntityTypeBuilder<Greeting> builder)
    {
        builder.ToTable("Greetings");
        builder.HasKey(g => g.Id);
        builder.Property(g => g.Message).HasMaxLength(200).IsRequired();

        builder.HasData(
            new { Id = 1, Message = "Hello from SQL Server" },
            new { Id = 2, Message = "Hello from Traefik" },
            new { Id = 3, Message = "Hello from Angular" });
    }
}
