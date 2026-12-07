using Microsoft.EntityFrameworkCore;
using Microsoft.Data.Sqlite;
using VietDuKy.Api.Contracts;
using VietDuKy.Api.Data;
using VietDuKy.Api.Models;

var builder = WebApplication.CreateBuilder(args);
var allowedOrigins = builder.Configuration
    .GetSection("Cors:AllowedOrigins")
    .Get<string[]>() ?? [];
var configuredConnectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException(
        "ConnectionStrings:DefaultConnection is not configured.");
var sqliteConnection = new SqliteConnectionStringBuilder(configuredConnectionString);
if (!Path.IsPathRooted(sqliteConnection.DataSource))
{
    sqliteConnection.DataSource = Path.Combine(
        builder.Environment.ContentRootPath,
        sqliteConnection.DataSource);
}
var connectionString = sqliteConnection.ToString();

builder.Services.AddDbContext<LandmarkDbContext>(options =>
    options.UseSqlite(connectionString));
builder.Services.AddCors(options =>
{
    options.AddPolicy("Development", policy =>
        policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod());
    options.AddPolicy("Configured", policy =>
        policy.WithOrigins(allowedOrigins).AllowAnyHeader().AllowAnyMethod());
});

var app = builder.Build();

app.UseCors(app.Environment.IsDevelopment() ? "Development" : "Configured");

await using (var scope = app.Services.CreateAsyncScope())
{
    var database = scope.ServiceProvider.GetRequiredService<LandmarkDbContext>();
    await database.Database.EnsureCreatedAsync();
    await LandmarkSeedData.AddIfEmptyAsync(database);
}

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));

var landmarks = app.MapGroup("/api/landmarks");

landmarks.MapGet("/", async (
    LandmarkDbContext database,
    CancellationToken cancellationToken) =>
    await database.Landmarks
        .AsNoTracking()
        .OrderBy(item => item.Name)
        .ToListAsync(cancellationToken));

landmarks.MapGet("/{id:int}", async (
    int id,
    LandmarkDbContext database,
    CancellationToken cancellationToken) =>
{
    var landmark = await database.Landmarks
        .AsNoTracking()
        .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
    return landmark is null ? Results.NotFound() : Results.Ok(landmark);
});

landmarks.MapPost("/", async (
    LandmarkRequest request,
    LandmarkDbContext database,
    CancellationToken cancellationToken) =>
{
    var errors = Validate(request);
    if (errors.Count != 0) return Results.ValidationProblem(errors);

    var now = DateTime.UtcNow;
    var landmark = new Landmark
    {
        Name = request.Name?.Trim() ?? string.Empty,
        Summary = request.Summary?.Trim() ?? string.Empty,
        Description = request.Description?.Trim() ?? string.Empty,
        Address = request.Address?.Trim() ?? string.Empty,
        OpeningHours = CleanOptional(request.OpeningHours),
        TicketPriceInfo = CleanOptional(request.TicketPriceInfo),
        Latitude = request.Latitude,
        Longitude = request.Longitude,
        AvgRating = request.AvgRating,
        ReviewCount = request.ReviewCount,
        IsFeatured = request.IsFeatured,
        Status = request.Status.Trim(),
        TourCode = request.TourCode?.Trim() ?? string.Empty,
        BasePrice = request.BasePrice,
        Duration = request.Duration?.Trim() ?? string.Empty,
        IsUnesco = request.IsUnesco,
        Badges = request.Badges?.Trim() ?? string.Empty,
        Highlights = request.Highlights?.Trim() ?? string.Empty,
        TravelStyles = request.TravelStyles?.Trim() ?? string.Empty,
        MaxCapacity = request.MaxCapacity,
        BookedCount = request.BookedCount,
        GuideName = request.GuideName?.Trim() ?? string.Empty,
        ManagerName = request.ManagerName?.Trim() ?? string.Empty,
        ManagerEmail = request.ManagerEmail?.Trim() ?? string.Empty,
        DiscountProposal = CleanOptional(request.DiscountProposal),
        OriginalPrice = request.OriginalPrice,
        IsDraft = request.IsDraft,
        CoverImagePath = CleanOptional(request.CoverImagePath ?? request.ImageUrl),
        ProvinceId = request.ProvinceId,
        CategoryId = request.CategoryId,
        ProvinceName = CleanOptional(request.ProvinceName),
        Region = CleanOptional(request.Region),
        CategoryName = CleanOptional(request.CategoryName),
        CreatedAtUtc = now,
        UpdatedAtUtc = now,
    };

    database.Landmarks.Add(landmark);
    await database.SaveChangesAsync(cancellationToken);
    return Results.Created($"/api/landmarks/{landmark.Id}", landmark);
});

