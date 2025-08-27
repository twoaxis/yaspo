import { useState } from 'react';
import styled from 'styled-components';
import  Button  from '../../../../common/input/Button';
import Announcement from './Announcement';


export const TypingSection = styled("div")`
	width: 100%;
	height: 260px;
`; 
export const TypingArea = styled("div")`
	width: 500px;
	height: 260px;
	margin: auto;
	border-bottom: solid var(--color-border) 1px;
	align-content: center;
	position: relative;
`;
export const TextArea = styled("textarea")`
	width: 500px;
	height: 140px;
	background: var(--color-background-secondary);
	font-size: 15px;
	border: none;
	border-radius: 15px;
	padding: 18px 24px;
	resize: none;
	caret-color: var(--color-primary);
	&::placeholder{
		color: #0000005b;
		font-size: 15px;
	}
	&:focus{
		outline-color: var(--color-primary);
	}
`;
export const PostButton = styled(Button)`
	position: absolute;
	top: 205px;
	right: 0;
`;
export const PostsSection = styled("div")`
	width: 100%;
	height: calc(100% - 250px);
`;
export const PostsList = styled("div")`
	width: 500px;
	height: 250px;
	margin: auto;
`;

export default function AnnouncementsPage() {
	const [para, setPara] = useState([
		"This is the newest announcement. New.",
		"Tomorrow we have a meeting at 10 PM eastern european time."
	]);
	const [newPara, setNewPara] = useState("")
	function Post() {
		setPara(para => [...para, newPara]);
		setNewPara("")
	}
	function ChangeInput(param) {
		setNewPara(param.target.value)
	}
	return (
		<>
			<TypingSection>
				<TypingArea>
					<TextArea placeholder="Write an announcement to the students..." value={newPara} onChange={ChangeInput}/>
					<PostButton onClick={() => Post()}>Post</PostButton>
				</TypingArea>
			</TypingSection>
			<PostsSection>
				<PostsList>
					{para.map((para) =>
						<Announcement content={para} />
					)}
				</PostsList>
			</PostsSection>
		</>
	)
}
