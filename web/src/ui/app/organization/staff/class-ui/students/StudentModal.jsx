import { React, useState, useContext } from "react";
import Modal from "../../../../../common/prompts/Modal";
import InputField from "../../../../../common/input/InputField";
import Error from "../../../../../common/notice/Error";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import StudentContext from "../../../../../../context/StudentContext";
import StudentService from "../../../../../../services/student.service";
import { trackEvent } from "../../../../../../lib/analytics";

const Form = styled.form`
	z-index: 2;
	background-color: white;
	border-radius: 15px;
`;
const Text = styled.p`
	font-size: 24px;
`;
const CheckBox = styled.input`
	accent-color: #a72222;
	width: 15px;
	height: 15px;
	margin-right: 10px;
`;
const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	padding-top: 20px;
`;
const Disabled = styled.div`
	opacity: 0.2;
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
export default function StudentModal({ onDismiss }) {
	const studentservice = new StudentService();
	const { setStudents } = useContext(StudentContext);
	const [serverError, setServerError] = useState("");
	const [sendInstruct, setSendInstruct] = useState(true);
	const [student, setStudent] = useState({
		name: "",
		email: "",
		password: "",
		autogeneratePassword: false,
		send_instructions: sendInstruct,
	});

	const [autoGeneratePassword, setAutoGeneratePassword] = useState(false);
	const [error, setError] = useState({
		name: "",
		email: "",
		password: "",
	});

	function Validated() {
		const newErrors = {
			name: "",
			email: "",
			password: "",
		};

		if (!student.name) {
			newErrors.name = "Name is required";
		} else if (student.name.length < 3) {
			newErrors.name = "Name must be at least 3 characters long";
		}

		if (!student.email) {
			newErrors.email = "Email is required";
		}

		if (!student.password && !autoGeneratePassword) {
			newErrors.password = "Password is required";
		} else if (
			student.password &&
			student.password.length < 6 &&
			!autoGeneratePassword
		) {
			newErrors.password = "Password must be at least 6 characters long";
		}

		setError(newErrors);

		return !newErrors.name && !newErrors.email && !newErrors.password;
	}

	const handleSubmit = async (e) => {
		e.preventDefault();

		if (!Validated()) return;

		const AutoPass = {
			name: student.name,
			email: student.email,
			autogenerate_password: autoGeneratePassword,
			send_instructions: sendInstruct,
		};

		if (!autoGeneratePassword) {
			AutoPass.password = student.password;
		}

		try {
			await studentservice.addStudent(AutoPass);

			const updatedStudents = await studentservice.getStudents();

			setStudents(updatedStudents);

			trackEvent("add_student", { email: AutoPass.email });

			onDismiss();
		} catch (err) {
			setServerError(err.message);
		}
	};

	return (
		<>
			<Modal onDismiss={onDismiss}>
				<Form onSubmit={handleSubmit}>
					<Text>Add Student</Text>
					<InputField
						id="name"
						label="Name"
						name="name"
						type="text"
						placeholder="Enter your name"
						onChange={(e) => {
							setStudent({ ...student, name: e.target.value });
						}}
					/>
					{error.name && <Error>{error.name}</Error>}

					<InputField
						id="email"
						label="E-mail"
						name="email"
						type="email"
						placeholder="Enter your email"
						onChange={(e) => {
							setStudent({ ...student, email: e.target.value });
						}}
					/>
					{error.email && <Error>{error.email}</Error>}
					{serverError && <Error>{serverError}</Error>}
					<CheckDiv>
						<CheckBox
							id="autoGenerate"
							type="checkbox"
							checked={autoGeneratePassword}
							onChange={(e) => {
								const checked = e.target.checked;
								setAutoGeneratePassword(checked);
								if (checked) {
									setStudent((prev) => ({
										...prev,
										password: "",
									}));
								}
							}}
						></CheckBox>
						<label htmlFor="autoGenerate">
							Autogenerate a password{" "}
						</label>
					</CheckDiv>
					{!autoGeneratePassword ? (
						<>
							<InputField
								id="password"
								label="Password"
								name="password"
								type="password"
								placeholder="•••••••••••••••••"
								onChange={(e) => {
									setStudent({
										...student,
										password: e.target.value,
									});
								}}
							/>
							{error.password && <Error>{error.password}</Error>}

							<CheckDiv>
								<CheckBox
									id="send-instruct"
									type="checkbox"
									checked={sendInstruct}
									onChange={(e) =>
										setSendInstruct(e.target.checked)
									}
								></CheckBox>
								<label htmlFor="send-instruct">
									Send user instructions on how to login
								</label>
							</CheckDiv>
						</>
					) : (
						<>
							<Disabled>
								<CheckDiv>
									<CheckBox
										id="send-instruct"
										type="checkbox"
										readOnly
										checked
									></CheckBox>
									<label htmlFor="send-instruct">
										Send user instructions via email on how
										to login
									</label>
								</CheckDiv>
							</Disabled>
						</>
					)}
					<CreationDiv>
						<CreationButton>Add Student</CreationButton>
					</CreationDiv>
				</Form>
			</Modal>
		</>
	);
}
