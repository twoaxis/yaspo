import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";
import { useState } from "react";
import Button from "../../common/input/Button";



const Main = styled.div`
	background: rgba(255, 255, 255, 1);
	position: relative;
`;
const Header = styled.div`
	margin-top: 37px;
	display: flex;
	align-items: center;
`;
const BackArrow = styled.button`
	font-size: 30px;
	position: absolute;
	width: 44px;
	height: 44px;
	border: none;
	background: none;
	left: 37px;
	margin-top: 15px;
	cursor: pointer;
`;

const Content = styled.form`
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	margin-top: 100px;
	gap: 20px;
`;

const Title = styled.h2`
	font-size: 40px;
	font-weight: 500;
	color: rgba(0, 0, 0, 1);
`;

const Input = styled.input`
	width: 452px;
	height: 50px;
	border-radius: 10px;
	border: 1px solid black;
	border-radius: 10px;
	padding-left: 10px;
`;

const ChooseButton = styled(Button)`
	width: 351px;
	height: 52px;
	padding: 8px 12px;
	font-weight: 400;
	cursor: pointer;
	transition: 0.2s;
	font-size: 16px;
	border: none;
	&:hover {
		background-color: #7f1414;
	}
`;
export default function ChooseClassName({ submit, onBack, type }) {

	const [name, setName] = useState("");

	return (
		<Main>
			<Header>
				<BackArrow onClick={onBack}>
					<FontAwesomeIcon icon={faArrowLeft} />
				</BackArrow>
			</Header>
			<Content onSubmit={(e) => submit(e, name)}>
				<Title>{type === "ORGANIZATION" ? "Choose your organization name" : "Choose your class name"}</Title>
				<Input
					type="text"
					placeholder={type === "ORGANIZATION" ? "Acme University" : "Math 2025"}
					value={name}
					onChange={(e) => setName(e.target.value)}
					required
				/>
				<ChooseButton>Choose</ChooseButton>
			</Content>
		</Main>
	);
}
