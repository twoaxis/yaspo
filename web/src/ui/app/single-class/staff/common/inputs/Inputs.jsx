import React from "react";
import styled from "styled-components";

export const InputField = styled.input`
  width: 420px;
  height: 40px;
  display: block;
  border-radius: 10px;
  padding-left: 10px;
  opacity: 0.5;
`;
export const StyledDiv = styled.div`
  padding-block: 15px;
`;
export default function Inputs(props) {
  return (
    <>
      <StyledDiv>
        <label htmlFor={props.name}>{props.Name}</label>
        <InputField
          id={props.name}
          type={props.type}
          placeholder={props.text}
        ></InputField>
      </StyledDiv>
    </>
  );
}
