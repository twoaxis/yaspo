import authenticatedAxios from "../lib/authenticated-client";
import { EmailAlreadyExistsError } from "../errors/student.errors";

class StudentService {
	async getStudents() {
		const response = await authenticatedAxios.get("/students");
		return response.data;
	}

	async addStudent(data) {
		try {
			await authenticatedAxios.put("/students", data);
		} catch (err) {
			if (err.response) {
				if (err.response.status === 409) {
					throw new EmailAlreadyExistsError();
				}
			}
			throw err;
		}
	}

	async bulkAddStudents(data) {
		try {
			await authenticatedAxios.post("/students/bulk", data);
		} catch (err) {
			if (err.response) {
				if (err.response.status === 409) {
					throw new EmailAlreadyExistsError();
				}
			}
			throw err;
		}
	}

	async deleteStudent(id) {
		await authenticatedAxios.delete(`/students/${id}`);
	}

	async updateStudent(id, body) {
		try {
			await authenticatedAxios.patch(`/students/${id}`, body);
		} catch (err) {
			if (err.response) {
				if (err.response.status === 409) {
					throw new EmailAlreadyExistsError();
				}
			}
			throw err;
		}
	}

	async resetPassword(id, body) {
		await authenticatedAxios.post(`/students/${id}/password`, body);
	}

	async getClasses(id) {
		const response = await authenticatedAxios.get(`/students/${id}/classes`);
		return response.data;
	}

	async assignClasses(id, classIds) {
		await authenticatedAxios.post(`/students/${id}/classes`, { classIds });
	}
}
export default StudentService;
