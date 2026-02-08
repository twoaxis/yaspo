import authenticatedAxios from "../lib/authenticated-client";
import { UpdateAssignmentNotFoundError } from "../errors/assignment.errors";
import { AxiosError } from "axios";

class AssignmentService {
	async getAssignments() {
		const response = await authenticatedAxios.get("/assignments");
		return response.data;
	}

	async createAssignment({
		title,
		description,
		max_grade,
		due_date,
		visible,
	}) {
		const response = await authenticatedAxios.put("/assignments", {
			title,
			description,
			max_grade,
			due_date,
			visible,
		});
		return response.data;
	}

	async updateAssignment(
		id,
		{ title, description, max_grade, due_date, visible },
	) {
		try {
			const response = await authenticatedAxios.post(
				`/assignments/${id}`,
				{
					title,
					description,
					max_grade,
					due_date,
					visible,
				},
			);
			return response.data;
		} catch (error) {
			if (error instanceof AxiosError && error.response?.status === 404) {
				throw new UpdateAssignmentNotFoundError();
			}
			throw error;
		}
	}

	async deleteAssignment(id) {
		await authenticatedAxios.delete(`/assignments/${id}`);
	}
}

export default AssignmentService;
