import { React, useState, useContext } from "react";
import Modal from "../../../../../common/prompts/Modal";
import InputField from "../../../../../common/input/InputField";
import Error from "../../../../../common/notice/Error";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import StudentContext from "../../../../../../context/StudentContext";
import StudentService from "../../../../../../services/student.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { EmailAlreadyExistsError } from "../../../../../../errors/student.errors";

const Form = styled.form`
	z-index: 2;
	background-color: white;
	border-radius: 15px;
`;
const Text = styled.p`
	font-size: 24px;
`;
const CreationButton = styled(Button)`
	margin-top: 20px;
	width: 100%;
	border-radius: 12px;
`;
const CreationDiv = styled.div`
	display: flex;
	justify-content: center;
`;

export default function UpdateStudentModal({
	onDismiss,
	studentData,
	setSelectedStudent,
}) {
	const studentservice = new StudentService();
	const { setStudents } = useContext(StudentContext);
	const [serverError, setServerError] = useState("");

	const [student, setStudent] = useState({
		name: studentData?.name || "",
		email: studentData?.email || "",
	});

	const [error, setError] = useState({
		name: "",
		email: "",
	});

	function Validated() {
		const newErrors = { name: "", email: "" };
		if (!student.name) newErrors.name = "Name is required";
		if (!student.email) newErrors.email = "Email is required";
		setError(newErrors);
		return !newErrors.name && !newErrors.email;
	}

	const handleSubmit = async (e) => {
		e.preventDefault();
		if (!Validated()) return;

		try {
			await studentservice.updateStudent(studentData.id, student);

			const updatedStudents = await studentservice.getStudents();
			setStudents(updatedStudents);

			setSelectedStudent({ ...studentData, ...student });

			trackEvent("update_student", { student_id: studentData.id });

			onDismiss();
		} catch (err) {
			if (err instanceof EmailAlreadyExistsError) {
				setServerError("Email already exists.");
			} else {
				setServerError(err.message);
			}
		}
	};

	return (
		<Modal onDismiss={onDismiss}>
			<Form onSubmit={handleSubmit}>
				<Text>Update Student Information</Text>

				<InputField
					id="name"
					label="Name"
					name="name"
					type="text"
					value={student.name}
					onChange={(e) =>
						setStudent({ ...student, name: e.target.value })
					}
				/>
				{error.name && <Error>{error.name}</Error>}

				<InputField
					id="email"
					label="E-mail"
					name="email"
					type="email"
					value={student.email}
					onChange={(e) =>
						setStudent({ ...student, email: e.target.value })
					}
				/>
				{error.email && <Error>{error.email}</Error>}
				{serverError && <Error>{serverError}</Error>}

				<CreationDiv>
					<CreationButton>Save Changes</CreationButton>
				</CreationDiv>
			</Form>
		</Modal>
	);
}
