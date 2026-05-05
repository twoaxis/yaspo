import styled from 'styled-components'

const SecondaryButton = styled("button")`
	height: 52px;
	font-size: 16px;
	font-weight: 100;
	color: var(--color-primary);
	background: transparent;
	border: 1px solid var(--color-primary);
	border-radius: 7px;
	padding: 0 20px;
	cursor: pointer;

	&:disabled{
	 opacity:0.5;
	}
`;
export default SecondaryButton;
