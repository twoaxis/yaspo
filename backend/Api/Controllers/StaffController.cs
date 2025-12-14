using Application.DTOs.Staff;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Entities;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers
{
    [Route("staff")]
    [ApiController]
    [ServiceFilter(typeof(Filters.TenantFilter))]
    public class StaffController(StaffService staffService) : ControllerBase
    {
        private readonly StaffService _staffService = staffService;

        [HttpPut]
        public async Task<IActionResult> AddStaff([FromBody] AddStaffRequestDTO request)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                await _staffService.AddStaff(tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Title,request.Email, request.AutogeneratePassword, request.Password, request.SendInstructions);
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

        [HttpPatch("{id}")]
        [Authorize(Policy = "RequireManageStaff")]
        public async Task<IActionResult> UpdateStaff([FromRoute] string id, [FromBody] UpdateStaffRequestDTO request)
        {
            bool hasAnyValue = typeof(UpdateStaffRequestDTO).GetProperties()
                .Any(prop =>
                {
                    var value = prop.GetValue(request);
                    if (value == null)
                        return false;

                    if (prop.PropertyType == typeof(string))
                        return !string.IsNullOrEmpty((string?)value);

                    if (prop.PropertyType == typeof(List<string>))
                        return ((ICollection<string>?)value)?.Count > 0;

                    if (prop.PropertyType == typeof(bool))
                        return (bool)value;

                    return true;
                });

            if (!hasAnyValue)
            {
                return BadRequest();
            }

            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            try
            {
                await _staffService.UpdateStaff(id, tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Title, request.Email, request.RegeneratePassword, request.Password, request.Permissions);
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
            catch (InvalidPermissionException)
            {
                return BadRequest();
            }
        }

        [HttpPatch("{id}/selfProfile")]
        [Authorize(Policy = "RequireManageSelfProfile")]
        public async Task<IActionResult> UpdateSelfProfile([FromRoute] string id, [FromBody] UpdateSelfProfileRequestDTO request)
        {
            bool hasAnyValue = false;
            hasAnyValue = !string.IsNullOrEmpty(request.Name) || !string.IsNullOrEmpty(request.Title);
            if (!hasAnyValue)
            {
                return BadRequest();
            }
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
          
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                await _staffService.UpdateSelfProfile(id, tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Title);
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


        [HttpDelete("{id}")]
        [Authorize(Policy = "RequireManageStaff")]
        public async Task<IActionResult> DeleteStaff([FromRoute] string id)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                await _staffService.DeleteStaff(id, tenant!.Id);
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
