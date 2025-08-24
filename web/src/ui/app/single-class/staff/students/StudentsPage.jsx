import React, { useState } from "react";
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
  faAdd,
  faCircleUser,
  faEllipsisV,
} from "@fortawesome/free-solid-svg-icons";
import Inputs from "../common/inputs/Inputs";

export const StudentPage = styled("div")`
  width: calc(100% - 300px);
  height: 100vh;
  position: fixed;
  right: 0;
  top: 0;
  overflow-y: scroll;
`;
export const AddContainer = styled.div`
  width: 700px;
  height: 650px;
  margin: 50px auto;
`;

export const BtnAdd = styled.div`
  width: 630px;
  margin: auto;
  padding: 0 30px;
  display: flex;
  align-items: center;
  justify-content: flex-end;
`;
export const StudentList = styled.div`
  width: 630px;
  height: 550px;
  margin: 20px auto;
  overflow-y: auto;
`;
export const BtnDiv = styled.button`
  width: 48px;
  height: 48px;
  display: flex;
  background-color: transparent;
  border: transparent;
  justify-content: center;
  align-items: center;
`;

export const List = styled.div`
  width: 600px;
  height: 48px;
  margin: 10px auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
`;
export const Profilediv = styled.div`
  width: calc(100%-48px);
  height: 48px;
  display: flex;
  align-items: center;
`;
export const Icon = styled(FontAwesomeIcon)`
  width: 30px;
  height: auto;
  margin-left: 12px;
`;
export const Name = styled.p`
  font-size: 18px;
  font-weight: 100;
  margin: 0 20px;
`;
export const Opacitydiv = styled.div`
  position: absolute;
  left: 0;
  top: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(to right, #000000cd, #000000cd);
  z-index: 1;
`;
export const Form = styled.form`
  position: absolute;
  left: calc((100% - 500px) / 2);
  top: calc((100% - 500px) / 2);
  width: 500px;
  height: 500px;
  z-index: 2;
  background-color: white;
  border-radius: 15px;
  padding: 20px;
`;
export const Formdiv = styled.div`
  padding: 5px;
`;
export const Text = styled.p`
  font-size: 24px;
`;
export const CheckBox = styled.input`
  accent-color: #a72222;
  width: 15px;
  height: 15px;
  margin-right: 10px;
`;
export const CheckDiv = styled.div`
  display: flex;
  align-items: center;
  padding-top: 20px;
`;
export const Disabled = styled.div`
  opacity: 0.2;
`;

export default function Students() {
  const [isopen, setisopen] = useState(false);
  const [ischecked, setischecked] = useState(false);
  return (
    <>
      <StudentPage>
        <AddContainer>
          <BtnAdd>
            <BtnDiv onClick={() => setisopen(!isopen)}>
              <FontAwesomeIcon icon={faAdd} size="2xl" />
            </BtnDiv>
          </BtnAdd>
          <StudentList>
            <List>
              <Profilediv>
                <Icon icon={faCircleUser}></Icon>
                <Name>Rodina HAzem </Name>
              </Profilediv>
              <BtnDiv>
                <FontAwesomeIcon icon={faEllipsisV} size="xl" />
              </BtnDiv>
            </List>
          </StudentList>
        </AddContainer>
      </StudentPage>
      {isopen ? (
        <>
          <Opacitydiv onClick={() => setisopen(!isopen)}></Opacitydiv>
          <Form>
            <Formdiv>
              <Text>Add Student</Text>
              <Inputs
                Name="Name:"
                name="name"
                type="text"
                text="Enter your name"
              />
              <Inputs
                Name="Email:"
                name="email"
                type="email"
                text="Enter your email"
              />
              <CheckDiv>
                <CheckBox
                  id="autoGenerate"
                  type="checkbox"
                  onClick={() => {
                    setischecked(!ischecked);
                  }}
                ></CheckBox>
                <label htmlFor="autoGenerate">Auto generate password</label>
              </CheckDiv>
              {!ischecked ? (
                <>
                  <Inputs
                    Name="Password:"
                    name="password"
                    type="password"
                    text="•••••••••••••••••"
                  />
                  <CheckDiv>
                    <CheckBox
                      id="send-instruct"
                      type="checkbox"
                      checked
                    ></CheckBox>
                    <label htmlFor="send-instruct">
                      Send user instructions on how to login
                    </label>
                  </CheckDiv>
                </>
              ) : (
                <Disabled>
                  <CheckDiv>
                    <CheckBox
                      id="send-instruct"
                      type="checkbox"
                      checked
                      readOnly
                    ></CheckBox>
                    <label htmlFor="send-instruct">
                      Send user instructions via email on how to login
                    </label>
                  </CheckDiv>
                </Disabled>
              )}
            </Formdiv>
          </Form>
        </>
      ) : (
        ""
      )}
    </>
  );
}
