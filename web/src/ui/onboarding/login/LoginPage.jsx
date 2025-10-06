import axios from 'axios';
import React, { useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import styled from 'styled-components'

const LoginContainer = styled("div")`
	width: 100%;
	height: 100vh;
	display: flex;
	flex-flow: column wrap;
	justify-content: center;
	align-items: center;
`;
const Yaspo = styled("img")`
	width: 80px;
	position: absolute;
	top: 75px;
`;
const LoginForm = styled("form")`
	width: 450px;
	height: 440px;
	padding: 60px 70px;
	border-radius: 10px;
	position: absolute;
	top: 150px;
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
const Input = styled("input")`
	width: 100%;
	height: 40px;
	border: 1px solid ;
	border-radius: 7px;
	margin: 4px 0 10px 0;
	padding: 10px;
	caret-color: var(--color-primary);
	&::placeholder{
		color: #0000005b;
		font-size: 15px;
	}
	&:invalid{
		outline-color: red;
	}
`;
const Button = styled("button")`
	width: 100%;
    height: 38px;
    font-size: 12px;
    font-weight: 100;
    color: var(--color-background);
    background: var(--color-primary);
    border: none;
    border-radius: 7px;
	transition: all 200ms ease-in-out;
	&:hover{
		transform: scale(1.02);
	}
	&:active{
		transform: scale(0.98);
	}
`;
const Para = styled("p")`
	font-size: 12px;
	margin: 25px 0 0 0;
	padding: 0 25px;
	font-weight: 400;
	text-align: center;
`;
const Span = styled(NavLink)`
	text-decoration: underline;
	cursor: pointer;
	color: var(--color-text);
`;
const Message = styled("span")`
	display: block;
	transform: translateY(-5px);
	font-size: 14px;
	color: red;
`;
const Msg = styled("div")`
	position: fixed;
	top: 0;
	left: 0;
	right: 0;
	bottom: 0;
	z-index: 2;
	background: #00000075;
	backdrop-filter: blur(5px);
`;

export default function Login() {
	const [email, setEmail] = useState("");
	const [password, setPassword] = useState("");
	// const [errors, setErrors] = useState({});
	const [emailError, setEmailError] = useState("");
    const [passwordError, setPasswordError] = useState("");
    const [apiError, setApiError] = useState("");
	const navigate = useNavigate();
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
				let result = await axios.get("http://127.0.0.1:8000/api/instractor", { email, password });
				localStorage.setItem("user", JSON.stringify(result.data.user));
				localStorage.setItem("token", result.data.data.token);
				result.data.data.map((user) => {
					if (user.email === email) {
						if (user.password === password) {
							navigate("/");
						} else {
							setPasswordError("Invalid Email or Password");
						}
					} else if (email !== "") {
						setPasswordError("Invalid Email or Password");
					}
				})
			}
		} catch (err) {
			const msg =
				err.response?.data?.message ||
				err.response?.data?.error ||
				"Login failed. Please check your credentials.";
			setApiError(msg);
		}
		console.log(emailError)
		console.log(passwordError)
		
	};
	return (
		<>
		<LoginContainer>
			<Yaspo src="../public/logo.svg" />
			{apiError && <p style={{ color: "red" }}>{apiError}</p>}
			<LoginForm onSubmit={Submit}>
			<Header>Get back to learning!</Header>
			<Inputs>
				<Label htmlFor="email">E-mail:</Label>
				<Input
					id="email"
					type="text"
					placeholder="mahmoudmorad@example.edu.eg"
					value={email}
					onChange={(param) => setEmail(param.target.value)}
					/>
				{emailError && <Message>{emailError}</Message>}
				<Label htmlFor="pass">Password:</Label>
				<Input
					id="pass"
					type="password"
					placeholder="•••••••••••"
					value={password}
					onChange={(param) => setPassword(param.target.value)}
					/>
				{passwordError && <Message>{passwordError}</Message>}
			</Inputs>
			<Button type="submit">Log In</Button>
			<Para>
				By logging, you are agreeing to our <Span>Terms of Service</Span>
				and <Span>Privacy Policy</Span>
			</Para>
			</LoginForm>
		</LoginContainer>
		</>
	);
}
