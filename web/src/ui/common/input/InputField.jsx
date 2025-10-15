import React from "react";
import styled from "styled-components";

export const InputFields = styled.input`
	width: ${(props) => (props.width ? props.width : "420px")};
	height: 40px;
	display: block;
	border: 1px solid black;
	border-radius: 7px;
	padding-left: 10px;
	margin-block: 5px 10px;
	caret-color: var(--color-primary);
	outline-color: var(--color-primary);
	&::placeholder{
		color: #0000005b;
		font-size: 15px;
	}
`;
export const StyledDiv = styled.div`
	padding-block: 15px;
`;
export default function InputField({ ...props }) {
	return (
		<>
			<StyledDiv>
				<label htmlFor={props.name}>{props.Name}</label>
				<InputFields {...props}></InputFields>
			</StyledDiv>
		</>
	);
}
