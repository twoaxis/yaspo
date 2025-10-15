import React, { useContext, useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import styled from 'styled-components'
import AuthService from '../../../services/auth.service';
import UserContext from '../../../context/UserContext';
import { decodeToken } from '../../../util/token.util';
import { UserExistsError } from '../../../errors/auth.errors';
import { InputFields } from '../../common/input/InputField';
import Button from '../../common/input/Button';
import Alert from '../../common/alerts/Alert';

const Yaspo = styled("img")`
	width: 80px;
	position: absolute;
	top: 85px;
	left: 50%;
	transform: translateX(-50%);
`;
const LoginForm = styled("form")`
	width: 460px;
	height: 450px;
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
	margin: 35px 0 20px 0;
`;
const Label = styled("label")`
	font-size: 14px;
	color: var(--color-primary);
`;
const SubmitBtn = styled(Button)`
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
	&:hover{
		color: var(--color-primary);
	}
`;
const Message = styled("span")`
	display: block;
	transform: translateY(-5px);
	font-size: 14px;
	color: red;
	text-shadow: 0 0 3px red;
`;

export default function Login() {
	const authService = new AuthService();
	const userContext = useContext(UserContext);
	const navigate = useNavigate();

	const [email, setEmail] = useState("");
	const [password, setPassword] = useState("");
	const [emailError, setEmailError] = useState("");
    const [passwordError, setPasswordError] = useState("");
    const [apiError, setApiError] = useState("");
	function validateForm (){
		let valid = true;
		setEmailError("");
		setPasswordError("");
		const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
		if (email === "" || email === null) {
			setEmailError("Email required !");
			valid = false;
		}
		else if (!emailRegex.test(email)) {
			setEmailError("Please enter a valid email address.");
			valid = false;
		}
		if (password === ""|| password === null) {
			setPasswordError("Password required !");
			valid = false;
		}
		else if (password.length < 8) {
			setPasswordError("Password must be at least 8 characters.");
			valid = false;
		}
		return valid;
	};

	
	async function Submit(e){
		e.preventDefault();
		setApiError("");
		try {
			if (validateForm()) {
				const result = await authService.login(email, password);
				localStorage.setItem("access_token", result["access_token"]);
				localStorage.setItem("refresh_token", result["refresh_token"]);
				userContext.setUser(decodeToken(result["access_token"]));
	
				navigate("/onboarding");
			}
		} catch (err) {
			if(err instanceof UserExistsError) {
				setApiError("Invalid Email or Password !!");	
			}
			else {
				setApiError("An unknown error has occured.");
			}
		}
	};
	return (
		<>
			<Yaspo src="../public/logo.svg" />
			{apiError && <Alert para={apiError}></Alert>}
			<LoginForm onSubmit={Submit}>
				<Header>Get back to learning!</Header>
				<Inputs>
					<Label htmlFor="email">E-mail:</Label>
					<InputFields
						id="email"
						width="100%"
						type="text"
						placeholder="mahmoudmorad@example.edu.eg"
						value={email}
						onChange={(param) => setEmail(param.target.value)}
						/>
					{emailError && <Message>{emailError}</Message>}
					<Label htmlFor="pass">Password:</Label>
					<InputFields
						width="100%"
						id="pass"
						type="password"
						placeholder="•••••••••••"
						value={password}
						onChange={(param) => setPassword(param.target.value)}
						/>
					{passwordError && <Message>{passwordError}</Message>}
				</Inputs>
				<SubmitBtn type="submit" width="100%">Log In</SubmitBtn>
				<Para>
					By logging, you are agreeing to our <Span to="https://yaspo.twoaxis.org/terms">Terms of Service</Span> and 
					<Span to="https://yaspo.twoaxis.org/privacy"> Privacy Policy</Span>
				</Para>
			</LoginForm>
		</>
	);
}
