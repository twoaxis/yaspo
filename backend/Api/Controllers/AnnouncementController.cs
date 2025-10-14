using Application.DTOs.Announcement;
using Application.DTOs.Tenant;
using Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Text.Json;

namespace Api.Controllers
{
    [Route("Announcement")]
    [ApiController]
    public class AnnouncementController(AnnouncementService announcementService) : ControllerBase
    {
        public readonly AnnouncementService _announcementService = announcementService;
       
        [HttpGet("classes/{classId}/announcements")]
        public async Task<IActionResult> GetAnnouncementsByClass(string classId)
        {
            var announcements = await _announcementService.GetAnnouncementsByClass(classId);
            return Ok(announcements);
        }
        [HttpGet("announcements/{id}")]
        [Authorize]
        public async Task<IActionResult> GetAnnouncementById(int id)
        {
            var announcement = await _announcementService.GetAnnouncementById(id);
            if (announcement == null) return NotFound();
            return Ok(announcement);
        }
        [HttpPost("announcements")]
        [Authorize(Policy = "RequireStaff")]
        [Authorize(Policy = "RequireEducator")]
        public async Task<IActionResult> CreateAnnouncement([FromBody] CreateAnnouncementDto dto)
        {
            var tenantClaim = User.FindFirst("tenant")?.Value;
            if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();

            var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim);

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var announcement = await _announcementService.CreateAnnouncement(dto);
            return CreatedAtAction(nameof(GetAnnouncementById), new { id = announcement.Id }, announcement);
        }
        [HttpDelete("announcements/{id}")]
        public async Task<IActionResult> DeleteAnnouncement(int id, [FromQuery] string userId)
        {
            try
            {
                await _announcementService.DeleteAnnouncement(id, userId);
                return NoContent();
            }
            catch (KeyNotFoundException)
            {
                return NotFound();
            }
            catch (UnauthorizedAccessException)
            {
                return Forbid();
            }
        }
    }
}
