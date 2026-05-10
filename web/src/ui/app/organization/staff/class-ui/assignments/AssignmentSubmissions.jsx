import { useEffect, useState, useContext } from "react";
import { useParams, useNavigate } from "react-router-dom";
import styled from "styled-components";
import AssignmentService from "../../../../../../services/assignment.service";
import GradesService from "../../../../../../services/grades.service";
import StudentService from "../../../../../../services/student.service";
import StudentContext from "../../../../../../context/StudentContext";
import Button from "../../../../../common/input/Button";
import { SkeletonPage } from "../../../../../common/skeleton/Skeleton";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faDownload, faTableList } from "@fortawesome/free-solid-svg-icons";
import jsPDF from "jspdf";
import autoTable from "jspdf-autotable";

const assignmentService = new AssignmentService();
const gradesService = new GradesService();
const studentService = new StudentService();

const Wrapper = styled.div`
	padding: 40px 60px;
	width: 100%;
`;

const Header = styled.div`
	display: flex;
	align-items: center;
	margin-bottom: 20px;
`;

const Title = styled.h2`
	font-size: 24px;
	margin: 0;
	flex: 1;
`;

const BackButton = styled.button`
	background: none;
	border: none;
	color: #777;
	cursor: pointer;
	margin-right: 15px;
	font-size: 16px;

	&:hover {
		color: #333;
	}
`;

const Table = styled.table`
	width: 100%;
	border-collapse: collapse;
	background: white;
	border-radius: 8px;
	overflow: hidden;
	box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
`;

const Th = styled.th`
	text-align: left;
	padding: 15px 20px;
	background: #f9f9f9;
	border-bottom: 1px solid #eee;
	color: #555;
	font-weight: 600;
`;

const Td = styled.td`
	padding: 15px 20px;
	border-bottom: 1px solid #eee;
	color: #333;
`;

const EmptyState = styled.div`
	text-align: center;
	padding: 40px;
	color: #777;
	background: #f9f9f9;
	border-radius: 8px;
`;

const ExportButton = styled(Button)`
	width: auto;
	padding: 0 15px;
	background-color: white;
	color: #333;
	border: 1px solid #838383;
	display: flex;
	align-items: center;
	margin-left: 8px;

	&:hover {
		background-color: #f5f5f5;
	}

	&:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}
`;

const ExportFeedback = styled.p`
	font-size: 13px;
	color: ${({ success }) => (success ? "#2e7d32" : "#d32f2f")};
	margin: 0 0 0 8px;
	white-space: nowrap;
`;

