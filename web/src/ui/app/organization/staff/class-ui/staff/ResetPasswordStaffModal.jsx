import { React, useState } from "react";
import Modal from "../../../../../common/prompts/Modal";
import InputField from "../../../../../common/input/InputField";
import Error from "../../../../../common/notice/Error";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import StaffService from "../../../../../../services/staff.service";
import { trackEvent } from "../../../../../../lib/analytics";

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

export default function ResetPasswordStaffModal({ onDismiss, staffData, onPasswordReset }) {
	const staffService = new StaffService();
	const [serverError, setServerError] = useState("");
	const [sendInstruct, setSendInstruct] = useState(true);
	const [autoGeneratePassword, setAutoGeneratePassword] = useState(false);
	const [password, setPassword] = useState("");
	const [error, setError] = useState("");

	function Validated() {
		if (!autoGeneratePassword && !password) {
			setError("Password is required");
			return false;
		}
		if (!autoGeneratePassword && password.length < 6) {
			setError("Password must be at least 6 characters long");
			return false;
		}
		setError("");
		return true;
	}

	const handleSubmit = async (e) => {
		e.preventDefault();

		if (!Validated()) return;

		const data = {
			autogenerate_password: autoGeneratePassword,
			send_instructions: sendInstruct,
		};

		if (!autoGeneratePassword) {
			data.password = password;
		}

		try {
			await staffService.resetStaffPassword(staffData.id, data);
			trackEvent("reset_staff_password", { staff_id: staffData.id });
			onPasswordReset();
			onDismiss();
		} catch (err) {
			setServerError(err.message);
		}
	};

	return (
		<Modal onDismiss={onDismiss}>
			<Form onSubmit={handleSubmit}>
				<Text>Reset Password for {staffData?.name}</Text>

				<CheckDiv>
					<CheckBox
						id="autoGenerate"
						type="checkbox"
						checked={autoGeneratePassword}
						onChange={(e) => {
							setAutoGeneratePassword(e.target.checked);
							if (e.target.checked) setPassword("");
						}}
					/>
					<label htmlFor="autoGenerate">
						Autogenerate a new password
					</label>
				</CheckDiv>

				{!autoGeneratePassword ? (
					<>
						<InputField
							id="password"
							label="New Password"
							type="password"
							placeholder="•••••••••••••••••"
							value={password}
							onChange={(e) => setPassword(e.target.value)}
						/>
						{error && <Error>{error}</Error>}

						<CheckDiv>
							<CheckBox
								id="send-instruct"
								type="checkbox"
								checked={sendInstruct}
								onChange={(e) =>
									setSendInstruct(e.target.checked)
								}
							/>
							<label htmlFor="send-instruct">
								Send new password to staff via email
							</label>
						</CheckDiv>
					</>
				) : (
					<Disabled>
						<CheckDiv>
							<CheckBox type="checkbox" checked readOnly />
							<label>
								Password will be sent to staff via email
							</label>
						</CheckDiv>
					</Disabled>
				)}

				{serverError && <Error>{serverError}</Error>}

				<CreationDiv>
					<CreationButton>Update Password</CreationButton>
				</CreationDiv>
			</Form>
		</Modal>
	);
}
