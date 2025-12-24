import authenticatedAxios from "../lib/authenticated-client";


class StudentService {
	async getStudents() {
		const response = await authenticatedAxios.get("/students");
		return response.data;
	}

	async addStudent(data) {
		await authenticatedAxios.put("/students", data);
	};

	async deleteStudent(id) {
		await authenticatedAxios.delete(`/students/${id}`);
	};

}
export default StudentService;