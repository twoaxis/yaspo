import Modal from "../../../../common/prompts/Modal";
import Button from "../../../../common/input/Button";
import styled from "styled-components";
import { useState } from "react";
import DateModal from "./DateModel";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faCalendarAlt, faX } from "@fortawesome/free-solid-svg-icons";
import ErrorNotice from "../../../../common/notice/Error";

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
	onFinish,
	onCancel,
	mode = "create",
	initialData = {},
	pending = false,
}) {
	const [openDate, setOpenDate] = useState(false);
	const [title, setTitle] = useState(initialData.title || "");
	const [description, setDescription] = useState(
		initialData.description || "",
	);
	const [marks, setMarks] = useState(initialData.marks || "");
	const [date, setDate] = useState(initialData.date || null);
	const [visible, setVisible] = useState(initialData.visible ?? false);

	const marksError =
		marks !== "" && (Number(marks) <= 0 || Number(marks) > 100);

	const isFormValid =
		title.trim() &&
		description.trim() &&
		Number(marks) > 0 &&
		Number(marks) <= 100 &&
		date?.fullDate;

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
					<DateField onClick={() => !pending && setOpenDate(true)}>
						<Input
							value={date?.date || ""}
							placeholder="DD/MM/YYYY"
							readOnly
							style={{ width: "100%" }}
						/>
						<CalendarIcon>
							<FontAwesomeIcon icon={faCalendarAlt} size={18} />
						</CalendarIcon>
					</DateField>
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
					onClick={onCancel}
					disabled={pending}
				>
					<FontAwesomeIcon icon={faX} size="18" /> Cancel
				</button>

				<Button
					disabled={!isFormValid || pending}
					onClick={() =>
						onFinish &&
						onFinish({
							title,
							description,
							marks,
							date: date.fullDate,
							visible,
						})
					}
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
