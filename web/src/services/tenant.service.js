import authenticatedAxios from "../lib/authenticated-client";
import { AxiosError } from "axios";
import { WrongPasswordError } from "../errors/tenant.errors";

class TenantService {
	async createSingleClass(plan, name) {
		await authenticatedAxios.put("/tenant/single", {
			name,
			plan,
		});
	}

	async createOrganization(plan, name) {
		await authenticatedAxios.put("/tenant/organization", {
			name,
			plan,
		});
	}

	async updateClassName(newName) {
		const response = await authenticatedAxios.post("/tenant", {
			name: newName,
		});
		return response.data;
	}

	async deleteTenant(password) {
		try {
			const response = await authenticatedAxios.delete("/tenant", {
				data: { password },
			});
			return response.data;

		} catch (error) {
			if (error instanceof AxiosError && error.response?.status === 403) {
				throw new WrongPasswordError();
			}
			throw error;
		}
	}
}

export default TenantService;
