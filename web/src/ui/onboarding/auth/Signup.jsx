import { useContext, useState } from "react";
import styled from "styled-components";
import Button from "../../common/input/Button";
import { useNavigate, NavLink } from "react-router-dom";
import InputField from "../../common/input/InputField";
import AuthService from "../../../services/auth.service";
import { UserExistsError } from "../../../errors/auth.errors";
import ErrorNotice from "../../common/notice/Error";
import UserContext from "../../../context/UserContext";
import { decodeToken } from "../../../util/token.util";
import { trackEvent } from "../../../lib/analytics";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faSpinner } from "@fortawesome/free-solid-svg-icons";

const Container = styled.div`
	display: flex;
	height: 100vh;
`;
const Cover = styled.img`
	width: calc(100% - 600px);
	object-fit: cover;
	left: 600px;
	height: 100%;
	position: fixed;
	top: 0;
`;
const Logo = styled.img`
	margin-bottom: 100px;
`;
const LeftSection = styled.div`
	justify-content: center;
	width: 600px;
	padding: 80px;
	font-family: "Sen", sans-serif;
`;

const Form = styled.form`
	width: 100%;
	margin: 0 auto;
`;

const Title = styled.h2`
	font-weight: 400;
	font-size: 35px;
	text-align: center;
	margin-bottom: 16px;
`;

const CreateButton = styled(Button)`
	width: 100%;
	margin-top: 20px;
`;

const Terms = styled.p`
	font-size: 16px;
	text-align: center;
	margin-top: 10px;
	width: 100%;
	height: 38px;
	color: #666;
	a {
		color: black;
	}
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

export default function Signup() {
	const authService = new AuthService();

	const userContext = useContext(UserContext);

	const [step, setStep] = useState(1);
	const [pending, setPending] = useState(false);
	const [error, setError] = useState();
	const [input, setInput] = useState({
		name: "",
		email: "",
		password: "",
		otp: "",
	});

	const navigate = useNavigate();

	const handleSubmit = async (e) => {
		e.preventDefault();
		setPending(true);
		setError(null);

		try {
			await authService.signUp(
				input.name,
				input.email,
				input.password,
			);
			setStep(2);
		} catch (error) {
			if (error instanceof UserExistsError) {
				setError("E-mail is already in use.");
			} else {
				setError("An unknown error has occured.");
			}
		} finally {
			setPending(false);
		}
	};

	const handleVerify = async (e) => {
		e.preventDefault();
		setPending(true);
		setError(null);

		try {
			const data = await authService.signUpVerify(
				input.email,
				input.otp
			);

			localStorage.setItem("access_token", data["access_token"]);
			localStorage.setItem("refresh_token", data["refresh_token"]);

			userContext.setUser(decodeToken(data["access_token"]));

			trackEvent("user_signup");

			navigate("/onboarding");
		} catch (error) {
			setError("Invalid OTP. Please try again.");
		} finally {
			setPending(false);
		}
	};

	const handleInput = async (e) => {
		setInput({
			...input,
			[e.target.name]: e.target.value,
		});
	};

	return (
		<Container>
			<LeftSection>
				{error && <ErrorNotice>{error}</ErrorNotice>}
				<Logo src="/logo-word.svg" />

				<Form onSubmit={step === 1 ? handleSubmit : handleVerify}>
					<Title>{step === 1 ? "Create an account" : "Verify Email"}</Title>
					{step === 1 ? (
						<>
							<InputField
								label="Full Name"
								type="text"
								placeholder="John Smith"
								required
								width="100%"
								name="name"
								onChange={handleInput}
							/>
							<InputField
								label="E-mail"
								type="email"
								placeholder="john.smith@school.edu.eg"
								required
								width="100%"
								name="email"
								onChange={handleInput}
							/>
							<InputField
								label="Password"
								type="password"
								placeholder="••••••••••••"
								required
								width="100%"
								name="password"
								onChange={handleInput}
							/>
							<CreateButton type="submit" disabled={pending}>
								{pending ? (
									<FontAwesomeIcon icon={faSpinner} spin />
								) : (
									"Create your account"
								)}
							</CreateButton>
							<Terms>
								By creating an account, you are agreeing to our <br />
								<a href="https://yaspo.twoaxis.org/terms">
									Terms of Service
								</a>{" "}
								and{" "}
								<a href="https://yaspo.twoaxis.org/privacy">
									Privacy Policy
								</a>
								.
							</Terms>
							<Terms style={{ marginTop: "15px" }}>
								Already have an account?{" "}
								<Span to="/auth/login">Log in</Span>
							</Terms>
						</>
					) : (
						<>
							<InputField
								label="OTP Code"
								type="text"
								placeholder="Enter OTP from your email"
								required
								width="100%"
								name="otp"
								value={input.otp}
								onChange={handleInput}
							/>
							<CreateButton type="submit" disabled={pending}>
								{pending ? (
									<FontAwesomeIcon icon={faSpinner} spin />
								) : (
									"Verify"
								)}
							</CreateButton>
						</>
					)}
				</Form>
			</LeftSection>
			<Cover src="/header.png" alt="backgorund" />
		</Container>
	);
}
