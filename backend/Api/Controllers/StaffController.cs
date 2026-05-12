using Application.DTOs.Class;
﻿using Application.DTOs.Staff;
using Application.DTOs.Tenant;
using Application.DTOs.User;
using Application.Services;
using Domain.Enums;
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

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStaff([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var staff = await _staffService.GetStaff(tenant!.Id, id);
			return Ok(staff);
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
	[HttpPost("bulk")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> AddStaffs([FromBody] List<AddStaffRequestDTO> request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var ids = await _staffService.AddStaffs(tenant!.Name, tenant!.Id, tenant!.Type, request);
			return Ok(new
			{
				ids,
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
		catch (InvalidPermissionException)
		{
			return BadRequest();
		}
	}

	[HttpPost("{id}/classes")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> AssignClasses([FromRoute] string id, [FromBody] AssignClassesDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _staffService.AssignClasses(tenant!.Id, id, request.ClassIds);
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
		catch (InvalidPermissionException)
		{
			return BadRequest();
		}
		catch (InvalidClassException)
		{
			return BadRequest();
		}
	}

    [HttpPatch("{id}")]
    [Authorize(Policy = "RequireManageStaff")]
    public async Task<IActionResult> UpdateStaffInfo([FromRoute] string id, [FromBody] UpdateStaffInfoRequestDTO request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _staffService.UpdateStaffInfo(id, tenant!.Id, request.Name, request.Email, request.Permissions);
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
        catch (UserExistsException)
        {
            return Conflict();
        }
        catch (InvalidPermissionException)
        {
            return BadRequest();
        }
    }

    [HttpPost("{id}/password")]
    [Authorize(Policy = "RequireManageStaff")]
    public async Task<IActionResult> ResetStaffPassword([FromRoute] string id, [FromBody] ResetStaffPasswordRequestDTO request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _staffService.ResetStaffPassword(id, tenant!.Id, tenant.Name, request.AutogeneratePassword, request.Password, request.SendInstructions);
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

	[HttpGet("{id}/classes")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> GetStaffClasses([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var classes = await _staffService.GetStaffClasses(tenant!.Id, id);

			if (tenant.Type == TenantType.SINGLE_CLASS)
			{
				return Ok(classes.FirstOrDefault()?.Id ?? string.Empty);
			}

			return Ok(classes);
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
		catch (InvalidPermissionException)
		{
			return BadRequest();
		}
	}
}
