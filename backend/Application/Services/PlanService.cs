using Domain.Entities;
using Domain.Exceptions;
using Microsoft.Extensions.Options;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services;

public class PlanService(IOptions<PlanConfig> options)
{
	private readonly PlanConfig _config = options.Value;

	public IReadOnlyCollection<SingleClassPlan> GetAllSingleClassPlans()
	   => _config.SingleClassPlans.Values;


	public SingleClassPlan GetSingleClassPlan(string planName)
	{
		if (!_config.SingleClassPlans.TryGetValue(planName, out var plan))
			throw new PlanNotFoundException();
		return plan;
	}

}
