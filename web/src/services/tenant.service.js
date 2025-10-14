import authenticatedAxios from "../lib/authenticated-client";

class TenantService {

	async createSingleClass(plan, name) {
		await authenticatedAxios.put("/tenant/single", {
			name,
			plan
		});
	}
}

export default TenantService;