import authenticatedAxios from "../lib/authenticated-client";
import { UpdateAssignmentNotFoundError } from "../errors/assignment.errors";
import axios, { AxiosError } from "axios";

class AssignmentService {
	async getAssignments(classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/assignments`);
		return response.data;
	}

	async createAssignment({
		title,
		description,
		max_grade,
		due_date,
		visible,
	}, classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.put(`/classes/${classId}/assignments`, {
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
	classId = localStorage.getItem('selectedClass') || 'single'
	) {
		try {
			const response = await authenticatedAxios.post(
				`/classes/${classId}/assignments/${id}`,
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

	async deleteAssignment(id, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.delete(`/classes/${classId}/assignments/${id}`);
	}

	async submitAssignment(id, file, onProgress, classId = localStorage.getItem('selectedClass') || 'single') {
		// Step 1: Get upload URL
		const response = await authenticatedAxios.put(`/classes/${classId}/assignments/${id}/submissions`, {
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
		await authenticatedAxios.post(`/classes/${classId}/assignments/${id}/submissions/confirm`);
	}

	async getAssignmentSubmissions(id, classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/assignments/${id}/submissions`);
		return response.data;
	}

	async getSubmissionFile(id, submissionId, classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/assignments/${id}/submissions/${submissionId}/file`);
		return response.data.url;
	}
	async gradeAssignment(id, submissionId, grade, classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.post(`/classes/${classId}/assignments/${id}/submissions/${submissionId}/grade`, {
			grade: parseInt(grade, 10)
		});
		return response.data;
	}
}

export default AssignmentService;
