import authenticatedAxios from "../lib/authenticated-client";
import { AxiosError } from "axios";
import { WrongPasswordError } from "../errors/tenant.errors";

class TenantService {
	async createSingleClass(plan, name, payment) {
		await authenticatedAxios.put("/tenant/single", {
			name,
			plan,
			payment
		});
	}

	async createOrganization(plan, name, payment) {
		await authenticatedAxios.put("/tenant/organization", {
			name,
			plan,
			payment
		});
	}

	async getBillingInfo() {
		const response = await authenticatedAxios.get("/tenant/billing");
		return response.data;
	}

	async updateCard(payment) {
		await authenticatedAxios.post("/tenant/billing/card", payment);
	}

	async cancelSubscription() {
		await authenticatedAxios.post("/tenant/billing/cancel");
	}

	async changePlan(plan) {
		await authenticatedAxios.post("/tenant/billing/plan", { plan });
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
