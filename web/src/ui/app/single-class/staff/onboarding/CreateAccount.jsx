import React from "react";
import styled from "styled-components";
import Logo from "./Logo";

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
  max-width: 360px;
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
  color: rgba(167, 34, 34, 1);
`;
const Input = styled.input`
  width: 100%;
  padding: 12px;
  border: 1px solid #c4c4c4;
  border-radius: 6px;
  font-size: 14px;
`;

const Button = styled.button`
  padding: 14px;
  background: rgba(167, 34, 34, 1);
  color: #fff;
  border: none;
  border-radius: 6px;
  font-size: 16px;
  margin-top: 19px;
  cursor: pointer;
  &:hover {
    background: rgba(167, 34, 34, 0.93);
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
  return (
    <Main>
      <LogoWrapper>
        <Logo />
      </LogoWrapper>
      <LeftSection>
        <Form>
          <Title>Create an account</Title>
          <div>
            <Label>Full Name:</Label>
            <Input type="text" placeholder="John Smith" />
          </div>
          <div>
            <Label>E-mail:</Label>
            <Input type="email" placeholder="johnsmith@example.edu.eg" />
          </div>
          <div>
            <Label>Password:</Label>
            <Input type="password" placeholder="********" />
          </div>
          <Button type="submit">Create your account</Button>
          <Terms>
            By creating an account, you are agreeing to our <br />
            <a href="#">Terms of Service</a> and <a href="#">Privacy Policy</a>.
          </Terms>
        </Form>
      </LeftSection>
      <ImgContainer>
        <OverLay />
        <Img src="" alt="backgorund"/>
      </ImgContainer>
    </Main>
  );
}
