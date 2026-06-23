import React, { useState } from "react";
import { NavLink, useNavigate } from "react-router-dom";
import styled from "styled-components";
import AuthService from "../../../services/auth.service";
import InputField from "../../common/input/InputField";
import Button from "../../common/input/Button";
import ErrorNotice from "../../common/notice/Error";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faSpinner } from "@fortawesome/free-solid-svg-icons";

const Image = styled("img")`
	width: 80px;
	position: absolute;
	top: 85px;
	left: 50%;
	transform: translateX(-50%);
`;

const FormContainer = styled("form")`
	width: 460px;
	padding: 60px 70px;
	border-radius: 10px;
	position: absolute;
	top: 150px;
	left: 50%;
	transform: translateX(-50%);
	border: none;
	box-shadow: 0 0 20px 1px #00000019;
`;

const Header = styled("h1")`
	font-size: 28px;
	font-weight: 400;
	text-align: center;
`;

const Inputs = styled("div")`
	width: 100%;
	margin: 0 0 20px 0;
`;

const SubmitBtn = styled(Button)`
	width: 100%;
	margin-top: 10px;
`;

const Para = styled("p")`
	font-size: 11px;
	margin: 25px 0 0 0;
	padding: 0 25px;
	font-weight: 400;
	text-align: center;
`;

const Span = styled(NavLink)`
	text-decoration: underline;
	cursor: pointer;
	transition: all 150ms ease-in-out;
	color: var(--color-text);
	&:hover {
		color: var(--color-primary);
	}
`;

const StyledError = styled(ErrorNotice)`
	margin: 10px 0;
`;

export default function ForgotPassword() {
	const authService = new AuthService();
	const navigate = useNavigate();

	const [step, setStep] = useState(1);
	const [pending, setPending] = useState(false);
	const [error, setError] = useState();
	const [input, setInput] = useState({
		email: "",
		otp: "",
		password: "",
	});

	const handleInput = (e) => {
		setInput({
			...input,
			[e.target.name]: e.target.value,
		});
	};

	async function requestOtp(e) {
		e.preventDefault();
		setError(null);
		setPending(true);
		try {
			await authService.resetPassword(input.email);
			setStep(2);
		} catch (err) {
			setError("Failed to request OTP. Please check your email and try again.");
		} finally {
			setPending(false);
		}
	}

	async function verifyOtp(e) {
		e.preventDefault();
		setError(null);
		setPending(true);
		try {
			await authService.resetPasswordVerify(input.email, input.otp);
			setStep(3);
		} catch (err) {
			setError("Invalid OTP. Please try again.");
		} finally {
			setPending(false);
		}
	}

	async function submitNewPassword(e) {
		e.preventDefault();
		setError(null);
		setPending(true);
		try {
			await authService.resetPasswordSubmit(input.email, input.otp, input.password);
			navigate("/auth/login");
		} catch (err) {
			setError("Failed to reset password. Please try again.");
		} finally {
			setPending(false);
		}
	}

	return (
		<>
			<Image src="/logo.svg" />
			<FormContainer onSubmit={step === 1 ? requestOtp : step === 2 ? verifyOtp : submitNewPassword}>
				<Header>
					{step === 1 && "Forgot Password"}
					{step === 2 && "Verify OTP"}
					{step === 3 && "Reset Password"}
				</Header>
				{error && <StyledError>{error}</StyledError>}
				<Inputs>
					{step === 1 && (
						<InputField
							id="email"
							width="100%"
							type="email"
							name="email"
							required
							label="E-mail"
							placeholder="johnsmith@example.edu.eg"
							value={input.email}
							onChange={handleInput}
						/>
					)}
					{step === 2 && (
						<InputField
							id="otp"
							width="100%"
							type="text"
							name="otp"
							required
							label="OTP Code"
							placeholder="Enter OTP from your email"
							value={input.otp}
							onChange={handleInput}
						/>
					)}
					{step === 3 && (
						<InputField
							width="100%"
							id="password"
							type="password"
							name="password"
							placeholder="•••••••••••"
							required
							label="New Password"
							value={input.password}
							onChange={handleInput}
						/>
					)}
				</Inputs>
				<SubmitBtn type="submit" width="100%" disabled={pending}>
					{pending ? (
						<FontAwesomeIcon icon={faSpinner} spin />
					) : (
						step === 1 ? "Request OTP" : step === 2 ? "Verify" : "Reset Password"
					)}
				</SubmitBtn>
				<Para style={{ marginTop: "15px" }}>
					Remember your password?{" "}
					<Span to="/auth/login">Log in</Span>
				</Para>
			</FormContainer>
		</>
	);
}
