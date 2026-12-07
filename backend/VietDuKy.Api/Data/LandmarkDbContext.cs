using Microsoft.EntityFrameworkCore;
using VietDuKy.Api.Models;

namespace VietDuKy.Api.Data;

public sealed class LandmarkDbContext(DbContextOptions<LandmarkDbContext> options)
    : DbContext(options)
{
    public DbSet<Landmark> Landmarks => Set<Landmark>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Landmark>(entity =>
        {
            entity.HasKey(item => item.Id);
            entity.Property(item => item.Name).HasMaxLength(200).IsRequired();
            entity.Property(item => item.Description).HasMaxLength(4000);
            entity.Property(item => item.Address).HasMaxLength(500);
            entity.Property(item => item.ImageUrl).HasMaxLength(2048);
            entity.Property(item => item.TourCode).HasMaxLength(64);
            entity.Property(item => item.Duration).HasMaxLength(120);
            entity.Property(item => item.Status).HasMaxLength(32).IsRequired();
            entity.HasIndex(item => item.Name);
        });
    }
}
