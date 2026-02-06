import { useState, useEffect } from "react";
import AssignmentService from "../../../../../services/assignment.service";
import CreateNewAssignment from "./CreateNewAssignment";
import FinishAssignment from "./FinishAssignment";
import AssignmentsDisplay from "./AssignmentsDisplay";

const assignmentService = new AssignmentService();

export default function AssignmentsPage() {
	const [step, setStep] = useState("assignments");
	const [assignments, setAssignments] = useState([]);

	useEffect(() => {
		loadAssignments();
	}, []);

	const loadAssignments = async () => {
		const data = await assignmentService.getAssignments();
		setAssignments(data);
	};

	const handleCreate = async (formData) => {
		try {
			const isoDate = formData.date.toISOString();

			await assignmentService.createAssignment({
				title: formData.title,
				description: formData.description,
				max_grade: Number(formData.marks),
				due_date: isoDate,
			});

			await loadAssignments();
			setStep("finish");
		} catch (e) {
			console.error("Create assignment failed", e);
		}
	};

	return (
		<>
			{step === "assignments" && (
				<AssignmentsDisplay
					assignments={assignments}
					onNew={() => setStep("create")}
				/>
			)}

			{step === "create" && (
				<CreateNewAssignment
					onFinish={handleCreate}
					onCancel={() => setStep("assignments")}
				/>
			)}

			{step === "finish" && (
				<FinishAssignment onFinish={() => setStep("assignments")} />
			)}
		</>
	);
}
