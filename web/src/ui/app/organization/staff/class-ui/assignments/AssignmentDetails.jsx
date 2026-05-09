import { useParams, useNavigate, useOutletContext } from "react-router-dom";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faTrash } from "@fortawesome/free-solid-svg-icons";
import Alert from "../../../../../common/prompts/Alert";
import { useState } from "react";
import AssignmentService from "../../../../../../services/assignment.service";
import { trackEvent } from "../../../../../../lib/analytics";

const assignmentService = new AssignmentService();

const Wrapper = styled.div`
	padding: 40px 60px;
	width: 100%;
`;

const Header = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	margin-bottom: 10px;
`;

const Title = styled.p`
	font-size: 30px;
	margin: 0;
`;

const Actions = styled.div`
	display: flex;
	align-items: center;
	gap: 10px;
`;

const IconButton = styled.button`
	width: 52px;
	height: 52px;
	border-radius: 6px;
	border: 1px solid #ddd;
	background: white;
	display: flex;
	align-items: center;
	justify-content: center;
	cursor: pointer;

	&:hover {
		background: #f5f5f5;
	}
`;

const Points = styled.p`
	font-size: 14px;
	color: #777;
	margin: 10px 0 20px;
`;

const Description = styled.p`
	line-height: 1.7;
	color: #333;
	margin-bottom: 30px;
`;

const Due = styled.p`
	color: var(--color-primary);
	font-weight: 500;
`;
const EditButton = styled(Button)`
	background: var(--Secondary, #5e1919);
	padding: 0 15px;
`;

export default function AssignmentDetails() {
	const { id, classId } = useParams();
	const navigate = useNavigate();
	const { assignments, loadAssignments, pendingDelete, setPendingDelete } =
		useOutletContext();

	const [showAlert, setShowAlert] = useState(false);

	const assignment = assignments.find((a) => a.id === id);

	if (!assignments || assignments.length === 0) {
		return <p>Loading assignment...</p>;
	}

	if (!assignment) {
		return <p>Assignment not found</p>;
	}

	const due = assignment.due_date ? new Date(assignment.due_date) : null;

	const handleDelete = async () => {
		if (pendingDelete) return;
		setPendingDelete(true);
		try {
			await assignmentService.deleteAssignment(id, classId);
			trackEvent("delete_assignment", { assignment_id: id });
			await loadAssignments();
			navigate("/staff/assignments");
		} catch (err) {
			console.error(err);
		} finally {
			setPendingDelete(false);
		}
	};

	return (
		<Wrapper>
			<Header>
				<Title>{assignment.title}</Title>

				<Actions>
					<Button onClick={() => navigate("submissions")}>View Submissions</Button>
					<EditButton onClick={() => navigate("edit")}>
						Edit
					</EditButton>

					<IconButton
						onClick={() => setShowAlert(true)}
						disabled={pendingDelete}
					>
						<FontAwesomeIcon
							icon={faTrash}
							style={{ fontSize: "20px" }}
						/>
					</IconButton>
				</Actions>
			</Header>

			{assignment.max_grade && (
				<Points>{assignment.max_grade} Points</Points>
			)}

			<Description>{assignment.description}</Description>

			{due && !isNaN(due) && (
				<Due>
					Due{" "}
					{due.toLocaleString("en-US", {
						day: "2-digit",
						month: "2-digit",
						year: "numeric",
						hour: "2-digit",
						minute: "2-digit",
					})}
				</Due>
			)}

			{showAlert && (
				<Alert
					title="Delete assignment"
					message={`Are you sure you want to delete "${assignment.title}"?`}
					status="error"
					button="Delete"
					onClose={() => setShowAlert(false)}
					onContinue={handleDelete}
				/>
			)}
		</Wrapper>
	);
}
