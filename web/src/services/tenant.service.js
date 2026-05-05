import authenticatedAxios from "../lib/authenticated-client";
import { AxiosError } from "axios";
import { WrongPasswordError } from "../errors/tenant.errors";

class TenantService {
	async createSingleClass(plan, name, card) {
		await authenticatedAxios.put("/tenant/single", {
			name,
			plan,
			card
		});
	}

	async createOrganization(plan, name, card) {
		await authenticatedAxios.put("/tenant/organization", {
			name,
			plan,
			card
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

	async getBillingDetails() {
		const response = await authenticatedAxios.get("/tenant/billing");
		return response.data;
	}

	async updatePaymentCard(card) {
		await authenticatedAxios.put("/tenant/billing/card", card);
	}

	async updatePlan(plan) {
		await authenticatedAxios.put("/tenant/billing/plan", { plan });
	}

	async cancelSubscription() {
		await authenticatedAxios.put("/tenant/billing/cancel");
	}
}

export default TenantService;
