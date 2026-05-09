import React, { useState, useContext } from "react";
import styled from "styled-components";
import Papa from "papaparse";
import xlsx from "node-xlsx";
import Modal from "../../../common/prompts/Modal";
import Button from "../../../common/input/Button";
import GradesService from "../../../../services/grades.service";
import StudentContext from "../../../../context/StudentContext";

const Title = styled.p`
	margin-bottom: 15px;
	font-size: 24px;
`;

const FileInput = styled.input`
	margin-bottom: 15px;
	width: 100%;
`;

const SelectGroup = styled.div`
	margin-bottom: 15px;
	display: flex;
	flex-direction: column;
	label {
		margin-bottom: 5px;
		font-weight: bold;
	}
	select {
		padding: 10px;
		border-radius: 8px;
		border: 1px solid #838383;
	}
`;

const ActionButtons = styled.div`
	display: flex;
	gap: 10px;
	margin-top: 20px;
`;

const SubmitButton = styled(Button)`
	flex: 1;
`;

const SummaryBox = styled.div`
	background: #f8d7da;
	color: #721c24;
	padding: 15px;
	border-radius: 8px;
	margin-bottom: 15px;
	ul {
		margin-top: 10px;
		padding-left: 20px;
	}
`;

export default function BulkImportGradesModal({ onDismiss, sheetId, onAddRecords }) {
	const gradesService = new GradesService();
	const { students } = useContext(StudentContext);

	const [fileData, setFileData] = useState([]);
	const [headers, setHeaders] = useState([]);
	const [nameCol, setNameCol] = useState("");
	const [gradeCol, setGradeCol] = useState("");
	const [errorMsg, setErrorMsg] = useState("");
	const [isSubmitting, setIsSubmitting] = useState(false);
	const [failedNames, setFailedNames] = useState([]);

	const handleFileUpload = (e) => {
		const file = e.target.files[0];
		if (!file) return;

		const fileExtension = file.name.split(".").pop().toLowerCase();

		if (fileExtension === "csv") {
			Papa.parse(file, {
				header: true,
				skipEmptyLines: true,
				complete: (results) => {
					if (results.data.length > 0) {
						setHeaders(Object.keys(results.data[0]));
						setFileData(results.data);
					}
				},
				error: () => setErrorMsg("Failed to parse CSV file."),
			});
		} else if (fileExtension === "xlsx" || fileExtension === "xls") {
			const reader = new FileReader();
			reader.onload = (evt) => {
				try {
					const buffer = evt.target.result;
					const workSheetsFromBuffer = xlsx.parse(buffer);
					if (workSheetsFromBuffer.length > 0) {
						const sheet = workSheetsFromBuffer[0];
						const rows = sheet.data;
						if (rows.length > 0) {
							const headers = rows[0];
							const data = rows.slice(1).map(row => {
								const obj = {};
								headers.forEach((header, i) => {
									obj[header] = row[i] !== undefined ? row[i] : "";
								});
								return obj;
							});
							setHeaders(headers);
							setFileData(data);
						}
					}
				} catch (err) {
					setErrorMsg("Failed to parse Excel file.");
				}
			};
			reader.onerror = () => setErrorMsg("Failed to parse Excel file.");
			reader.readAsArrayBuffer(file);
		} else {
			setErrorMsg("Unsupported file type. Please upload a CSV or Excel file.");
		}
	};

	const handleSubmit = async () => {
		if (!nameCol || !gradeCol) {
			setErrorMsg("Name and Grade columns must be mapped.");
			return;
		}

		setIsSubmitting(true);
		setErrorMsg("");
		setFailedNames([]);

		const payload = [];
		const failed = [];

		fileData.forEach((row) => {
			const rowName = row[nameCol]?.toString()?.trim();
			const rowGrade = row[gradeCol]?.toString()?.trim();

			if (!rowName || !rowGrade) return;

			const matches = students.filter(s => s.name.toLowerCase() === rowName.toLowerCase());

			if (matches.length === 1) {
				payload.push({
					student_id: matches[0].id,
					grade: rowGrade
				});
			} else {
				failed.push(rowName);
			}
		});

		if (payload.length === 0) {
			setErrorMsg("No valid matching student records found to import.");
			if (failed.length > 0) setFailedNames(failed);
			setIsSubmitting(false);
			return;
		}

		try {
			await gradesService.bulkAddGradeRecords(sheetId, payload);

			if (onAddRecords) {
				const updatedRecords = await gradesService.getGradeRecord(sheetId);
				onAddRecords(updatedRecords);
			}

			if (failed.length > 0) {
				alert(`Successfully imported ${payload.length} grades. Failed to add ${failed.length} grades due to duplicate or missing student names.\n\nFailed Names:\n${failed.join(", ")}`);
			} else {
				alert(`Successfully imported ${payload.length} grades.`);
			}
			onDismiss();
		} catch (err) {
			setErrorMsg(err.message || "Failed to bulk import grades.");
			if (failed.length > 0) setFailedNames(failed);
		} finally {
			setIsSubmitting(false);
		}
	};

	return (
		<Modal onDismiss={onDismiss}>
			<Title>Bulk Import Grades</Title>
			{errorMsg && <p style={{ color: "red", marginBottom: "15px" }}>{errorMsg}</p>}

			{!headers.length > 0 ? (
				<div>
					<p>Upload a CSV or Excel file containing student grades.</p>
					<FileInput
						type="file"
						accept=".csv, application/vnd.openxmlformats-officedocument.spreadsheetml.sheet, application/vnd.ms-excel"
						onChange={handleFileUpload}
					/>
				</div>
			) : (
				<div>
					{failedNames.length > 0 && (
						<SummaryBox>
							<p><strong>Warning:</strong> The following names could not be matched perfectly (either missing or duplicated):</p>
							<ul>
								{failedNames.map((name, idx) => (
									<li key={idx}>{name}</li>
								))}
							</ul>
						</SummaryBox>
					)}

					<SelectGroup>
						<label>Student Name Column</label>
						<select value={nameCol} onChange={(e) => setNameCol(e.target.value)}>
							<option value="">-- Select Column --</option>
							{headers.map((h) => (
								<option key={h} value={h}>{h}</option>
							))}
						</select>
					</SelectGroup>

					<SelectGroup>
						<label>Grade Column</label>
						<select value={gradeCol} onChange={(e) => setGradeCol(e.target.value)}>
							<option value="">-- Select Column --</option>
							{headers.map((h) => (
								<option key={h} value={h}>{h}</option>
							))}
						</select>
					</SelectGroup>

					<ActionButtons>
						<SubmitButton onClick={handleSubmit} disabled={isSubmitting}>
							{isSubmitting ? "Importing..." : "Import Grades"}
						</SubmitButton>
					</ActionButtons>
				</div>
			)}
		</Modal>
	);
}