landmarks.MapPut("/{id:int}", async (
    int id,
    LandmarkRequest request,
    LandmarkDbContext database,
    CancellationToken cancellationToken) =>
{
    var errors = Validate(request);
    if (errors.Count != 0) return Results.ValidationProblem(errors);

    var landmark = await database.Landmarks
        .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
    if (landmark is null) return Results.NotFound();

    landmark.Name = request.Name?.Trim() ?? string.Empty;
    landmark.Summary = request.Summary?.Trim() ?? string.Empty;
    landmark.Description = request.Description?.Trim() ?? string.Empty;
    landmark.Address = request.Address?.Trim() ?? string.Empty;
    landmark.OpeningHours = CleanOptional(request.OpeningHours);
    landmark.TicketPriceInfo = CleanOptional(request.TicketPriceInfo);
    landmark.Latitude = request.Latitude;
    landmark.Longitude = request.Longitude;
    landmark.AvgRating = request.AvgRating;
    landmark.ReviewCount = request.ReviewCount;
    landmark.IsFeatured = request.IsFeatured;
    landmark.Status = request.Status.Trim();
    landmark.TourCode = request.TourCode?.Trim() ?? string.Empty;
    landmark.BasePrice = request.BasePrice;
    landmark.Duration = request.Duration?.Trim() ?? string.Empty;
    landmark.IsUnesco = request.IsUnesco;
    landmark.Badges = request.Badges?.Trim() ?? string.Empty;
    landmark.Highlights = request.Highlights?.Trim() ?? string.Empty;
    landmark.TravelStyles = request.TravelStyles?.Trim() ?? string.Empty;
    landmark.MaxCapacity = request.MaxCapacity;
    landmark.BookedCount = request.BookedCount;
    landmark.GuideName = request.GuideName?.Trim() ?? string.Empty;
    landmark.ManagerName = request.ManagerName?.Trim() ?? string.Empty;
    landmark.ManagerEmail = request.ManagerEmail?.Trim() ?? string.Empty;
    landmark.DiscountProposal = CleanOptional(request.DiscountProposal);
    landmark.OriginalPrice = request.OriginalPrice;
    landmark.IsDraft = request.IsDraft;
    landmark.CoverImagePath = CleanOptional(request.CoverImagePath ?? request.ImageUrl);
    landmark.ProvinceId = request.ProvinceId;
    landmark.CategoryId = request.CategoryId;
    landmark.ProvinceName = CleanOptional(request.ProvinceName);
    landmark.Region = CleanOptional(request.Region);
    landmark.CategoryName = CleanOptional(request.CategoryName);
    landmark.UpdatedAtUtc = DateTime.UtcNow;

    await database.SaveChangesAsync(cancellationToken);
    return Results.NoContent();
});

landmarks.MapDelete("/{id:int}", async (
    int id,
    LandmarkDbContext database,
    CancellationToken cancellationToken) =>
{
    var landmark = await database.Landmarks
        .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
    if (landmark is null) return Results.NotFound();

    database.Landmarks.Remove(landmark);
    await database.SaveChangesAsync(cancellationToken);
    return Results.NoContent();
});

app.Run();

static Dictionary<string, string[]> Validate(LandmarkRequest request)
{
    var errors = new Dictionary<string, string[]>();
    if (string.IsNullOrWhiteSpace(request.Name))
    {
        errors["name"] = ["Name is required."];
    }
    else if (request.Name?.Length > 200)
    {
        errors["name"] = ["Name must be 200 characters or fewer."];
    }

    if (request.Description?.Length > 4000)
    {
        errors["description"] = ["Description must be 4000 characters or fewer."];
    }
    if (request.Address?.Length > 500)
    {
        errors["address"] = ["Address must be 500 characters or fewer."];
    }
    if ((request.ImageUrl ?? request.CoverImagePath)?.Length > 2048)
    {
        errors["imageUrl"] = ["ImageUrl must be 2048 characters or fewer."];
    }
    if (request.Latitude is < -90 or > 90)
    {
        errors["latitude"] = ["Latitude must be between -90 and 90."];
    }
    if (request.Longitude is < -180 or > 180)
    {
        errors["longitude"] = ["Longitude must be between -180 and 180."];
    }

    return errors;
}

static string? CleanOptional(string? value) =>
    string.IsNullOrWhiteSpace(value) ? null : value.Trim();
