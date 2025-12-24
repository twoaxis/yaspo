import { React, useState, useEffect, useContext } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faCircleUser,
	faEllipsisV,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import Modal from "../../../../common/prompts/Modal";
import InputField from "../../../../common/input/InputField";
import StudentService from "../../../../../services/student.service";
import StudentContext from "../../../../../context/StudentContext";
import Error from "../../../../common/notice/Error";
import Success from "../../../../common/notice/Success";

export const AddContainer = styled.div`
	width: 100%;
	height: 100%;
	padding: 30px;
`;

export const BtnAdd = styled.div`
	width: 630px;
	margin: auto;
	padding: 0 30px;
	display: flex;
	align-items: center;
	justify-content: flex-end;
`;

export const BtnDiv = styled.button`
	width: 48px;
	height: 48px;
	display: flex;
	background-color: transparent;
	border: transparent;
	justify-content: center;
	align-items: center;
`;

export const List = styled.div`
	width: 600px;
	height: 48px;
	margin: 10px auto;
	overflow-y: auto;
	display: flex;
	align-items: center;
	justify-content: space-between;
	position: relative;
`;
export const Profilediv = styled.div`
	width: calc(100%-48px);
	height: 48px;
	display: flex;
	align-items: center;
`;
export const Icon = styled(FontAwesomeIcon)`
	width: 30px;
	height: auto;
	margin-left: 12px;
`;
export const Name = styled.p`
	font-size: 18px;
	font-weight: 100;
	margin: 0 20px;
`;

export const Form = styled.form`
	z-index: 2;
	background-color: white;
	border-radius: 15px;
`;
export const Text = styled.p`
	font-size: 24px;
`;
export const CheckBox = styled.input`
	accent-color: #a72222;
	width: 15px;
	height: 15px;
	margin-right: 10px;
`;
export const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	padding-top: 20px;
`;
export const Disabled = styled.div`
	opacity: 0.2;
`;
export const LoginButton = styled(Button)`
	margin-top: 20px;
`;
export const LoginDiv = styled.div`
	display: flex;
	justify-content: center;
`;
export const Toggle = styled.button`
	position: absolute;
	border: solid 1px var(--color-border);
	right: 40px;
	bottom: 8px;
	height: 30px;
	width: 100px;
	box-shadow: 0 0 10px #0003;
	background: white;
	display: flex;
	justify-content: center;
	align-items: center;
	border-radius: 5px;
	color: black;
	cursor: pointer;
	&:hover {
		background: #eee;
	}
`;

export default function StudentsPage() {
	const studentservice = new StudentService();
	const [student, setStudent] = useState({
		name: "",
		email: "",
		password: "",
		autogeneratePassword: false,
	});
	const [nameError, setNameError] = useState("");
	const [emailError, setEmailError] = useState("");
	const [passwordError, setPasswordError] = useState("");
	const [autoGeneratePassword, setAutoGeneratePassword] = useState(false);
	const [showModal, setShowModal] = useState(false);
	const { pupil, setpupil, fetchStudents } = useContext(StudentContext);
	const [openedOptions, setOpenedOptions] = useState(null);

	function Validated() {
		if (student.name === "") {
			setNameError("Name is required");
		} else if (student.name.length < 3) {
			setNameError("Name must be at least 3 characters long");
		} else {
			setNameError("");
		}
		if (student.email === "") {
			setEmailError("Email is required");
		} else {
			setEmailError("");
		}
		if (student.password === "" && !student.autogeneratePassword) {
			setPasswordError("Password is required");
		} else if (student.password.length < 6 && !student.autogeneratePassword) {
			setPasswordError("Password must be at least 6 characters long");
		} else {
			setPasswordError("");
		}
		if (nameError === "" && emailError === "" && passwordError === "") {
			return true;
		}
	}

	const handleSubmit = async (e) => {
		e.preventDefault();
		if (!Validated()) {
			return;
		}
		const AutoPass = {
			name: student.name,
			email: student.email,
			autoGeneratePassword,
		};

		if (!autoGeneratePassword) {
			AutoPass.password = student.password;
		}

		try {
			await studentservice.addStudent(AutoPass);
			<Success message="Student added successfully!" />;
			setShowModal(false);
		} catch (err) {
			console.error(err);
		}
	};

	const handleDeleteStudent = async (student) => {
		try {
			await studentservice.deleteStudent(student.id);
			setpupil((prev) => prev.filter((s) => s.id !== student.id));
		} catch (err) {
			console.error(err);
		}
	};
	const handleToggleOptions = (index) => {
		if (openedOptions === index) {
			setOpenedOptions(null);
		} else {
			setOpenedOptions(index);
		}
	};

	useEffect(() => {
		fetchStudents;
	}, []);
	return (
		<>
			{showModal && (
				<Modal onDismiss={() => setShowModal(false)}>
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
						{nameError && <Error>{nameError}</Error>}

						<InputField
							id="email"
							label="Email"
							name="email"
							type="email"
							placeholder="Enter your email"
							onChange={(e) => {
								setStudent({ ...student, email: e.target.value });
							}}
						/>
						{emailError && <Error>{emailError}</Error>}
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
							<label htmlFor="autoGenerate">Auto generate password</label>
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
										setStudent({ ...student, password: e.target.value });
									}}
								/>
								{passwordError && <Error>{passwordError}</Error>}

								<CheckDiv>
									<CheckBox
										id="send-instruct"
										type="checkbox"
										checked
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
											checked
											readOnly
										></CheckBox>
										<label htmlFor="send-instruct">
											Send user instructions via email on how to login
										</label>
									</CheckDiv>
								</Disabled>
							</>
						)}
						<LoginDiv>
							<LoginButton>Create Student</LoginButton>
						</LoginDiv>
					</Form>
				</Modal>
			)}
			<AddContainer onClick={() => setOpenedOptions(null)}>
				<BtnAdd>
					<BtnDiv onClick={() => setShowModal(true)}>
						<FontAwesomeIcon icon={faAdd} size="2xl" />
					</BtnDiv>
				</BtnAdd>
				{pupil.map((student, index) => (
					<>
						<List key={index}>
							<Profilediv>
								<Icon icon={faCircleUser}></Icon>
								<Name>{student.name}</Name>
							</Profilediv>
							<BtnDiv>
								<FontAwesomeIcon
									icon={faEllipsisV}
									size="xl"
									onClick={(e) => {
										handleToggleOptions(index);
										e.stopPropagation();
									}}
								/>
								{openedOptions === index ? (
									<Toggle
										onClick={() => {
											handleDeleteStudent(student);
										}}
									>
										Delete
									</Toggle>
								) : (
									""
								)}
							</BtnDiv>
						</List>
					</>
				))}
			</AddContainer>
		</>
	);
}
