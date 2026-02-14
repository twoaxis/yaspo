import React, { useState, useContext } from "react";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import {
	faEllipsisVertical,
	faPlus,
	faTrash,
	faSpinner
} from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import NewRecord from "./NewRecord";
import CreateRecord from "./CreateRecord";
import GradesService from "../../../../../services/grades.service";
import { useEffect } from "react";
import { useNavigate, useParams } from "react-router-dom";
import StudentContext from "../../../../../context/StudentContext";
import StudentService from "../../../../../services/student.service";
import { GradeSheetNotFoundError } from "../../../../../errors/grade.errors";
import UpdateVisibility from "./UpdateVisibility";



export const Container = styled.div`
	padding: 40px 60px;
	width: 100%;
	height: 100%;
`;
export const Title = styled.p`
	font-size: 30px;
`;
export const Content = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
	gap: 10px;
`;
export const SpecifiedButton = styled(Button)`
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 8px;
	width: 34px;
	height: 34px;
	border-radius: 9px;
`;
export const List = styled.ul`
	border: solid 1px black;
	border-radius: 10px;
	list-style: none;
	margin-top: 20px;
`;
export const ListItem = styled.li`
	display: block;
	font-size: 18px;
	padding: 15px 30px;
	border-bottom: solid 1px black;
	text-decoration: none;
	display: flex;
	justify-content: space-between;
	align-items: center;

	&:last-child {
		border-bottom: none;
	}
`;
export const DeleteButton = styled(Button)`
	width: 34px;
	height: 34px;
	border-radius: 9px;
	display: flex;
	align-items: center;
	justify-content: center;
	margin-right: 5px;
	background-color: white;
	border: 2px solid gray;
	cursor: pointer;
`;
const FaTrashIcon = styled(FontAwesomeIcon)`
	color: gray;
`;
const FaEllipsisIcon = styled(FontAwesomeIcon)`
	cursor: pointer;
`;

const MenuWrapper = styled.div`
	position: relative;
	display: inline-block;
`;

const DropdownMenu = styled.div`
	position: absolute;
	right: 0;
	top: 110%;
	background: white;
	border: 1px solid #ddd;
	border-radius: 8px;
	box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
	padding: 6px;
	z-index: 10;
	width: 100px;
`;

const MenuButton = styled.button`
	background: none;
	border: none;
	color: red;
	cursor: pointer;
	padding: 6px 10px;
	width: 100%;
	text-align: left;

	&:hover {
		background: #f5f5f5;
	}
`;
const VisableButton = styled(Button)`
	background-color: var(--color-secondary);
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 8px;
	width: 150px;
	height: 34px;
	border-radius: 9px;
	font-size: 13px;
`;
const FaSpinner = styled(FontAwesomeIcon)`
	display: flex;
	margin: 40px auto;
	width: 50px;
	height: 50px;
`;

export default function StudentGradesPage() {
	const { id: sheetId } = useParams();
	const gradeService = new GradesService();
	const studentservice = new StudentService();
	const [records, setRecords] = useState([]);
	const { students, setStudents } = useContext(StudentContext);
	const [showNewRecordModal, setShowNewRecordModal] = useState(false);
	const [showCreateRecordModal, setShowCreateRecordModal] = useState(false);
	const [showVisibilityModal, setShowVisibilityModal] = useState(false);
	const [selectedStudent, setSelectedStudent] = useState(null);
	const [selectedName, setSelectedName] = useState("");
	const [sheetTitle, setSheetTitle] = useState("");
	const [openMenuId, setOpenMenuId] = useState(null);
	const [loading, setloading] = useState(true);

	const navigate = useNavigate();

	const toggleMenu = (id) => {
		setOpenMenuId((prev) => (prev === id ? null : id));
	};
	const closeMenu = (e) => {
		e.stopPropagation();
		setOpenMenuId(null);
	};

	useEffect(() => {
		(async () => {
			try {
				const data = await studentservice.getStudents();
				setStudents(data);
				setloading(false);
			} catch (err) {
				console.error("Failed to fetch students:", err);
			}
		})();
	}, []);

	useEffect(() => {
		(async () => {
			try {
				const response = await gradeService.getGradeRecord(sheetId);
				setRecords(response);
				setloading(false);
				const sheetData = await gradeService.GetGradeSheets();
				const currentSheet = sheetData.find(
					(sheet) => sheet.id === sheetId,
				);
				setSheetTitle(currentSheet ? currentSheet.name : "Grade Sheet");
			} catch (error) {
				if (error instanceof GradeSheetNotFoundError) {
					console.error(error.message);
				} else {
					console.error(
						"Error fetching grade records:",
						error.response?.data || error,
					);
					navigate(-1);
				}
			}
		})();
	}, [sheetId]);
	const handledeleteGrade = async (sheetId) => {
		try {
			await gradeService.deleteGrade(sheetId);
			navigate(-1);
		} catch (error) {
			console.error(
				"Error deleting grade sheet:",
				error.response?.data || error,
			);
		}
	};
	const handleDeleteRecord = async (recordId) => {
		try {
			await gradeService.deleteGradeRecord(sheetId, recordId);
			setRecords((prevRecords) =>
				prevRecords.filter((record) => record.id !== recordId),
			);
		} catch (error) {
			console.error(
				"Error deleting grade record:",
				error.response?.data || error,
			);
		}
	};

	return (
		<Container onClick={closeMenu}>
			<Content>
			<Title>{sheetTitle}</Title>
				
				<Content>
					<DeleteButton onClick={() => handledeleteGrade(sheetId)}>
						<FaTrashIcon icon={faTrash} />
					</DeleteButton>
					<VisableButton onClick={() => setShowVisibilityModal(true)}>
						Update Visibility
					</VisableButton>
					{showVisibilityModal && 
						(<UpdateVisibility onDismiss={() => setShowVisibilityModal(false)}
							sheetId={sheetId} />)
					}
					<SpecifiedButton
						onClick={() => setShowNewRecordModal(true)}
					>
						<FontAwesomeIcon icon={faPlus} size={18} />
					</SpecifiedButton>
				</Content>
			</Content>
			{loading &&
			
								<FaSpinner icon={faSpinner} />
								}
			{showNewRecordModal && (
				<NewRecord
					onDismiss={() => setShowNewRecordModal(false)}
					onContinue={(id, name) => {
						setSelectedStudent(id);
						setSelectedName(name);
						setShowCreateRecordModal(true);
					}}
				/>
			)}
			{showCreateRecordModal && (
				<CreateRecord
					onDismiss={() => setShowCreateRecordModal(false)}
					StudentId={selectedStudent}
					studentName={selectedName}
					sheetId={sheetId}
					onAddRecord={(data) => setRecords(data)}
				/>
			)}
			{records.length === 0 ? (
				""
			) : (
				<List>
					{records.map((record) => (
						<ListItem key={record.id}>
							{
								students?.find(
									(s) => s.id === record.student_id,
								)?.name
							}
							<Content>
								<span style={{ color: "var(--color-primary)" }}>
									{record.grade}
								</span>
								<MenuWrapper>
									<FaEllipsisIcon
										icon={faEllipsisVertical}
										onClick={(e) => {
											e.stopPropagation();
											toggleMenu(record.id);
										}}
									/>
									{openMenuId === record.id && (
										<DropdownMenu>
											<MenuButton
												onClick={() =>
													handleDeleteRecord(
														record.id,
													)
												}
											>
												Delete
											</MenuButton>
										</DropdownMenu>
									)}
								</MenuWrapper>
							</Content>
						</ListItem>
					))}
				</List>
			)}
		</Container>
	);
}
