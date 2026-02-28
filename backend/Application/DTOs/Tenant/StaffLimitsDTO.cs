using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.DTOs.Tenant;

public class StaffLimitsDTO
{
	public int Total { get; set; }
	public int Admins { get; set; }
	public int Educators { get; set; }
}

