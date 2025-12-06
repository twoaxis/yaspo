import styled from "styled-components";
import { Header } from "./ChoosePlan";
import { BackArrow } from "./ChoosePlan";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";
import { Main } from "./ChoosePlan";
import { useState } from "react";
import Button from "../../common/input/Button";
import { useNavigate } from "react-router-dom";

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
export default function ChooseClassName({ submit }) {

	const [name, setName] = useState("");
	const navigate = useNavigate();

	return (
		<Main>
			<Header>
				<BackArrow onClick={() => navigate(0)}>
					<FontAwesomeIcon icon={faArrowLeft} />
				</BackArrow>
			</Header>
			<Content onSubmit={(e) => submit(e, name)}>
				<Title>Choose your class name</Title>
				<Input
					type="text"
					placeholder="Math 2025"
					value={name}
					onChange={(e) => setName(e.target.value)}
					required
				/>
				<ChooseButton>Choose</ChooseButton>
			</Content>
		</Main>
	);
}
