import { useEffect, useState } from "react";
import { Outlet, useParams } from "react-router-dom";
import AssignmentService from "../../../../../../services/assignment.service";

const assignmentService = new AssignmentService();

export default function AssignmentsLayout() {
	const { classId } = useParams();
	const [assignments, setAssignments] = useState([]);
	const [pendingDelete, setPendingDelete] = useState(false);
	const [loading, setLoading] = useState(true);

	const loadAssignments = async () => {
		setLoading(true);
		const data = await assignmentService.getAssignments(classId);
		setAssignments(data);
		setLoading(false);
	};

	useEffect(() => {
		loadAssignments();
	}, [classId]);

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
