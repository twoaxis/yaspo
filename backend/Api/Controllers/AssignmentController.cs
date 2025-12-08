using Application.DTOs.Assignment;
using Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Collections.Generic;
using System.Security.Claims;

namespace Api.Controllers
{
    [Route("assignments")]
    [ApiController]
    public class AssignmentController(AssignmentService assignmentService) : ControllerBase
    {
        public readonly AssignmentService _assignmentService = assignmentService;

        [HttpPost]
        [Authorize(Policy = "RequireEducator")]
        public async Task<IActionResult> CreateAssignment([FromBody] CreateAssignmentDTO request)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
            var id = await _assignmentService.CreateAssignmentAsync(request, userId);
            return StatusCode(StatusCodes.Status201Created, new { id });
        }

        [HttpPut("{id}")]
        [Authorize(Policy = "RequireEducator")]
        public async Task<IActionResult> UpdateAssignment([FromRoute] string id, [FromBody] UpdateAssignmentDTO request)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
            try
            {
                await _assignmentService.UpdateAssignmentAsync(id, request, userId);
                return NoContent();
            }
            catch (KeyNotFoundException)
            {
                return NotFound();
            }
        }

        [HttpDelete("{id}")]
        [Authorize(Policy = "RequireEducator")]
        public async Task<IActionResult> DeleteAssignment([FromRoute] string id)
        {
            var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
            await _assignmentService.DeleteAssignmentAsync(id);
            return NoContent();
        }
    }
}
