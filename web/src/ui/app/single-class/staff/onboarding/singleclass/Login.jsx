import React from "react";
import Logo from "../Logo";
import { Main } from "./ChoosePlan";
import styled from "styled-components";
const LogoWrapper = styled.div`
  margin-top: 85px;
  margin-bottom: 30px;
`;

const Card = styled.div`
  background: white;
  padding: 40px;
  border-radius: 10px;
  box-shadow: 2px 2px 5px gray;
  width: 430px;
  border-width: 1px;
  text-align: center;
  margin: 0 auto;
`;

const Title = styled.h2`
  font-size: 34px;
  font-weight: 400;
  margin-bottom: 25px;
  color: #111;
`;

const Form = styled.form`
  display: flex;
  flex-direction: column;
  gap: 15px;
  text-align: left;
`;

const Label = styled.label`
  font-size: 14px;
  font-weight: 500;
  color: var(--color-primary);
`;

const Input = styled.input`
  padding: 10px;
  border-radius: 5px;
  border: 1px solid var(--color-border);
  outline: none;
  margin-top: -7px;
`;
const LoginButton = styled.button`
  background: var(--color-primary);
  color: white;
  padding: 10px;
  border-radius: 5px;
  border: none;
  margin-top: 10px;
  cursor: pointer;
  font-weight: 500;
  transition: 0.2s;
  &:hover {
    background-color: #8b1c1c;
  }
`;

const FooterText = styled.p`
  font-size: 12px;
  color: #555;
  margin-top: 20px;
`;

const Link = styled.a`
  color: #000;
  font-weight: 500;
  text-decoration: underline;
  cursor: pointer;
`;
export default function Login() {
  return (
    <Main>
      <LogoWrapper>
        <Logo />
      </LogoWrapper>
      <Card>
        <Title>Get back to learning!</Title>

        <Form>
          <Label>E-mail:</Label>
          <Input type="email" placeholder="johnsmith@example.edu.eg" />

          <Label>Password:</Label>
          <Input type="password" placeholder="********" />

          <LoginButton>Log In</LoginButton>
        </Form>

        <FooterText>
          By logging, you are agreeing to our
          <Link href="#">
            Terms <br />
            of Service
          </Link>{" "}
          and
          <Link href="#">Privacy Policy</Link>
        </FooterText>
      </Card>
    </Main>
  );
}