export default function AssignmentSubmissions() {
	const { id, classId } = useParams();
	const navigate = useNavigate();
	const { students, setStudents } = useContext(StudentContext);
	const [submissions, setSubmissions] = useState([]);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState(null);
	const [assignmentMaxGrade, setAssignmentMaxGrade] = useState(null);
	const [assignmentTitle, setAssignmentTitle] = useState("");
	const [exporting, setExporting] = useState(false);
	const [exportFeedback, setExportFeedback] = useState(null);

	useEffect(() => {
		const fetchSubmissions = async () => {
			try {
				const data =
					await assignmentService.getAssignmentSubmissions(id, classId);
				setSubmissions(data);

				const assignmentsData =
					await assignmentService.getAssignments(classId);
				const assignment = assignmentsData.find((a) => a.id === id);
				if (assignment) {
					setAssignmentMaxGrade(assignment.max_grade);
					setAssignmentTitle(assignment.title || "");
				}
			} catch (err) {
				console.error(err);
				setError("Failed to load submissions.");
			} finally {
				setLoading(false);
			}
		};

		fetchSubmissions();
	}, [id, classId]);

	const handleGradeUpdate = async (submissionId, grade) => {
		try {
			if (assignmentMaxGrade !== null && grade > assignmentMaxGrade) {
				alert(`Grade cannot be greater than ${assignmentMaxGrade}`);
				return;
			}
			await assignmentService.gradeAssignment(id, submissionId, grade, classId);
			setSubmissions(
				submissions.map((s) =>
					s.id === submissionId ? { ...s, grade } : s,
				),
			);
		} catch (err) {
			console.error(err);
			alert("Failed to update grade.");
		}
	};

	const handleViewFile = async (submissionId) => {
		try {
			const newWindow = window.open("", "_blank");
			if (!newWindow) {
				alert("Please allow popups for this site.");
				return;
			}
			const url = await assignmentService.getSubmissionFile(
				id,
				submissionId,
				classId
			);
			newWindow.location.href = url;
		} catch (err) {
			console.error(err);
			alert("Failed to get file URL.");
		}
	};

	const handleExportToGradeSheet = async () => {
		const gradedSubmissions = submissions.filter(
			(s) => s.grade !== null && s.grade !== undefined && s.grade !== "",
		);

		if (gradedSubmissions.length === 0) {
			setExportFeedback({
				message: "No graded submissions to export.",
				success: false,
			});
			return;
		}

		setExporting(true);
		setExportFeedback(null);

		try {
			let studentList = students;
			if (!studentList || studentList.length === 0) {
				studentList = await studentService.getStudents();
				setStudents(studentList);
			}

			const unmatched = [];
			const records = gradedSubmissions.reduce((acc, s) => {
				const match = studentList.find(
					(st) => st.name.toLowerCase() === (s.studentName || "").toLowerCase(),
				);
				if (match) {
					acc.push({ student_id: match.id, grade: String(s.grade) });
				} else {
					unmatched.push(s.studentName || "Unknown");
				}
				return acc;
			}, []);

			if (records.length === 0) {
				setExportFeedback({
					message: "No student names could be matched. Export cancelled.",
					success: false,
				});
				return;
			}

			const sheetName = assignmentTitle || `Assignment ${id}`;

			const existingSheets = await gradesService.GetGradeSheets(classId);
			const alreadyExported = existingSheets.some((s) => s.name === sheetName);

			if (alreadyExported) {
				setExportFeedback({
					message: `A grade sheet named "${sheetName}" already exists.`,
					success: false,
				});
				return;
			}

			await gradesService.addGrade({ name: sheetName }, classId);

			const sheets = await gradesService.GetGradeSheets(classId);
			const newSheet = sheets
				.filter((s) => s.name === sheetName)
				.sort((a, b) => ((b.created_at || b.id) > (a.created_at || a.id) ? 1 : -1))[0];

			if (!newSheet) throw new Error("Could not find newly created sheet.");

			await gradesService.bulkAddGradeRecords(newSheet.id, records, classId);

			const suffix = unmatched.length > 0 ? ` (${unmatched.length} skipped)` : "";
			setExportFeedback({
				message: `✓ Exported ${records.length} grade(s) to "${sheetName}"${suffix}`,
				success: true,
			});
		} catch (err) {
			console.error("Export to grade sheet failed:", err);
			setExportFeedback({
				message: `Export failed: ${err?.response?.data?.message || err.message || "Please try again."}`,
				success: false,
			});
		} finally {
			setExporting(false);
		}
	};

	const handleDownloadPDF = () => {
		const doc = new jsPDF();
		const tableColumn = ["Student Name", "Submitted At"];
		const tableRows = [];

		submissions.forEach((submission) => {
			const submissionData = [
				submission.studentName,
				new Date(submission.submittedAt).toLocaleString(),
			];
			tableRows.push(submissionData);
		});

		autoTable(doc, {
			head: [tableColumn],
			body: tableRows,
			startY: 20,
			theme: "striped",
		});

		doc.text(`Assignment Submissions`, 14, 15);
		doc.save(`Assignment_${id}_Submissions.pdf`);
	};

	if (loading)
		return (
			<Wrapper>
				<SkeletonPage lines={4} />
			</Wrapper>
		);
	if (error) return <Wrapper>{error}</Wrapper>;

	return (
		<Wrapper>
			<Header>
				<BackButton onClick={() => navigate(`..`)}>
					&larr; Back to Assignment
				</BackButton>
				<Title>Submissions</Title>
				<ExportButton
					size="small"
					onClick={handleDownloadPDF}
				>
					<FontAwesomeIcon icon={faDownload} />
					Download PDF
				</ExportButton>

				<ExportButton
					size="small"
					onClick={handleExportToGradeSheet}
					disabled={exporting || submissions.length === 0}
					title="Creates a new grade sheet"
				>
					<FontAwesomeIcon icon={faTableList} />
					{exporting ? "Exporting..." : "Export to Grade Sheet"}
				</ExportButton>

				{exportFeedback && (
					<ExportFeedback success={exportFeedback.success}>
						{exportFeedback.message}
					</ExportFeedback>
				)}
			</Header>

			{submissions.length === 0 ? (
				<EmptyState>No submissions yet.</EmptyState>
			) : (
				<Table>
					<thead>
						<tr>
							<Th>Student Name</Th>
							<Th>Submitted At</Th>
							<Th>Grade</Th>
							<Th>Actions</Th>
						</tr>
					</thead>
					<tbody>
						{submissions.map((submission) => (
							<tr key={submission.id}>
								<Td>{submission.studentName}</Td>
								<Td>
									{new Date(
										submission.submittedAt,
									).toLocaleString()}
								</Td>
								<Td>
									<input
										type="number"
										min="0"
										max={assignmentMaxGrade || undefined}
										defaultValue={submission.grade ?? ""}
										onBlur={(e) => {
											if (e.target.value !== "") {
												const newGrade = parseInt(
													e.target.value,
													10,
												);
												if (
													assignmentMaxGrade !==
														null &&
													newGrade >
														assignmentMaxGrade
												) {
													alert(
														`Grade cannot be greater than ${assignmentMaxGrade}`,
													);
													e.target.value =
														submission.grade ?? "";
													return;
												}
												handleGradeUpdate(
													submission.id,
													newGrade,
												);
											}
										}}
										style={{
											width: "60px",
											padding: "5px",
											border: "1px solid #ccc",
											borderRadius: "4px",
										}}
									/>
									{assignmentMaxGrade !== null && (
										<span style={{ marginLeft: "5px" }}>
											/ {assignmentMaxGrade}
										</span>
									)}
								</Td>
								<Td>
									<Button
										size="small"
										onClick={() =>
											handleViewFile(submission.id)
										}
									>
										<FontAwesomeIcon
											icon={faDownload}
											style={{ marginRight: "8px" }}
										/>
										View File
									</Button>
								</Td>
							</tr>
						))}
					</tbody>
				</Table>
			)}
		</Wrapper>
	);
}
