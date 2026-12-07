namespace VietDuKy.Api.Models;

public sealed class Landmark
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string Address { get; set; } = string.Empty;
    public string? ImageUrl { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public int ProvinceId { get; set; } = 1;
    public int CategoryId { get; set; } = 1;
    public string Summary { get; set; } = string.Empty;
    public string? OpeningHours { get; set; }
    public string? TicketPriceInfo { get; set; }
    public double AvgRating { get; set; } = 5;
    public int ReviewCount { get; set; }
    public int IsFeatured { get; set; }
    public string Status { get; set; } = "PUBLISHED";
    public string TourCode { get; set; } = string.Empty;
    public double BasePrice { get; set; }
    public string Duration { get; set; } = string.Empty;
    public int IsUnesco { get; set; }
    public string Badges { get; set; } = string.Empty;
    public string Highlights { get; set; } = string.Empty;
    public string TravelStyles { get; set; } = string.Empty;
    public int MaxCapacity { get; set; } = 20;
    public int BookedCount { get; set; }
    public string GuideName { get; set; } = string.Empty;
    public string ManagerName { get; set; } = string.Empty;
    public string ManagerEmail { get; set; } = string.Empty;
    public string? DiscountProposal { get; set; }
    public double? OriginalPrice { get; set; }
    public int IsDraft { get; set; }
    public string? CoverImagePath { get; set; }
    public string? ProvinceName { get; set; }
    public string? Region { get; set; }
    public string? CategoryName { get; set; }
    public DateTime CreatedAtUtc { get; set; }
    public DateTime UpdatedAtUtc { get; set; }
}
