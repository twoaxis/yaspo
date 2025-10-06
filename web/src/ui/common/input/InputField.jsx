import React from "react";
import styled from "styled-components";

export const InputFields = styled.input`
	width: ${(props) => (props.width ? props.width : "420px")};
	height: 40px;
	display: block;
	border: 1px solid black;
	border-radius: 10px;
<<<<<<< HEAD
	padding: 10px;
=======
	padding-left: 10px;
>>>>>>> dbd401b (feat:Login functionality)
`;
export const StyledDiv = styled.div`
	padding-block: 15px;
`;
export default function InputField({ ...props }) {
	return (
		<>
			<StyledDiv>
<<<<<<< HEAD
				<label htmlFor={props.name}>{props.label}:</label>
=======
				<label htmlFor={props.name}>{props.Name}</label>
>>>>>>> dbd401b (feat:Login functionality)
				<InputFields {...props}></InputFields>
			</StyledDiv>
		</>
	);
}
