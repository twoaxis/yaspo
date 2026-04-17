import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faCheck } from "@fortawesome/free-solid-svg-icons";
import { useParams, useNavigate } from "react-router-dom";
import { useState } from "react";

const Wrapper = styled.div`
	height: 100%;
	display: flex;
	align-items: center;
	justify-content: center;
`;

const Content = styled.div`
	text-align: center;
`;

const IconBox = styled.div`
	width: 70px;
	height: 70px;
	background: var(--color-primary);
	border-radius: 12px;
	display: flex;
	align-items: center;
	justify-content: center;
	margin: 0 auto 20px;
`;

const Message = styled.p`
	font-size: 20px;
	line-height: 1.5;
	margin-bottom: 20px;
	color: black;
`;

export default function FinishAssignment() {
	const { id } = useParams();
	const navigate = useNavigate();
	const [pending, setPending] = useState(false);

	return (
		<Wrapper>
			<Content>
				<IconBox>
					<FontAwesomeIcon
						icon={faCheck}
						size="2xl"
						color="var(--color-background)"
					/>
				</IconBox>
				<Message>
					Your assignment has been <br /> created successfully!
				</Message>
				<Button
					onClick={() => {
						if (pending) return;
						setPending(true);
						navigate(`/staff/assignments/${id}`);
					}}
					disabled={pending}
				>
					{pending ? "Redirecting..." : "View Assignment"}
				</Button>
			</Content>
		</Wrapper>
	);
}
