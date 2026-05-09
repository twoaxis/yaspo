import Modal from "../../../../../common/prompts/Modal";
import Button from "../../../../../common/input/Button";
import styled from "styled-components";
import { useState } from "react";
import DateModal from "./DateModel";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faCalendarAlt, faX } from "@fortawesome/free-solid-svg-icons";
import ErrorNotice from "../../../../../common/notice/Error";
import { useNavigate, useParams, useOutletContext } from "react-router-dom";
import AssignmentService from "../../../../../../services/assignment.service";
import { trackEvent } from "../../../../../../lib/analytics";

const Wrapper = styled.div`
	padding: 40px 60px;
	height: 100vh;
	display: flex;
	flex-direction: column;
`;

const Title = styled.p`
	font-size: 30px;
	margin-bottom: 30px;
`;

const Form = styled.div`
	max-width: 700px;
	flex: 1;
`;

const Group = styled.div`
	display: flex;
	align-items: center;
	gap: 15px;
	margin-bottom: 22px;
`;

const Label = styled.label`
	display: block;
	margin-bottom: 8px;
	font-size: 14px;
	width: 20%;
`;

const Input = styled.input`
	width: 50%;
	height: 48px;
	border-radius: 8px;
	border: 1px solid black;
	padding: 0 14px;
	font-size: 14px;
`;

const TextArea = styled.textarea`
	width: 70%;
	height: 150px;
	border-radius: 8px;
	border: 1px solid black;
	padding: 14px;
	resize: none;
`;

const DateField = styled.div`
	position: relative;
	cursor: pointer;
	width: 50%;
`;

const CalendarIcon = styled.span`
	position: absolute;
	left: 300px;
	top: 50%;
	transform: translateY(-50%);
`;

const Checkbox = styled.label`
	display: flex;
	align-items: center;
	gap: 10px;
	margin: 25px 0;
	font-size: 14px;
`;

const Actions = styled.div`
	display: flex;
	justify-content: flex-end;
	gap: 10px;

	.cancel {
		height: 52px;
		padding: 0 25px;
		border-radius: 7px;
		border: none;
		background: var(--color-background-secondary);
		cursor: pointer;
		font-size: 16px;
		display: flex;
		align-items: center;
		justify-content: center;
		color: #5e5d5d;
	}
`;

const CheckBoxInput = styled.input`
	accent-color: var(--color-primary);
`;

export default function CreateNewAssignment({
	mode = "create",
}) {
	const [openDate, setOpenDate] = useState(false);
	const navigate = useNavigate();
	const { id, classId } = useParams();
	const { assignments, loadAssignments } = useOutletContext();
	const assignment = assignments.find((a) => a.id === id);

	const [title, setTitle] = useState(assignment?.title || "");
	const [description, setDescription] = useState(
		assignment?.description || "",
	);
	const [marks, setMarks] = useState(assignment?.max_grade || "");
	const [date, setDate] = useState(
		assignment?.due_date
			? {
					fullDate: new Date(assignment.due_date),
					date: new Date(assignment.due_date).toLocaleDateString(
						"en-US",
					),
				}
			: null,
	);
	const [visible, setVisible] = useState(assignment?.visible ?? false);
	const [pending, setPending] = useState(false);

	const assignmentService = new AssignmentService();

	const marksError =
		marks !== "" && (Number(marks) <= 0 || Number(marks) > 100);

	const isPastDate = date?.fullDate && date.fullDate < new Date() && !(mode === "update" && assignment?.due_date && date.fullDate.getTime() === new Date(assignment.due_date).getTime());

	const isFormValid =
		title.trim() &&
		description.trim() &&
		Number(marks) > 0 &&
		Number(marks) <= 100 &&
		date?.fullDate &&
		!isPastDate;

	const handleSubmit = async () => {
		if (!isFormValid || pending) return;
		setPending(true);
		try {
			const payload = {
				title,
				description,
				max_grade: Number(marks),
				due_date: date.fullDate,
				visible,
			};

			if (mode === "create") {
				const created =
					await assignmentService.createAssignment(payload, classId);
				trackEvent("create_assignment", { title });
				await loadAssignments();
				navigate(`../${created.id}/finish`, { replace: true });
			} else {
				await assignmentService.updateAssignment(id, payload, classId);
				trackEvent("update_assignment", { title });
				await loadAssignments();
				navigate("/staff/assignments");
			}
		} catch (err) {
			console.error(err);
		} finally {
			setPending(false);
		}
	};

	return (
		<Wrapper>
			<Title>
				{mode === "create"
					? "Create New Assignment"
					: "Update Assignment"}
			</Title>

			<Form>
				<Group>
					<Label>Assignment Title:</Label>
					<Input
						placeholder="Algebra Worksheet 1"
						value={title}
						onChange={(e) => setTitle(e.target.value)}
						disabled={pending}
					/>
				</Group>

				<Group>
					<Label
						style={{
							height: "150px",
							display: "flex",
							justifyContent: "flex-start",
						}}
					>
						Description:
					</Label>
					<TextArea
						placeholder="Assignment Content"
						value={description}
						onChange={(e) => setDescription(e.target.value)}
						disabled={pending}
					/>
				</Group>

				<Group>
					<Label>Due Date:</Label>
					<div
						style={{
							display: "flex",
							flexDirection: "column",
							gap: "8px",
							width: "50%",
						}}
					>
						<DateField onClick={() => !pending && setOpenDate(true)} style={{ width: "100%" }}>
							<Input
								value={
									date?.fullDate
										? date.fullDate.toLocaleString()
										: ""
								}
								placeholder="DD/MM/YYYY"
								readOnly
								style={{ width: "100%" }}
							/>
							<CalendarIcon>
								<FontAwesomeIcon icon={faCalendarAlt} size={18} />
							</CalendarIcon>
						</DateField>
						{isPastDate && (
							<ErrorNotice>
								Due date cannot be in the past.
							</ErrorNotice>
						)}
					</div>
				</Group>

				<Group>
					<Label>Total Marks:</Label>
					<div
						style={{
							display: "flex",
							flexDirection: "column",
							gap: "8px",
						}}
					>
						<Input
							placeholder="100"
							style={{ width: "70px" }}
							type="number"
							value={marks}
							onChange={(e) => setMarks(e.target.value)}
							disabled={pending}
						/>
						{marksError && (
							<ErrorNotice>
								Marks must be between 0 and 100.
							</ErrorNotice>
						)}
					</div>
				</Group>

				<Checkbox>
					<CheckBoxInput
						type="checkbox"
						checked={visible}
						onChange={(e) => setVisible(e.target.checked)}
					/>
					<span>Visible to Students</span>
				</Checkbox>
			</Form>
			<Actions>
				<button
					className="cancel"
					onClick={() => navigate("/staff/assignments")}
					disabled={pending}
				>
					<FontAwesomeIcon icon={faX} size="18" /> Cancel
				</button>

				<Button
					disabled={!isFormValid || pending}
					onClick={handleSubmit}
				>
					{pending
						? "Processing..."
						: mode === "create"
							? "Create Assignment"
							: "Update"}
				</Button>
			</Actions>

			{openDate && (
				<Modal width={420} onDismiss={() => setOpenDate(false)}>
					<DateModal
						initialDate={date?.fullDate}
						onSet={(d) => {
							setDate(d);
							setOpenDate(false);
						}}
					/>
				</Modal>
			)}
		</Wrapper>
	);
}
