import styled from "styled-components";

const Container = styled.div`
	position: fixed;
	left: 0;
	top: 0;
	width: 100%;
	height: 100%;
	z-index: 1;
`;
const Background = styled.div`
	position: absolute;
	left: 0;
	top: 0;
	width: 100%;
	height: 100%;
	background: #000000cd;
	z-index: -2;
`;
const Box = styled.div`
	position: absolute;
	top: 50%;
	left: 50%;
	background: white;
	transform: translate(-50%, -50%);
	width: ${props => props.width ? props.width + "px" : "500px"};
	z-index: 3;
	padding: 35px;
	border-radius: 20px;
`;


export default function Modal({ onDismiss, width, children }) {
	return (
		<Container>
			<Background onClick={onDismiss}></Background>
			<Box width={width}>
				{children}
			</Box>
		</Container>
	)
}