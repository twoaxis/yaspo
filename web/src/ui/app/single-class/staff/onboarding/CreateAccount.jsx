import React, { useState } from "react";
import styled from "styled-components";
import Logo from "./Logo";
import InputField from "../../../../common/input/InputField";
import Button from "../../../../common/input/Button";
import { useNavigate } from "react-router-dom";
const Main = styled.div`
  display: flex;
  height: 100vh;
`;
const ImgContainer = styled.div`
  flex: 2.5;
  position: relative;
  overflow: hidden;
`;

const Img = styled.img`
  width: 100%;
  height: 100%;
  object-fit: cover;
`;

const OverLay = styled.div`
  background: rgba(167, 34, 34, 0.76);
  position: absolute;
  inset: 0;
  z-index: 1;
`;
const LeftSection = styled.div`
  flex: 1;
  background: #fff;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px;
  font-family: "Sen", sans-serif;
`;

const LogoWrapper = styled.div`
  position: absolute;
  left: 40px;
`;

const Form = styled.form`
  width: 100%;
  max-width: 445px;
  // max-width: 360px;
  z-index: 2;
  display: flex;
  flex-direction: column;
  gap: 16px;
`;

const Title = styled.h2`
  font-weight: 400;
  font-style: normal;
  font-size: 35px;
  text-align: center;
  color: rgba(0, 0, 0, 1);

  margin-bottom: 16px;
`;
const Label = styled.label`
  color: var(--color-primary);
`;
const Input = styled.input`
  width: 100%;
  padding: 12px;
  border: 1px solid black;
  border-radius: 10px;
  font-size: 14px;
`;

const CreateButton = styled(Button)`
  height: 52px;
  font-size: 16px;
  font-weight: 400;
  border-radius: 10px;
  margin-top: 19px;
  transition: 0.2s;
  width: 100%;
  max-width: 445px;
  cursor: pointer;
  transition: 0.2s;
  &:hover {
    background-color: #8b1c1c;
  }
`;

const Terms = styled.p`
  font-size: 16px;
  text-align: center;
  margin-top: 10px;
  width: 382px;
  height: 38px;
  color: #666;
  a {
    color: black;
  }
`;

export default function CreateAccount() {
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const naviagte = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      const response = await fetch(
        "https://api.yaspo.twoaxis.org/auth/signup",

        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            name: fullName,
            email: email,
            password: password,
          }),
        }
      );

      const data = await response.json();
      if (response.ok) {
        localStorage.setItem("access_token", data.access_token);
        naviagte("/ChooseTenant");
      } else {
        alert(data.message || "Something wrong");
      }
    } catch (error) {
      console.error("Error:", error);
    }
  };

  return (
    <Main>
      <LogoWrapper>
        <Logo />
      </LogoWrapper>
      <LeftSection>
        <Form onSubmit={handleSubmit}>
          <Title>Create an account</Title>
          <div>
            <Label>Full Name:</Label>
            <Input
              name="fullname"
              type="text"
              placeholder="John Smith"
              value={fullName}
              onChange={(e) => setFullName(e.target.value)}
            />
          </div>
          <div>
            <Label>E-mail:</Label>
            <Input
              name="email"
              type="email"
              placeholder="johnsmith@example.edu.eg"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
          </div>
          <div>
            <Label>Password:</Label>
            <Input
              name="password"
              type="password"
              placeholder=".............."
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
          </div>

          <CreateButton type="submit">Create your account</CreateButton>
          <Terms>
            By creating an account, you are agreeing to our <br />
            <a href="#">Terms of Service</a> and <a href="#">Privacy Policy</a>.
          </Terms>
        </Form>
      </LeftSection>
      <ImgContainer>
        <OverLay />
        <Img src="" alt="backgorund" />
      </ImgContainer>
    </Main>
  );
}
