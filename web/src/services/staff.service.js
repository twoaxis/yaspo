import authenticatedAxios from "../lib/authenticated-client";
import { EmailAlreadyExistsError } from "../errors/student.errors";

class StaffService {
	async getStaff() {
		const response = await authenticatedAxios.get("/staff");
		return response.data;
	}

	async addStaff(data) {
		try {
			await authenticatedAxios.put("/staff", data);
		} catch (err) {
			if (err.response && err.response.status === 409) {
				throw new EmailAlreadyExistsError();
			}
			throw err;
		}
	}

	async bulkAddStaff(data) {
		try {
			await authenticatedAxios.post("/staff/bulk", data);
		} catch (err) {
			if (err.response && err.response.status === 409) {
				throw new EmailAlreadyExistsError();
			}
			throw err;
		}
	}

	async deleteStaff(id) {
		await authenticatedAxios.delete(`/staff/${id}`);
	}

	async updateStaff(id, body) {
		await authenticatedAxios.patch(`/staff/${id}`, body);
	}

	async resetStaffPassword(id, body) {
		await authenticatedAxios.post(`/staff/${id}/password`, body);
	}

	async getClasses(id) {
		const response = await authenticatedAxios.get(`/staff/${id}/classes`);
		return response.data;
	}

	async assignClasses(id, classIds) {
		await authenticatedAxios.post(`/staff/${id}/classes`, { classIds });
	}
}
export default StaffService;
