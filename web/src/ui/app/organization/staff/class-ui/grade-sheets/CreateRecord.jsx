import React, { useState } from "react";
import Modal from "../../../../../common/prompts/Modal";
import GradesService from "../../../../../../services/grades.service";
import { trackEvent } from "../../../../../../lib/analytics";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";

const Title = styled.p`
	margin-bottom: 20px;
	font-size: 24px;
`;
const Input = styled.input`
	width: 100%;
	padding: 10px;
	margin-bottom: 20px;
	border: 1px solid black;
	border-radius: 8px;
`;
const ButtonContainer = styled(Button)`
	width: 100%;
`;

export default function CreateRecord({
	onDismiss,
	StudentId,
	sheetId,
	onAddRecord,
}) {
	const gradeService = new GradesService();
	const [grade, setGrade] = useState("");
	const [records, setRecords] = useState([]);

	const handleSubmit = async (e) => {
		e.preventDefault();

		try {
			await gradeService.addGradeRecord(sheetId, StudentId, grade);
			const updatedRecords = await gradeService.getGradeRecord(sheetId);
			setRecords(updatedRecords);
			trackEvent("add_grade_record", { sheet_id: sheetId, student_id: StudentId });
			onAddRecord(updatedRecords);
			onDismiss();
		} catch (error) {
			console.error(
				"Error adding grade record:",
				error.response?.data || error,
			);
		}
	};

	return (
		<Modal width={350} onDismiss={onDismiss}>
			<form onSubmit={handleSubmit}>
				<Title>Add Grade</Title>
				<Input
					type="text"
					placeholder="Enter grade"
					value={grade}
					onChange={(e) => setGrade(e.target.value)}
					required
				/>

				<ButtonContainer type="submit">Add</ButtonContainer>
			</form>
		</Modal>
	);
}
