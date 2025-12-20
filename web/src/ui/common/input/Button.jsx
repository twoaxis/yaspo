import styled from 'styled-components'

const Button = styled("button")`
	height: 52px;
	font-size: 16px;
	font-weight: 100;
	color: var(--color-background);
	background: var(--color-primary);
	border: none;
	border-radius: 7px;
	padding: 0 20px;
	cursor: pointer;

	&:disabled{
	 opacity:0.5;
	}
`;
export default Button;