using Application.DTOs.Staff;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("staff")]
[ApiController]
[ServiceFilter(typeof(Filters.TenantFilter))]
public class StaffController(StaffService staffService) : ControllerBase
{
    private readonly StaffService _staffService = staffService;

	[HttpGet]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStaff()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var staff = await _staffService.GetStaff(tenant!.Id);

		return Ok(staff);
	}

	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> AddStaff([FromBody] AddStaffRequestDTO request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            var id = await _staffService.AddStaff(tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Email, request.AutogeneratePassword, request.Password, request.SendInstructions, request.Permissions);
			return Ok(new
			{
				id,
			});
		}
        catch (UserExistsException)
        {
            return Conflict();
        }
        catch (InvalidCredentialsException)
        {
            return BadRequest();
        }
		catch(InvalidPermissionException)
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
            await _staffService.UpdateStaff(id, tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Email, request.RegeneratePassword, request.Password, request.Permissions);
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
