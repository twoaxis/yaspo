import { React, useState } from "react";
import Modal from "../../../../../common/prompts/Modal";
import InputField from "../../../../../common/input/InputField";
import Error from "../../../../../common/notice/Error";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import StaffService from "../../../../../../services/staff.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { EmailAlreadyExistsError } from "../../../../../../errors/student.errors";

const PERMISSIONS = [
	"MANAGE_STAFF",
	"MANAGE_BILLING",
	"MANAGE_TENANT",
	"MANAGE_STUDENTS",
	"MANAGE_SELF_PROFILE",
	"EDUCATOR",
];

const Form = styled.form`
	z-index: 2;
	background-color: white;
	border-radius: 15px;
`;
const Text = styled.p`
	font-size: 24px;
	margin-bottom: 20px;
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

const TwoColumnLayout = styled.div`
	display: flex;
	gap: 40px;
	align-items: flex-start;
`;

const Column = styled.div`
	flex: 1;
`;

const CheckboxGroup = styled.div`
	border: 1px solid #eee;
	border-radius: 10px;
	padding: 20px;
	background-color: #fafafa;

	p {
		font-weight: bold;
		margin-bottom: 10px;
	}
`;

const PermissionsGrid = styled.div`
	display: grid;
	grid-template-columns: 1fr 1fr;
	gap: 10px;
`;

export default function StaffModal({ onDismiss, onStaffAdded }) {
	const staffService = new StaffService();
	const [serverError, setServerError] = useState("");
	const [sendInstruct, setSendInstruct] = useState(true);
	const [staffMember, setStaffMember] = useState({
		name: "",
		email: "",
		password: "",
		autogeneratePassword: false,
		send_instructions: sendInstruct,
	});

	const [selectedPermissions, setSelectedPermissions] = useState([]);
	const [autoGeneratePassword, setAutoGeneratePassword] = useState(false);
	const [error, setError] = useState({
		name: "",
		email: "",
		password: "",
		permissions: "",
	});

	function Validated() {
		const newErrors = {
			name: "",
			email: "",
			password: "",
			permissions: "",
		};

		if (!staffMember.name) {
			newErrors.name = "Name is required";
		} else if (staffMember.name.length < 3) {
			newErrors.name = "Name must be at least 3 characters long";
		}

		if (!staffMember.email) {
			newErrors.email = "Email is required";
		}

		if (!staffMember.password && !autoGeneratePassword) {
			newErrors.password = "Password is required";
		} else if (
			staffMember.password &&
			staffMember.password.length < 6 &&
			!autoGeneratePassword
		) {
			newErrors.password = "Password must be at least 6 characters long";
		}

		if (selectedPermissions.length === 0) {
			newErrors.permissions = "At least one permission must be selected";
		}

		setError(newErrors);

		return (
			!newErrors.name &&
			!newErrors.email &&
			!newErrors.password &&
			!newErrors.permissions
		);
	}

	const handleSubmit = async (e) => {
		e.preventDefault();

		if (!Validated()) return;

		const data = {
			name: staffMember.name,
			email: staffMember.email,
			autogenerate_password: autoGeneratePassword,
			send_instructions: sendInstruct,
			permissions: selectedPermissions,
		};

		if (!autoGeneratePassword) {
			data.password = staffMember.password;
		}

		try {
			await staffService.addStaff(data);
			trackEvent("add_staff", { email: data.email });
			onStaffAdded();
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
		<Modal onDismiss={onDismiss} width={850}>
			<Form onSubmit={handleSubmit}>
				<Text>Add Staff</Text>
				<TwoColumnLayout>
					<Column>
						<InputField
							id="name"
							label="Name"
							name="name"
							type="text"
							placeholder="Enter staff name"
							onChange={(e) => {
								setStaffMember({
									...staffMember,
									name: e.target.value,
								});
							}}
						/>
						{error.name && <Error>{error.name}</Error>}

						<InputField
							id="email"
							label="E-mail"
							name="email"
							type="email"
							placeholder="Enter staff email"
							onChange={(e) => {
								setStaffMember({
									...staffMember,
									email: e.target.value,
								});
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
										setStaffMember((prev) => ({
											...prev,
											password: "",
										}));
									}
								}}
							></CheckBox>
							<label htmlFor="autoGenerate">
								Autogenerate a password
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
										setStaffMember({
											...staffMember,
											password: e.target.value,
										});
									}}
								/>
								{error.password && (
									<Error>{error.password}</Error>
								)}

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
										Send login instructions
									</label>
								</CheckDiv>
							</>
						) : (
							<Disabled>
								<CheckDiv>
									<CheckBox
										id="send-instruct-disabled"
										type="checkbox"
										readOnly
										checked
									></CheckBox>
									<label htmlFor="send-instruct-disabled">
										Login instructions will be sent via
										email
									</label>
								</CheckDiv>
							</Disabled>
						)}
					</Column>

					<Column>
						<CheckboxGroup>
							<p>Permissions</p>
							<PermissionsGrid>
								{PERMISSIONS.map((permission) => (
									<CheckDiv
										key={permission}
										style={{ paddingTop: "10px" }}
									>
										<CheckBox
											id={permission}
											type="checkbox"
											checked={selectedPermissions.includes(
												permission,
											)}
											onChange={(e) => {
												if (e.target.checked) {
													setSelectedPermissions(
														(prev) => [
															...prev,
															permission,
														],
													);
												} else {
													setSelectedPermissions(
														(prev) =>
															prev.filter(
																(p) =>
																	p !==
																	permission,
															),
													);
												}
											}}
										/>
										<label
											htmlFor={permission}
											style={{ fontSize: "14px" }}
										>
											{permission.replace(/_/g, " ")}
										</label>
									</CheckDiv>
								))}
							</PermissionsGrid>
							{error.permissions && (
								<Error style={{ marginTop: "10px" }}>
									{error.permissions}
								</Error>
							)}
						</CheckboxGroup>
					</Column>
				</TwoColumnLayout>

				<CreationDiv>
					<CreationButton>Add Staff Member</CreationButton>
				</CreationDiv>
			</Form>
		</Modal>
	);
}
