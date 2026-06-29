using Application.DTOs.Class;
using Application.DTOs.Staff;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("staff")]
[ApiController]
public class StaffController(StaffService staffService) : ControllerBase
{
    private readonly StaffService _staffService = staffService;

	[HttpGet]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStaff()
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var staff = await _staffService.GetStaff();

		return Ok(staff);
	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStaff([FromRoute] string id)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var staff = await _staffService.GetStaff(id);
			return Ok(staff);
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return Forbid();
		}
	}

	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> AddStaff([FromBody] AddStaffRequestDTO request)
    {
		if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            var id = await _staffService.AddStaff(request.Name, request.Email, request.AutogeneratePassword, request.Password, request.SendInstructions, request.Permissions);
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

	[HttpPost("{id}/classes")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> AssignClasses([FromRoute] string id, [FromBody] AssignClassesDTO request)
	{
		try
		{
			await _staffService.AssignClasses(id, request.ClassIds);
			return Ok();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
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

    [HttpPatch("{id}")]
    [Authorize(Policy = "RequireManageStaff")]
    public async Task<IActionResult> UpdateStaffInfo([FromRoute] string id, [FromBody] UpdateStaffInfoRequestDTO request)
    {
		if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _staffService.UpdateStaffInfo(id, request.Name, request.Email, request.Permissions);
            return Ok();
        }
        catch (UserNotFoundException)
        {
            return NotFound();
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
		if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _staffService.ResetStaffPassword(id, request.AutogeneratePassword, request.Password, request.SendInstructions);
            return Ok();
        }
        catch (UserNotFoundException)
        {
            return NotFound();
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
		if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            await _staffService.DeleteStaff(id);
            return Ok();
        }
        catch (UserNotFoundException)
        {
            return NotFound();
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
		try
		{
			var classes = await _staffService.GetStaffClasses(id);

			return Ok(classes);
		}
		catch (UserNotFoundException)
		{
			return NotFound();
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
