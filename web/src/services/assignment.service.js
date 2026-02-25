import authenticatedAxios from "../lib/authenticated-client";
import { UpdateAssignmentNotFoundError } from "../errors/assignment.errors";
import axios, { AxiosError } from "axios";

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

	async submitAssignment(id, file, onProgress) {
		// Step 1: Get upload URL
		const response = await authenticatedAxios.put(`/assignments/${id}/submissions`, {
			size: file.size,
			type: file.type
		});
		const uploadUrl = response.data.upload_url;

		// Step 2: Upload file to S3
		await axios.put(uploadUrl, file, {
			headers: {
				"Content-Type": file.type
			},
			onUploadProgress: (progressEvent) => {
				if (onProgress) {
					const progress = Math.round(
						(progressEvent.loaded * 100) / progressEvent.total
					);
					onProgress(progress);
				}
			}
		});

		// Step 3: Confirm submission
		await authenticatedAxios.post(`/assignments/${id}/submissions/confirm`);
	}

	async getAssignmentSubmissions(id) {
		const response = await authenticatedAxios.get(`/assignments/${id}/submissions`);
		return response.data;
	}

	async getSubmissionFile(id, submissionId) {
		const response = await authenticatedAxios.get(`/assignments/${id}/submissions/${submissionId}/file`);
		return response.data.url;
	}
}

export default AssignmentService;
