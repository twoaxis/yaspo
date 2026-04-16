import { React, useState, useContext } from "react";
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
const CreationButton = styled(Button)`
	margin-top: 20px;
	width: 100%;
	border-radius: 12px;
`;
const CheckBox = styled.input`
	accent-color: #a72222;
	width: 15px;
	height: 15px;
	margin-right: 10px;
`;

const CreationDiv = styled.div`
	display: flex;
	justify-content: center;
`;

const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	padding-top: 20px;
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

export default function UpdateStaffModal({
	onDismiss,
	staffData,
	onStaffUpdated,
}) {
	const staffService = new StaffService();
	const [serverError, setServerError] = useState("");

	const [staffMember, setStaffMember] = useState({
		name: staffData?.name || "",
		email: staffData?.email || "",
	});
	const [selectedPermissions, setSelectedPermissions] = useState(
		staffData?.permissions || [],
	);

	const [error, setError] = useState({
		name: "",
		email: "",
		permissions: "",
	});

	function Validated() {
		const newErrors = { name: "", email: "", permissions: "" };
		if (!staffMember.name) newErrors.name = "Name is required";
		if (!staffMember.email) newErrors.email = "Email is required";
		if (selectedPermissions.length === 0) {
			newErrors.permissions = "At least one permission must be selected";
		}
		setError(newErrors);
		return !newErrors.name && !newErrors.email && !newErrors.permissions;
	}

	const handleSubmit = async (e) => {
		e.preventDefault();
		if (!Validated()) return;

		try {
			await staffService.updateStaff(staffData.id, {
				name: staffMember.name,
				email: staffMember.email,
				permissions: selectedPermissions,
			});

			trackEvent("update_staff", { staff_id: staffData.id });
			onStaffUpdated();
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
				<Text>Update Staff Information</Text>

				<TwoColumnLayout>
					<Column>
						<InputField
							id="name"
							label="Name"
							name="name"
							type="text"
							value={staffMember.name}
							onChange={(e) =>
								setStaffMember({
									...staffMember,
									name: e.target.value,
								})
							}
						/>
						{error.name && <Error>{error.name}</Error>}

						<InputField
							id="email"
							label="E-mail"
							name="email"
							type="email"
							value={staffMember.email}
							onChange={(e) =>
								setStaffMember({
									...staffMember,
									email: e.target.value,
								})
							}
						/>
						{error.email && <Error>{error.email}</Error>}
						{serverError && <Error>{serverError}</Error>}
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
					<CreationButton>Save Changes</CreationButton>
				</CreationDiv>
			</Form>
		</Modal>
	);
}
