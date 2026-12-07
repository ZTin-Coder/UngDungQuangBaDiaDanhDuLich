namespace VietDuKy.Api.Contracts;

public sealed class LandmarkRequest
{
    public string? Name { get; init; }
    public string? Summary { get; init; }
    public string? Description { get; init; }
    public string? Address { get; init; }
    public string? OpeningHours { get; init; }
    public string? TicketPriceInfo { get; init; }
    public double? Latitude { get; init; }
    public double? Longitude { get; init; }
    public double AvgRating { get; init; } = 5;
    public int ReviewCount { get; init; }
    public int IsFeatured { get; init; }
    public string Status { get; init; } = "PUBLISHED";
    public string? TourCode { get; init; }
    public double BasePrice { get; init; }
    public string? Duration { get; init; }
    public int IsUnesco { get; init; }
    public string? Badges { get; init; }
    public string? Highlights { get; init; }
    public string? TravelStyles { get; init; }
    public int MaxCapacity { get; init; } = 20;
    public int BookedCount { get; init; }
    public string? GuideName { get; init; }
    public string? ManagerName { get; init; }
    public string? ManagerEmail { get; init; }
    public string? DiscountProposal { get; init; }
    public double? OriginalPrice { get; init; }
    public int IsDraft { get; init; }
    public string? CoverImagePath { get; init; }
    public string? ImageUrl { get; init; }
    public int ProvinceId { get; init; } = 1;
    public int CategoryId { get; init; } = 1;
    public string? ProvinceName { get; init; }
    public string? Region { get; init; }
    public string? CategoryName { get; init; }
}
