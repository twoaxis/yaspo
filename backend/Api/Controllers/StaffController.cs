using Application.DTOs.Staff;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers
{
    [Route("Staff")]
    [ApiController]
    public class StaffController(StaffService staffService) : ControllerBase
    {
        private readonly StaffService _staffService = staffService;

        [HttpPut("AddStaff")]
        public async Task<IActionResult> AddStaff([FromBody] AddStaffRequestDTO request)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                await _staffService.AddStaff(tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Email, request.AutogeneratePassword, request.Password, request.SendInstructions);
                return Ok();
            }
            catch (UserExistsException)
            {
                return Conflict();
            }
            catch (InvalidCredentialsException)
            {
                return BadRequest();
            }
        }

        [HttpPost("UpdateStaff/{staffId}")]
        [Authorize(Policy = "RequireManageStaff")]

        public async Task<IActionResult> UpdateStaff([FromRoute] string staffId, [FromBody] UpdateStaffRequestDTO request)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                await _staffService.UpdateStaff(staffId, tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Email, request.RegeneratePassword, request.Password);
                return Ok();
            }
            catch (UserNotFoundException)
            {
                return NotFound();
            }
            catch (InvalidTenantException)
            {
                return Forbid();
            }
            catch (InvalidCredentialsException)
            {
                return BadRequest();
            }
        }

        [HttpDelete("DeleteStaff/{staffId}")]
        [Authorize(Policy = "RequireManageStaff")]
        public async Task<IActionResult> DeleteStaff([FromRoute] string staffId)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                await _staffService.DeleteStaff(tenant!.Id, staffId);
                return Ok();
            }
            catch (UserNotFoundException)
            {
                return NotFound();
            }
            catch (InvalidTenantException)
            {
                return Forbid();
            }
            catch (InvalidUserTypeException)
            {
                return Forbid();
            }
        }
    }
}
