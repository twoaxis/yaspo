using Application.DTOs.Student;
using Application.Services;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.AspNetCore.Authorization;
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
        [Authorize(Policy = "RequireStaff")]
        [Authorize(Policy = "RequireManageStudents")]
        public async Task<IActionResult> AddStudent([FromBody] AddStudentRequestDTO request)
        { 
                var currentUserId = User.FindFirst("uid")?.Value;
                var userTypeClaim = User.FindFirst("user_type")?.Value;
                var tenantIdClaim = User.FindFirst("tenant_id")?.Value;

                if (string.IsNullOrEmpty(currentUserId) ||
                    string.IsNullOrEmpty(userTypeClaim) ||
                    string.IsNullOrEmpty(tenantIdClaim))
                {
                    return Unauthorized("Invalid token claims");
                }

                if (!ModelState.IsValid)
                {
                    return BadRequest(ModelState);
                }

                await _studentService.AddStudentAsync(request.Name, request.Email, request.AutogeneratePassword, request.Password);

                return Ok();
        }
        [HttpDelete]
        [Authorize(Policy = "RequireStaff")]
        [Authorize(Policy = "RequireManageStudents")]
        public async Task<IActionResult> DeleteStudent(string StudentId)
        {
            var currentUserId = User.FindFirst("uid")?.Value;
            var userTypeClaim = User.FindFirst("user_type")?.Value;
            var tenantIdClaim = User.FindFirst("tenant_id")?.Value;
            if (string.IsNullOrEmpty(currentUserId) ||
                string.IsNullOrEmpty(userTypeClaim) ||
                string.IsNullOrEmpty(tenantIdClaim))
            {
                return Unauthorized("Invalid token claims");
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            await _studentService.DeleteStudentAsync(StudentId);
            return Ok();
        }

    }
}
