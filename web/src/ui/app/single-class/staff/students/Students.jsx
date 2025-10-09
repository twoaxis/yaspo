import{ React , useState }from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faCircleUser,
	faEllipsisV,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import StudentsPageModal from "../../../../common/StudentsPageModal";

export const AddContainer = styled.div`
	width: 700px;
	margin: 50px auto;
`;

export const BtnAdd = styled.div`
	width: 630px;
	margin: auto;
	padding: 0 30px;
	display: flex;
	align-items: center;
	justify-content: flex-end;
`;

export const BtnDiv = styled.button`
	width: 48px;
	height: 48px;
	display: flex;
	background-color: transparent;
	border: transparent;
	justify-content: center;
	align-items: center;
`;

export const List = styled.div`
	width: 600px;
	height: 48px;
	margin: 10px auto;
	overflow-y: auto;
	display: flex;
	align-items: center;
	justify-content: space-between;
`;
export const Profilediv = styled.div`
	width: calc(100%-48px);
	height: 48px;
	display: flex;
	align-items: center;
`;
export const Icon = styled(FontAwesomeIcon)`
	width: 30px;
	height: auto;
	margin-left: 12px;
`;
export const Name = styled.p`
	font-size: 18px;
	font-weight: 100;
	margin: 0 20px;
`;
export default function Students() {
	const [show, setshow] = useState(false);
	return (
		<>
			{show? <StudentsPageModal/> :""}
			<AddContainer>
				<BtnAdd>
					<BtnDiv onClick={()=>setshow(!show)}>
						<FontAwesomeIcon icon={faAdd} size="2xl" />
					</BtnDiv>
				</BtnAdd>
				<List>
					<Profilediv>
						<Icon icon={faCircleUser}></Icon>
						<Name>Rodina Hazem </Name>
					</Profilediv>
					<BtnDiv>
						<FontAwesomeIcon icon={faEllipsisV} size="xl" />
					</BtnDiv>
				</List>
			</AddContainer>
		</>
	);
}
