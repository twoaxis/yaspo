import { useState, useEffect } from "react";
import AssignmentService from "../../../../../services/assignment.service";
import CreateNewAssignment from "./CreateNewAssignment";
import FinishAssignment from "./FinishAssignment";
import AssignmentsDisplay from "./AssignmentsDisplay";
import AssignmentDetails from "./AssignmentDetails";

const assignmentService = new AssignmentService();

export default function AssignmentsPage() {
	const [step, setStep] = useState("assignments");
	const [assignments, setAssignments] = useState([]);
	const [selectedAssignment, setSelectedAssignment] = useState(null);
	const [assignmentToUpdate, setAssignmentToUpdate] = useState(null);

	const [pendingCreate, setPendingCreate] = useState(false);
	const [pendingUpdate, setPendingUpdate] = useState(false);
	const [pendingDelete, setPendingDelete] = useState(false);

	useEffect(() => {
		loadAssignments();
	}, []);

	const loadAssignments = async () => {
		const data = await assignmentService.getAssignments();
		console.log("RAW API data:", data);

		setAssignments(data);
	};

	const handleCreate = async (formData) => {
		setPendingCreate(true);
		try {
			const isoDate = formData.date.toISOString();
			await assignmentService.createAssignment({
				title: formData.title,
				description: formData.description,
				max_grade: Number(formData.marks),
				due_date: isoDate,
				visible: formData.visible,
			});

			const data = await assignmentService.getAssignments();
			setAssignments(data);
			setSelectedAssignment(data[0]);
			setStep("finish");
		} catch (e) {
			console.error("Create assignment failed", e);
		} finally {
			setPendingCreate(false);
		}
	};

	const handleDelete = async (assignmentId) => {
		setPendingDelete(true);
		try {
			await assignmentService.deleteAssignment(assignmentId);
			await loadAssignments();
			setStep("assignments");
		} catch (e) {
			console.error("Delete failed", e);
		} finally {
			setPendingDelete(false);
		}
	};

	return (
		<>
			{step === "assignments" && (
				<AssignmentsDisplay
					assignments={assignments}
					onNew={() => setStep("create")}
					onSelect={(assignment) => {
						setSelectedAssignment(assignment);
						setStep("details");
					}}
				/>
			)}

			{step === "create" && (
				<CreateNewAssignment
					pending={pendingCreate}
					onFinish={handleCreate}
					onCancel={() => setStep("assignments")}
				/>
			)}

			{step === "finish" && (
				<FinishAssignment onView={() => setStep("details")} />
			)}

			{step === "details" && (
				<AssignmentDetails
					assignment={selectedAssignment}
					pendingDelete={pendingDelete}
					onEdit={(assignment) => {
						setAssignmentToUpdate(assignment);
						setStep("update");
					}}
					onDelete={handleDelete}
				/>
			)}

			{step === "update" && (
				<CreateNewAssignment
					mode="update"
					initialData={{
						title: assignmentToUpdate.title,
						description: assignmentToUpdate.description,
						marks: assignmentToUpdate.max_grade,
						visible: assignmentToUpdate.visible,
						date: {
							fullDate: new Date(assignmentToUpdate.due_date),
							date: new Date(
								assignmentToUpdate.due_date,
							).toLocaleDateString("en-US"),
						},
					}}
					pending={pendingUpdate}
					onFinish={async (data) => {
						setPendingUpdate(true);
						try {
							await assignmentService.updateAssignment(
								assignmentToUpdate.id,
								{
									title: data.title,
									description: data.description,
									max_grade: Number(data.marks),
									due_date: data.date.toISOString(),
									visible: data.visible,
								},
							);

							await loadAssignments();
							setStep("assignments");
						} finally {
							setPendingUpdate(false);
						}
					}}
					onCancel={() => setStep("assignments")}
				/>
			)}
		</>
	);
}
