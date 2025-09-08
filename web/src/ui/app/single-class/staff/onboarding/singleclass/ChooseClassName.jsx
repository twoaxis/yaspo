import React from "react";
import styled from "styled-components";
import { Header } from "./ChoosePlan";
import { BackArrow } from "./ChoosePlan";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";
import Logo from "../Logo";
import { Main } from "./ChoosePlan";
const Content = styled.div`
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  margin-top: 100px;
  gap: 20px;
`;

const Title = styled.h2`
  font-size: 40px;
  font-weight: 500;
  color: rgba(0, 0, 0, 1);
  width: 452px;
  height: 48px;
`;

const Input = styled.input`
  width: 452px;
  height: 50px;
  border-radius: 10px;
  border: 1px solid #c4c4c4;
  padding-left: 20px;
`;

const ChooseButton = styled.button`
  width: 351px;
  height: 52px;
  padding: 8px 12px;
  background: #a72222;
  color: white;
  border-radius: 10px;
  font-weight: 400;
  cursor: pointer;
  transition: 0.2s;
  font-size: 16px;
  border: none;
  &:hover {
    background-color: #7f1414;
  }
`;
export default function ChooseClassName() {
  return (
    <Main>
      <Header>
        <BackArrow>
          <FontAwesomeIcon icon={faArrowLeft} />
        </BackArrow>
        <Logo />
      </Header>
      <Content>
        <Title>Choose your class name</Title>
        <Input type="text" placeholder="Math 2025" />
        <ChooseButton>Choose</ChooseButton>
      </Content>
    </Main>
  );
}
