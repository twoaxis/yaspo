using Application.DTOs.Student;
using Application.Services;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.ComponentModel.DataAnnotations;

namespace Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class StudentController : ControllerBase
    {
        private readonly StudentService _studentService;
        public StudentController(StudentService studentService)
        {
            _studentService = studentService;
        }

        [HttpPut]
        public async Task<IActionResult> AddStudent([FromBody] AddStudentRequestDTO request)
        {
            try
            {
                // user claims 
                var currentUserId = User.FindFirst("uid")?.Value;
                var userTypeClaim = User.FindFirst("user_type")?.Value;
                var tenantIdClaim = User.FindFirst("tenant_id")?.Value;

                if (string.IsNullOrEmpty(currentUserId) ||
                    string.IsNullOrEmpty(userTypeClaim) ||
                    string.IsNullOrEmpty(tenantIdClaim))
                {
                    return Unauthorized("Invalid token claims");
                }

                // Check user type is staff
                if (!Enum.TryParse<UserType>(userTypeClaim, out var userType) || userType != UserType.STAFF)
                {
                    return Forbid("User must be staff");
                }

                // Check user permission
                var permissionsClaim = User.FindFirst("permissions")?.Value;
                var permissions = permissionsClaim?.Split(',') ?? Array.Empty<string>();

                if (!permissions.Contains("MANAGE_STUDENTS"))
                {
                    return Forbid("User lacks MANAGE_STUDENTS permission");
                }

                if (!Guid.TryParse(tenantIdClaim, out var tenantId))
                {
                    return BadRequest("Invalid tenant ID");
                }

                if (!Guid.TryParse(currentUserId, out var userId))
                {
                    return BadRequest("Invalid user ID");
                }

                var result = await _studentService.AddStudentAsync(request, tenantId, userId);

                return Ok(result);
            }
            catch (ValidationException ex)
            {
                return BadRequest(ex.Message);
            }
          
        }
    }
}
