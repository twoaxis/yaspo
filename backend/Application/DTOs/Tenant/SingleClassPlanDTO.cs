using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.DTOs.Tenant;

public class SingleClassPlanDTO
{
	public string Name { get; set; } = default!;
	public decimal Price { get; set; }
	public StaffLimitsDTO Staff { get; set; } = default!;
	public int Students { get; set; }
}
