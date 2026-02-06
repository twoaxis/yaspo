import { useState } from "react";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faTrash } from "@fortawesome/free-solid-svg-icons";
import CreateNewAssignment from "./CreateNewAssignment";
import Alert from "../../../../common/prompts/Alert";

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

export default function AssignmentDetails({
	assignment,
	onEdit,
	onDelete,
	pendingDelete,
}) {
	const [editOpen, setEditOpen] = useState(false);
	const [showAlert, setShowAlert] = useState(false);

	if (!assignment) return null;

	const due = assignment.due_date ? new Date(assignment.due_date) : null;

	return (
		<Wrapper>
			<Header>
				<Title>{assignment.title}</Title>

				<Actions>
					<Button>View Submissions</Button>
					<EditButton onClick={() => onEdit && onEdit(assignment)}>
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
			{editOpen && (
				<CreateNewAssignment
					mode="update"
					initialData={{
						title: assignment.title,
						description: assignment.description,
						marks: assignment.max_grade,
						date: {
							fullDate: new Date(assignment.due_date),
							date: new Date(
								assignment.due_date,
							).toLocaleDateString("en-US"),
						},
					}}
					onFinish={(data) => {
						console.log("Updated data:", data);
						setEditOpen(false);
					}}
					onCancel={() => setEditOpen(false)}
				/>
			)}
			{showAlert && (
				<Alert
					title="Delete assignment"
					message={`Are you sure you want to delete "${assignment.title}"?`}
					status="error"
					button="Delete"
					onClose={() => setShowAlert(false)}
					onContinue={() => {
						onDelete && onDelete(assignment.id);
						setShowAlert(false);
					}}
				/>
			)}
		</Wrapper>
	);
}
