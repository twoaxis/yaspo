import React from "react";
import styled from "styled-components";
import { Header } from "./ChoosePlan";
import { BackArrow } from "./ChoosePlan";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";
import Logo from "../Logo";
import { Main } from "./ChoosePlan";
import Button from "../../../../../common/input/Button";
import { useNavigate } from "react-router-dom";
import { useState } from "react";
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
`;

const Input = styled.input`
  width: 452px;
  height: 50px;
  border-radius: 10px;
  border: 1px solid black;
  border-radius: 10px;
  padding-left: 10px;
`;

const ChooseButton = styled(Button)`
  width: 351px;
  height: 52px;
  padding: 8px 12px;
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
  const navigate = useNavigate();
  const [className, setClassName] = useState("");
  const handleChoose = async () => {
    const plan = localStorage.getItem("selectedPlan");
    const token = localStorage.getItem("access_token");
    if (!plan || !className || !token) {
      alert("Please choose a plan and enter class name");
      return;
    }
    try {
      console.log("Token:", token);

      const response = await fetch(
        "https://api.yaspo.twoaxis.org/tenant/single",
        {
          method: "PUT",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Bearer ${token}`,
          },
          body: JSON.stringify({
            plan: plan,
            name: className,
          }),
        }
      );
      const data = await response.json();

      if (response.ok) {
        alert("Class created successfully!");
        navigate("/");
      } else {
        alert(data.message || "Something wrong");
      }
    } catch (error) {
      console.error("Error:", error);
      alert("Error while creating class");
    }
  };

  return (
    <Main>
      <Header>
        <BackArrow onClick={() => navigate(-1)}>
          <FontAwesomeIcon icon={faArrowLeft} />
        </BackArrow>
        <Logo />
      </Header>
      <Content>
        <Title>Choose your class name</Title>
        <Input
          type="text"
          placeholder="Math 2025"
          value={className}
          onChange={(e) => setClassName(e.target.value)}
        />
        <ChooseButton onClick={handleChoose}>Choose</ChooseButton>
      </Content>
    </Main>
  );
}
