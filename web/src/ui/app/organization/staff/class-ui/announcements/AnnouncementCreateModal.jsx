import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import { useContext, useEffect, useRef, useState } from "react";
import { useParams } from "react-router-dom";
import AnnouncementService from "../../../../../../services/announcement.service";
import UserContext from "../../../../../../context/UserContext";
import { trackEvent } from "../../../../../../lib/analytics";

const Wrapper = styled("form")`
	display: flex;
	flex-direction: column;
	gap: 14px;
`;

const ModalTitle = styled("p")`
	font-size: 24px;
	margin-bottom: 5px;
`;

const TextArea = styled("textarea")`
	width: 100%;
	height: 120px;
	font-size: 14px;
	border: 1px solid black;
	border-radius: 14px;
	padding: 14px 16px;
	resize: none;
	transition: 0.2s;

	&::placeholder {
		color: #0000006b;
	}
`;

const Actions = styled("div")`
	display: flex;
	justify-content: flex-end;
`;

const SendButton = styled(Button)`
	height: 40px;
	padding: 0 18px;
	border-radius: 10px;
	font-weight: 600;
	width: 100%;
`;

export default function AnnouncementCreateModal({ addAnnouncement }) {
	const { classId } = useParams();
	const announcementService = new AnnouncementService();
	const { user } = useContext(UserContext);

	const [pending, setPending] = useState(false);
	const [content, setContent] = useState("");
	const [error, setError] = useState(false);

	const textareaRef = useRef(null);
	useEffect(() => {
		textareaRef.current?.focus();
	}, []);

	const submit = async (e) => {
		e.preventDefault();

		setPending(true);
		setError(false);

		try {
			const created =
				await announcementService.createAnnouncement(content, classId);

			addAnnouncement({
				id: created.id,
				content,
				author: user.name,
				created_at: new Date(),
			});

			trackEvent("create_announcement");

			setContent("");
			e.target.reset();
		} catch {
			setError(true);
		} finally {
			setPending(false);
		}
	};

	return (
		<Wrapper onSubmit={submit}>
			<ModalTitle>Send an announcement</ModalTitle>

			<TextArea
				ref={textareaRef}
				placeholder="What do you wish to announce?"
				value={content}
				onChange={(e) => setContent(e.target.value)}
				disabled={pending}
			/>

			<Actions>
				<SendButton type="submit" disabled={pending || !content.trim()}>
					Send
				</SendButton>
			</Actions>
		</Wrapper>
	);
}
