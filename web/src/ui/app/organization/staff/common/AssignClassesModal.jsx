import React, { useState, useEffect } from "react";
import styled from "styled-components";
import Modal from "../../../../common/prompts/Modal";
import Button from "../../../../common/input/Button";
import ErrorNotice from "../../../../common/notice/Error";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import Skeleton from "../../../../common/skeleton/Skeleton";
import StudentService from "../../../../../services/student.service";
import StaffService from "../../../../../services/staff.service";
import ClassService from "../../../../../services/class.service";

const Form = styled.form`
	z-index: 2;
	background-color: white;
	border-radius: 15px;
	width: 400px;
	max-width: 90vw;
`;

const Text = styled.p`
	font-size: 24px;
	margin-bottom: 20px;
`;

const ClassList = styled.div`
	max-height: 300px;
	overflow-y: auto;
	margin-bottom: 20px;
	border: 1px solid #eee;
	border-radius: 8px;
	padding: 10px;
`;

const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	padding: 10px 0;
	border-bottom: 1px solid #f5f5f5;

	&:last-child {
		border-bottom: none;
	}
`;

const CheckBox = styled.input`
	accent-color: #a72222;
	width: 18px;
	height: 18px;
	margin-right: 12px;
	cursor: pointer;
`;

const Label = styled.label`
	cursor: pointer;
	flex: 1;
	font-size: 16px;
`;

const SaveButton = styled(Button)`
	width: 100%;
	border-radius: 12px;
`;

const LoadingWrapper = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	padding: 40px;
	font-size: 30px;
	color: #666;
`;

export default function AssignClassesModal({ onDismiss, userTarget, userType }) {
	const [classes, setClasses] = useState([]);
	const [selectedClassIds, setSelectedClassIds] = useState(new Set());
	const [loading, setLoading] = useState(true);
	const [saving, setSaving] = useState(false);
	const [error, setError] = useState("");

	useEffect(() => {
		const fetchData = async () => {
			try {
				const classService = new ClassService();
				const service = userType === "STAFF" ? new StaffService() : new StudentService();

				// Fetch all classes for the organization
				const allClasses = await classService.getClasses();
				setClasses(allClasses || []);

				// Fetch currently assigned classes
				const assignedClasses = await service.getClasses(userTarget.id);
				
				// Initialize selected classes
				const initialSelected = new Set();
				if (Array.isArray(assignedClasses)) {
					assignedClasses.forEach(c => initialSelected.add(c.id || c));
				} else if (typeof assignedClasses === 'string' && assignedClasses !== '') {
					initialSelected.add(assignedClasses);
				}
				
				setSelectedClassIds(initialSelected);
			} catch (err) {
				console.error("Failed to load classes:", err);
				setError("Failed to load classes. Please try again.");
			} finally {
				setLoading(false);
			}
		};

		fetchData();
	}, [userTarget.id, userType]);

	const handleToggleClass = (classId) => {
		const newSelected = new Set(selectedClassIds);
		if (newSelected.has(classId)) {
			newSelected.delete(classId);
		} else {
			newSelected.add(classId);
		}
		setSelectedClassIds(newSelected);
	};

	const handleSubmit = async (e) => {
		e.preventDefault();
		setSaving(true);
		setError("");

		try {
			const service = userType === "STAFF" ? new StaffService() : new StudentService();
			await service.assignClasses(userTarget.id, Array.from(selectedClassIds));
			onDismiss();
		} catch (err) {
			console.error("Failed to assign classes:", err);
			setError("Failed to save class assignments. Please try again.");
			setSaving(false);
		}
	};

	return (
		<Modal onDismiss={onDismiss}>
			<Form onSubmit={handleSubmit}>
				<Text>Assign Classes to {userTarget.name}</Text>
				
				{error && <ErrorNotice>{error}</ErrorNotice>}
				
				{loading ? (
					<LoadingWrapper>
						<Skeleton variant="row" height="40px" />
						<Skeleton variant="row" height="40px" />
						<Skeleton variant="row" height="40px" />
					</LoadingWrapper>
				) : (
					<>
						{classes.length === 0 ? (
							<p style={{ color: "#666", marginBottom: "20px" }}>No classes exist in this organization yet.</p>
						) : (
							<ClassList>
								{classes.map((cls) => (
									<CheckDiv key={cls.id}>
										<CheckBox
											id={`class-${cls.id}`}
											type="checkbox"
											checked={selectedClassIds.has(cls.id)}
											onChange={() => handleToggleClass(cls.id)}
										/>
										<Label htmlFor={`class-${cls.id}`}>{cls.name}</Label>
									</CheckDiv>
								))}
							</ClassList>
						)}

						<SaveButton disabled={saving || classes.length === 0}>
							{saving ? <Skeleton variant="line" width="60px" mb="0" /> : "Save Assignments"}
						</SaveButton>
					</>
				)}
			</Form>
		</Modal>
	);
}
