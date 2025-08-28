import React, { useState } from "react";
import styled from "styled-components";
import Inputs from '../../../../common/input/Inputs'
import Button from '../../../../common/input/Button'
import Students from "./Students";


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
export const LoginButton = styled(Button)`
  margin-top: 20px;
  `
export const LoginDiv = styled.div`
  display: flex;
  justify-content: center;
  
`

export default function StudentsPage() {
  const [isopen, setisopen] = useState(false);
  const [ischecked, setischecked] = useState(false);
  return (
    <>
      <Students event={() => setisopen(!isopen)}></Students>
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
                  <LoginDiv>
                    <LoginButton>Create Student</LoginButton>
                  </LoginDiv>
                </>
              ) : (
                <>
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
                  <LoginDiv>
                    <LoginButton>Create Student</LoginButton>
                  </LoginDiv>
                </>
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
