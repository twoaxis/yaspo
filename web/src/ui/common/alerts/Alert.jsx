import styled, { keyframes } from "styled-components";

const fadeOut = keyframes`
	5%,90%{
		top: 20px;
	}
	100% {
		top: -100px;
	}
`;
const fade = keyframes`
	100% {
		width: 0;
	}
`;
const AlertBox = styled("div")`
	position: absolute;
	top: -100px;
	left: 50%;
	z-index: 1000;
	transform: translateX(-50%);
	border-radius: 7px;
	padding: 20px 35px;
	color: var(--color-background);
	background: ${(props) => (props.type == "success" ? "#35da29" : "#c41616")};
	box-shadow: 0 0 20px
		${(props) => (props.type == "success" ? "#00ff00" : "#ff0000")};
	cursor: default;
	animation: ${fadeOut} 8s ease-in-out;
	overflow: hidden;
`;
const Para = styled("p")`
	font-size: 16px;
	font-weight: 700;
`;
const Loding = styled("div")`
	position: absolute;
	bottom: 0;
	left: 0;
	width: 100%;
	height: 6px;
	background: ${(props) => (props.type == "success" ? "#00ff00" : "#ff0000")};
	animation: ${fade} 8s ease-in-out;
`;
export default function Alert(props) {
	return (
		<>
			<AlertBox type={props.type}>
				<Para>{props.para}</Para>
				<Loding type={props.type}/>
			</AlertBox>
        </>
    )
}
