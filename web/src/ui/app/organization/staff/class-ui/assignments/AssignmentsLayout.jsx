import { useEffect, useState } from "react";
import { Outlet } from "react-router-dom";
import AssignmentService from "../../../../../../services/assignment.service";

const assignmentService = new AssignmentService();

export default function AssignmentsLayout() {
	const [assignments, setAssignments] = useState([]);
	const [pendingDelete, setPendingDelete] = useState(false);
	const [loading, setLoading] = useState(true);

	const loadAssignments = async () => {
		setLoading(true);
		const data = await assignmentService.getAssignments();
		setAssignments(data);
		setLoading(false);
	};

	useEffect(() => {
		loadAssignments();
	}, []);

	return (
		<Outlet
			context={{
				assignments,
				loadAssignments,
				pendingDelete,
				setPendingDelete,
				loading,
			}}
		/>
	);
}
