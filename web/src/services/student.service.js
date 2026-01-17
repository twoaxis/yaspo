import authenticatedAxios from "../lib/authenticated-client";
import { EmailAlreadyExistsError , UserDoesNotExistError } from "../errors/student.errors";



class StudentService {
	async getStudents() {
		try {
			const response = await authenticatedAxios.get("/students");
			return response.data;
		} catch (err) {
			if (err.response?.status === 404) {
				throw new UserDoesNotExistError();
			}
			throw err;
		}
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

	async deleteStudent(id) {
		try {
			await authenticatedAxios.delete(`/students/${id}`);
		} catch (err) {
			if (err.response?.status === 404) {
				throw new UserDoesNotExistError();
			}
			throw err;
		}
	}

}
export default StudentService;