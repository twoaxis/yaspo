import styled from "styled-components";
import Button from "../../../../common/input/Button";
import { useContext, useState } from "react";
import AnnouncementService from "../../../../../services/announcement.service";
import UserContext from "../../../../../context/UserContext";

const TypingArea = styled("form")`
	margin: auto;
	border-bottom: solid var(--color-border) 1px;
	display: flex;
	flex-direction: column;
	align-items: flex-end;
	margin-bottom: 30px;
`;
const TextArea = styled("textarea")`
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
		outline-color: gray;
	}
`;
const PostButton = styled(Button)`
	top: 205px;
	height: 40px;
	right: 0;
	margin: 10px 0;
`;

export default function AnnouncementCreateForm({ addAnnouncement }) {

	const announcementService = new AnnouncementService();
	const { user } = useContext(UserContext);
 
	const [ pending, setPending ] = useState(false);
	const [ content, setContent ] = useState("");
	const [ error, setError ] = useState(false);

	const submit = async (e) => {
		e.preventDefault();

		setPending(true);
		setError(false);

		try {
			await announcementService.createAnnouncement(content);

			addAnnouncement({
				content,
				author: user.name,
				created_at: new Date()
			});

			setContent("");

			e.target.reset();
		}
		catch {
			setError(true);

			// TODO: Show errors
		}	
		finally {
			setPending(false);
		}
	}

	return (
		<TypingArea
			onSubmit={submit}
		>
			<TextArea 
				placeholder="Write an announcement to the students..." 
				onChange={(e) => setContent(e.target.value)}
				disabled={pending}
			/>
			<PostButton 
				onClick={() => Post()}
				disabled={pending}
			>Post</PostButton>
		</TypingArea>
	)
};