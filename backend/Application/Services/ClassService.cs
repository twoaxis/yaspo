using Application.DTOs.Class;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class ClassService(
	IClassRepository classRepository)
{
	private readonly IClassRepository _classRepository = classRepository;

	public async Task<List<ClassDTO>> GetClasses()
	{
		var classes = await _classRepository.GetAllClasses();
		return [.. classes.Select(c => new ClassDTO
		{
			Id = c.Id,
			Name = c.Name
		})];
	}

	public async Task<ClassDTO> GetClassById(string id)
	{
		var c = await _classRepository.GetClassById(id) ?? throw new InvalidClassException();
		return new ClassDTO
		{
			Id = c.Id,
			Name = c.Name
		};
	}

	public async Task<string> CreateClass(string name)
	{
		var id = Guid.NewGuid().ToString();
		await _classRepository.CreateClass(id, name);
		return id;
	}

	public async Task UpdateClass(string id, string name)
	{
		var _classEntity = await _classRepository.GetClassById(id) ?? throw new InvalidClassException();
		await _classRepository.UpdateClass(id, name);
	}

	public async Task DeleteClass(string id)
	{
		var _classEntity = await _classRepository.GetClassById(id) ?? throw new InvalidClassException();
		await _classRepository.DeleteClass(id);
	}
}
