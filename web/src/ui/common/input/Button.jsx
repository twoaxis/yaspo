import React from 'react'
import styled from 'styled-components'

const Button = styled("button")`
	width: ${(props) => (props.width ? props.width : "120px")};
	height: 38px;
	font-size: 12px;
	font-weight: 100;
	color: var(--color-background);
	background: var(--color-primary);
	border: none;
	border-radius: 7px;
	transition: all 200ms ease-in-out;
	&:hover{
		transform: scale(1.02);
		background: #c41616;
	}
	&:active{
		transform: scale(0.98);
	}
`;
export default Button;