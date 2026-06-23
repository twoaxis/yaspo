import React, { useContext, useState } from "react";
import { NavLink, useNavigate } from "react-router-dom";
import styled from "styled-components";
import AuthService from "../../../services/auth.service";
import UserContext from "../../../context/UserContext";
import { decodeToken } from "../../../util/token.util";
import { UserExistsError } from "../../../errors/auth.errors";
import InputField from "../../common/input/InputField";
import Button from "../../common/input/Button";
import { trackEvent } from "../../../lib/analytics";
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
const LoginForm = styled("form")`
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

export default function Login() {
	const authService = new AuthService();

	const userContext = useContext(UserContext);

	const [pending, setPending] = useState(false);
	const [error, setError] = useState();
	const [input, setInput] = useState({
		email: "",
		password: "",
	});

	const navigate = useNavigate();

	async function Submit(e) {
		e.preventDefault();

		setError(null);
		setPending(true);

		try {
			const result = await authService.login(input.email, input.password);

			localStorage.setItem("access_token", result["access_token"]);
			localStorage.setItem("refresh_token", result["refresh_token"]);

			userContext.setUser(decodeToken(result["access_token"]));

			trackEvent("user_login");

			navigate("/onboarding");
		} catch (err) {
			if (err instanceof UserExistsError) {
				setError("Invalid E-mail or password.");
			} else {
				setError("An unknown error has occured.");
			}
		} finally {
			setPending(false);
		}
	}

	const handleInput = async (e) => {
		setInput({
			...input,
			[e.target.name]: e.target.value,
		});
	};

	return (
		<>
			<Image src="/logo.svg" />
			<LoginForm onSubmit={Submit}>
				<Header>Get back to learning!</Header>
				{error && <StyledError>{error}</StyledError>}
				<Inputs>
					<InputField
						id="email"
						width="100%"
						type="email"
						name="email"
						required
						label="E-mail"
						placeholder="johnsmith@example.edu.eg"
						onChange={handleInput}
					/>
					<InputField
						width="100%"
						id="password"
						type="password"
						name="password"
						placeholder="•••••••••••"
						required
						label="Password"
						onChange={handleInput}
					/>
				</Inputs>
				<SubmitBtn type="submit" width="100%" disabled={pending}>
					{pending ? (
						<FontAwesomeIcon icon={faSpinner} spin />
					) : (
						"Log In"
					)}
				</SubmitBtn>
				<Para style={{ marginTop: "15px" }}>
					Forgot your password?{" "}
					<Span to="/auth/forgot-password">Reset it here</Span>
				</Para>
				<Para style={{ marginTop: "15px" }}>
					Don't have an account?{" "}
					<Span to="/auth/signup">Sign up</Span>
				</Para>
				<Para>
					By logging, you are agreeing to our{" "}
					<Span to="https://yaspo.twoaxis.org/terms">
						Terms of Service
					</Span>{" "}
					and
					<Span to="https://yaspo.twoaxis.org/privacy">
						{" "}
						Privacy Policy
					</Span>
				</Para>
			</LoginForm>
		</>
	);
}
