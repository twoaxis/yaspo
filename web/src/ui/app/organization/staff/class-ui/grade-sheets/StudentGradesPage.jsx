import React, { useState, useContext } from "react";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import {
	faEllipsisVertical,
	faPlus,
	faTrashAlt,
	faFileImport,
} from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import NewRecord from "./NewRecord";
import CreateRecord from "./CreateRecord";
import GradesService from "../../../../../../services/grades.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { useEffect } from "react";
import { useNavigate, useParams } from "react-router-dom";
import StudentContext from "../../../../../../context/StudentContext";
import StudentService from "../../../../../../services/student.service";
import { GradeSheetNotFoundError } from "../../../../../../errors/grade.errors";
import UpdateVisibility from "./UpdateVisibility";
import Alert from "../../../../../common/prompts/Alert";
import jsPDF from "jspdf";
import autoTable from "jspdf-autotable";
import { faDownload } from "@fortawesome/free-solid-svg-icons";
import BulkImportGradesModal from "../../../../common/bulk-import/BulkImportGradesModal";
import {
	SkeletonCard,
	SkeletonTable,
	SkeletonPage,
	SkeletonOverlay,
} from "../../../../../common/skeleton/Skeleton.jsx";

export const Container = styled.div`
	height: 100vh;
	display: flex;
	flex-direction: column;
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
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
const SpecifiedButton = styled("button")`
	width: 34px;
	height: 34px;
	border-radius: 9px;
	border: 1px solid var(--color-border);
	background: var(--color-primary);
	color: white;
	display: grid;
	place-items: center;
	cursor: pointer;
`;
export const List = styled.ul`
	border: solid 1px black;
	border-radius: 10px;
	list-style: none;
	margin-top: 20px;
`;
export const ListItem = styled.li`
	display: block;
	font-size: 14px;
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
	padding: 0;
	border-radius: 8px;
	display: flex;
	align-items: center;
	justify-content: center;
	background-color: white;
	border: 1px solid #838383;
	cursor: pointer;
	color: #666;

	&:hover {
		color: #a31d1d;
		border-color: #a31d1d;
	}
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
	top: 25px;
	right: 0;
	background: white;
	width: 140px;
	border-radius: 12px;
	border: 1px solid var(--color-border);
	box-shadow: 0 12px 30px #0000001a;
	z-index: 100;
	overflow: hidden;
	text-align: center;
`;

const MenuButton = styled.button`
	cursor: pointer;
	width: 100%;
	display: flex;
	align-items: center;
	gap: 10px;
	text-align: left;
	background: none;
	border: none;
	padding: 12px 12px;
	font-size: 16px;

	&:hover {
		background: var(--color-background-secondary);
	}

	&:disabled {
		opacity: 0.6;
		cursor: not-allowed;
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
export default function StudentGradesPage() {
	const { studentId: sheetId, classId } = useParams();
	const gradeService = new GradesService();
	const studentservice = new StudentService();
	const [records, setRecords] = useState([]);
	const { students, setStudents } = useContext(StudentContext);
	const [showNewRecordModal, setShowNewRecordModal] = useState(false);
	const [showBulkModal, setShowBulkModal] = useState(false);
	const [showCreateRecordModal, setShowCreateRecordModal] = useState(false);
	const [showVisibilityModal, setShowVisibilityModal] = useState(false);
	const [selectedStudent, setSelectedStudent] = useState(null);
	const [selectedName, setSelectedName] = useState("");
	const [sheetTitle, setSheetTitle] = useState("");
	const [openMenuId, setOpenMenuId] = useState(null);
	const [loading, setloading] = useState(true);
	const [showAlert, setShowAlert] = useState(false);
	const [pendingDelete, setPendingDelete] = useState(false);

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
				const response = await gradeService.getGradeRecord(sheetId, classId);
				setRecords(response);
				setloading(false);
				const sheetData = await gradeService.GetGradeSheets(classId);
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
		await gradeService.deleteGrade(sheetId, classId);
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
			await gradeService.deleteGradeRecord(sheetId, recordId, classId);
			trackEvent("delete_grade_record", {
				sheet_id: sheetId,
				record_id: recordId,
			});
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
	const handleDeleteSheet = async () => {
		try {
			setPendingDelete(true);
			await gradeService.deleteGrade(sheetId, classId);
			trackEvent("delete_grade_sheet", { sheet_id: sheetId });
			setShowAlert(false);
			navigate(-1);
		} catch (error) {
			console.error(
				"Error deleting grade sheet:",
				error.response?.data || error,
			);
		} finally {
			setPendingDelete(false);
		}
	};

	const handleDownloadPDF = () => {
		const doc = new jsPDF();
		const tableColumn = ["Student Name", "Grade"];
		const tableRows = [];

		records.forEach((record) => {
			const studentName =
				students?.find((s) => s.id === record.student_id)?.name ||
				"Unknown";
			const recordData = [studentName, record.grade];
			tableRows.push(recordData);
		});

		autoTable(doc, {
			head: [tableColumn],
			body: tableRows,
			startY: 20,
			theme: "striped",
		});

		doc.text(`${sheetTitle} Grades`, 14, 15);
		doc.save(`${sheetTitle}_Grades.pdf`);
	};

	return (
		<Container onClick={closeMenu}>
			<Content>
				<Title>{sheetTitle}</Title>

				<Content>
					<DeleteButton
						onClick={() => setShowAlert(true)}
						disabled={pendingDelete}
						aria-label="Delete grade sheet"
					>
						<FontAwesomeIcon icon={faTrashAlt} />
					</DeleteButton>

					<VisableButton
						onClick={handleDownloadPDF}
						style={{
							width: "auto",
							padding: "0 15px",
							backgroundColor: "white",
							color: "#666",
							border: "1px solid #838383",
						}}
					>
						<FontAwesomeIcon icon={faDownload} />
						Download PDF
					</VisableButton>

					<VisableButton onClick={() => setShowVisibilityModal(true)}>
						Update Visibility
					</VisableButton>
					{showVisibilityModal && (
						<UpdateVisibility
							onDismiss={() => setShowVisibilityModal(false)}
							sheetId={sheetId}
						/>
					)}
					<SpecifiedButton
						onClick={() => setShowBulkModal(true)}
						title="Import CSV/Excel"
					>
						<FontAwesomeIcon icon={faFileImport} size={18} />
					</SpecifiedButton>
					<SpecifiedButton
						onClick={() => setShowNewRecordModal(true)}
						title="Add Grade Record"
					>
						<FontAwesomeIcon icon={faPlus} size={18} />
					</SpecifiedButton>
				</Content>
			</Content>
			{loading && <SkeletonTable rows={6} />}
			{showBulkModal && (
				<BulkImportGradesModal
					onDismiss={() => setShowBulkModal(false)}
					sheetId={sheetId}
					onAddRecords={(data) => setRecords(data)}
				/>
			)}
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
												<FontAwesomeIcon
													icon={faTrashAlt}
												/>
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
			{showAlert && (
				<Alert
					title="Delete Grade Sheet"
					message={`Are you sure you want to delete "${sheetTitle}"?`}
					status="error"
					button={pendingDelete ? "Deleting..." : "Delete"}
					onClose={() => setShowAlert(false)}
					onContinue={handleDeleteSheet}
				/>
			)}
		</Container>
	);
}
