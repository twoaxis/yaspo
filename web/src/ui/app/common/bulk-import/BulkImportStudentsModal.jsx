import React, { useState, useContext } from "react";
import styled from "styled-components";
import Papa from "papaparse";
import xlsx from "node-xlsx";
import Modal from "../../../common/prompts/Modal";
import Button from "../../../common/input/Button";
import StudentService from "../../../../services/student.service";
import StudentContext from "../../../../context/StudentContext";
import ErrorNotice from "../../../common/notice/Error";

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

const CheckboxGroup = styled.div`
	display: flex;
	align-items: center;
	margin-bottom: 15px;
	input {
		margin-right: 10px;
		accent-color: #a72222;
		width: 15px;
		height: 15px;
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

export default function BulkImportStudentsModal({ onDismiss }) {
	const studentService = new StudentService();
	const { setStudents } = useContext(StudentContext);

	const [fileData, setFileData] = useState([]);
	const [headers, setHeaders] = useState([]);
	const [nameCol, setNameCol] = useState("");
	const [emailCol, setEmailCol] = useState("");
	const [passwordCol, setPasswordCol] = useState("");
	const [autogeneratePassword, setAutogeneratePassword] = useState(true);
	const [sendInstructions, setSendInstructions] = useState(true);
	const [errorMsg, setErrorMsg] = useState("");
	const [isSubmitting, setIsSubmitting] = useState(false);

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
		if (!nameCol || !emailCol) {
			setErrorMsg("Name and Email columns must be mapped.");
			return;
		}

		if (!autogeneratePassword && !passwordCol) {
			setErrorMsg("Password column must be mapped if autogenerate is disabled.");
			return;
		}

		setIsSubmitting(true);
		setErrorMsg("");

		const payload = fileData.map((row) => {
			const studentData = {
				name: row[nameCol]?.toString()?.trim() || "",
				email: row[emailCol]?.toString()?.trim() || "",
				autogenerate_password: autogeneratePassword,
				send_instructions: sendInstructions,
			};

			if (!autogeneratePassword) {
				studentData.password = row[passwordCol]?.toString()?.trim() || "";
			}

			return studentData;
		}).filter(s => s.name && s.email);

		if (payload.length === 0) {
			setErrorMsg("No valid data found to import.");
			setIsSubmitting(false);
			return;
		}

		try {
			await studentService.bulkAddStudents(payload);
			const updatedStudents = await studentService.getStudents();
			setStudents(updatedStudents);
			onDismiss();
		} catch (err) {
			if (err.name === "EmailAlreadyExistsError") {
				setErrorMsg("One or more emails already exist.");
			} else {
				setErrorMsg(err.message || "Failed to bulk import students.");
			}
		} finally {
			setIsSubmitting(false);
		}
	};

	return (
		<Modal onDismiss={onDismiss}>
			<Title>Bulk Import Students</Title>
			{errorMsg && <p style={{ color: "red", marginBottom: "15px" }}>{errorMsg}</p>}

			{!headers.length > 0 ? (
				<div>
					<p>Upload a CSV or Excel file containing student data.</p>
					<FileInput
						type="file"
						accept=".csv, application/vnd.openxmlformats-officedocument.spreadsheetml.sheet, application/vnd.ms-excel"
						onChange={handleFileUpload}
					/>
				</div>
			) : (
				<div>
					<SelectGroup>
						<label>Name Column</label>
						<select value={nameCol} onChange={(e) => setNameCol(e.target.value)}>
							<option value="">-- Select Column --</option>
							{headers.map((h) => (
								<option key={h} value={h}>{h}</option>
							))}
						</select>
					</SelectGroup>

					<SelectGroup>
						<label>Email Column</label>
						<select value={emailCol} onChange={(e) => setEmailCol(e.target.value)}>
							<option value="">-- Select Column --</option>
							{headers.map((h) => (
								<option key={h} value={h}>{h}</option>
							))}
						</select>
					</SelectGroup>

					<CheckboxGroup>
						<input
							type="checkbox"
							id="autogenerate"
							checked={autogeneratePassword}
							onChange={(e) => setAutogeneratePassword(e.target.checked)}
						/>
						<label htmlFor="autogenerate">Autogenerate password for all students</label>
					</CheckboxGroup>

					{!autogeneratePassword && (
						<SelectGroup>
							<label>Password Column</label>
							<select value={passwordCol} onChange={(e) => setPasswordCol(e.target.value)}>
								<option value="">-- Select Column --</option>
								{headers.map((h) => (
									<option key={h} value={h}>{h}</option>
								))}
							</select>
						</SelectGroup>
					)}

					<CheckboxGroup>
						<input
							type="checkbox"
							id="sendinstructions"
							checked={sendInstructions}
							onChange={(e) => setSendInstructions(e.target.checked)}
							disabled={autogeneratePassword}
						/>
						<label htmlFor="sendinstructions">Send login instructions via email</label>
					</CheckboxGroup>

					<ActionButtons>
						<SubmitButton onClick={handleSubmit} disabled={isSubmitting}>
							{isSubmitting ? "Importing..." : "Import"}
						</SubmitButton>
					</ActionButtons>
				</div>
			)}
		</Modal>
	);
}
