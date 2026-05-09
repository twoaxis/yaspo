import React, { useEffect, useState } from "react";
import Modal from "../../../../../common/prompts/Modal";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import GradesService from "../../../../../../services/grades.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { useParams } from "react-router-dom";

const Title = styled.p`
	margin-bottom: 10px;
	font-size: 24px;
`;
const ButtonContainer = styled(Button)`
	width: 100%;
	margin-top: 20px;
`;
const AddInput = styled.input`
	width: 100%;
	padding: 10px;
	border: 1px solid #838383;
	border-radius: 8px;
	outline: none;
	margin-top: 10px;
`;
export default function AddSheetModal({ onDismiss, onAddSheet }) {
	const { classId } = useParams();
	const gradeService = new GradesService();
	const [sheetName, setSheetName] = useState({ name: "" });

	const handleSubmit = async (e) => {
		e.preventDefault();
		if (!sheetName.name) return;

		try {
			await gradeService.addGrade({
				name: sheetName.name,
			}, classId);
			const updatedSheets = await gradeService.GetGradeSheets(classId);
			trackEvent("create_grade_sheet", { name: sheetName.name });
			onAddSheet(updatedSheets);
			onDismiss();
		} catch (error) {
			alert("Failed to create grade sheet");
		}
	};
	return (
		<>
			<Modal onDismiss={onDismiss}>
				<form onSubmit={handleSubmit}>
					<Title>Add Grade Sheet</Title>
					<AddInput
						type="text"
						value={sheetName.name}
						onChange={(e) =>
							setSheetName({ ...sheetName, name: e.target.value })
						}
						placeholder="Enter sheet name"
						required
					/>
					<ButtonContainer type="submit">
						Create Sheet
					</ButtonContainer>
				</form>
			</Modal>
		</>
	);
}
