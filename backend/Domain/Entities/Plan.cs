using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Entities;

public class PlanConfig
{
	public Dictionary<string, SingleClassPlan> SingleClassPlans { get; set; } = new();
}

public class SingleClassPlan
{
	public string Id { get; set; } = default!;
	public string Name { get; set; } = default!;
	public decimal Price { get; set; }
	public PlanLimits Limits { get; set; } = default!;
}

public class PlanLimits
{
	public StaffLimits Staff { get; set; } = default!;
	public int Students { get; set; }
}

public class StaffLimits
{
	public int Total { get; set; }
	public int Admins { get; set; }
	public int Educators { get; set; }
}