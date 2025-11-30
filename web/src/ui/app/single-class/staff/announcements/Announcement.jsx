import { faCircleUser, faEllipsisVertical } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import styled from "styled-components";
import { formatTime } from "../../../../../util/time.util";
import { useEffect, useState } from "react";
import AnnouncementService from "../../../../../services/announcement.service";

const Posts = styled("div")`
	width: 100%;
	border: 1px solid var(--color-border);
	border-radius: 15px;
	padding: 15px 15px 15px 24px;

	+ div {
		margin: 25px 0;
	}
`;
const ProfileSec = styled("div")`
	width: 100%;
	display: flex;  
	align-items: center;
	position: relative;
`;
const AuthorDetails = styled("div")`
	width: 100%;
	display: flex;
	align-items: center;
`;

const ProfileAvatar = styled(FontAwesomeIcon)`
	width: 30px;
	height: auto;
	align-items: center;
`;
const Details = styled("div")`
	margin: 0 10px;
`;
const ProfileName = styled("p")`
	font-size: 15px;
	font-weight: bold;
`;
const DateText = styled("p")`
	font-size: 12px;
`;
const Ellipsis = styled(FontAwesomeIcon)`
	font-size: 15px;
	cursor: pointer;
	z-index: 4;
`;
const Para = styled("p")`
	width: 100%;
	height: auto;
	margin-top: 20px;
`;
const Container = styled("div")`
	position: absolute;	
	top: 30px;
	right: 0;
	background: white;
	width: 100px;
	border-radius: 5px;
	border: 1px solid var(--color-border);
	box-shadow: 0 0 10px #0003;
	z-index: 100;
	overflow: hidden;
`;
const Selection = styled("button")`
	cursor: pointer;
	width: 100%;
	display: block;
	text-align: left;
	background: none;
	border: none;
	padding: 10px;
	
	&:hover {
		background: #eee;
	}
`;
export default function Announcement({ announcement, showOptions, setShowOptions, removeAnnouncement }) {

	const announcementService = new AnnouncementService();

	const { id, created_at: createdAt, author, content } = announcement;

	const [ pending, setPending ] = useState(false);
	const [ error, setError ] = useState();

	const deleteAnnouncement = async () => {
		setPending(true);
		setError(null);
		
		try {
			await announcementService.deleteAnnouncement(id);

			removeAnnouncement();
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
		<Posts>
			<ProfileSec>
				<AuthorDetails>
					<ProfileAvatar icon={faCircleUser} />
					<Details>
						<ProfileName>{author}</ProfileName>
						<DateText>{formatTime(new Date(createdAt))}</DateText>
					</Details>
				</AuthorDetails>
				<Ellipsis icon={faEllipsisVertical} onClick={() => setShowOptions()} />

				{showOptions && <>
					<Container onClick={() => deleteAnnouncement()}>
						<Selection onClick={() => removeAnnouncement()} disabled={pending}>Delete</Selection>
					</Container>
				</>}
			</ProfileSec>
			<Para>
				{content}
			</Para>
		</Posts>
	)
}
