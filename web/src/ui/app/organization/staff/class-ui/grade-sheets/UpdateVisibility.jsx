import React, { useEffect, useState } from "react";
import Modal from "../../../../../common/prompts/Modal";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import GradesService from "../../../../../../services/grades.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { useParams } from "react-router-dom";

const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	padding-top: 20px;
`;
const Title = styled.p`
	margin-bottom: 10px;
	font-size: 24px;
`;
const ButtonContainer = styled(Button)`
	width: 100%;
	margin-top: 20px;
`;
const Checkbox = styled.input`
	border: 1px solid #838383;
	border-radius: 8px;
	outline: none;
    margin-inline: 5px;
	accent-color: var(--color-primary);
`;
export default function UpdateVisibility({ onDismiss, sheetId }) {
	const gradeService = new GradesService();
	const [visible, setvisible] = useState(false);
	const { classId } = useParams();

	useEffect(() => {
		const fetchVisibility = async () => {
			try {
				const result = await gradeService.GetGradeSheets(classId);
				const sheet = result.find(item => item.id === sheetId);
				setvisible(sheet.visible);
			} catch (err) {
				// No action needed if fetch fails
			}
		};
		fetchVisibility();
	}, [sheetId]);
		const handleSubmit = async (e) => {
		e.preventDefault();
		try {
			await gradeService.updateGradeVisibility(sheetId, visible, classId);
			trackEvent("update_grade_visibility", { sheet_id: sheetId, visible });
			onDismiss();
		} catch (error) {
			console.error("error" , error.response?.data);
		}
	};
	return (
		<>
			<Modal onDismiss={onDismiss}>
				<form onSubmit={handleSubmit}>
					<Title>Grade Sheet Visibility</Title>
					<CheckDiv>

						<Checkbox
							id="visible"
							checked={visible}
							type="checkbox"
							onChange={(e) => setvisible(e.target.checked)
							}
						/>
					<label htmlFor="visible">Visible</label>
						</CheckDiv>

					<ButtonContainer type="submit">
						Update Visibility
					</ButtonContainer>
				</form>
			</Modal>
		</>
	);
}
