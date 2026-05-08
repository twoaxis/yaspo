using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Tenant;

public class PaymentDTO
{
    [Required]
    [JsonPropertyName("cardNumber")]
    public string CardNumber { get; set; } = string.Empty;

    [Required]
    [JsonPropertyName("expiry")]
    public string Expiry { get; set; } = string.Empty;

    [Required]
    [JsonPropertyName("cvv")]
    public string Cvv { get; set; } = string.Empty;

    [Required]
    [JsonPropertyName("cardHolderName")]
    public string CardHolderName { get; set; } = string.Empty;
}
