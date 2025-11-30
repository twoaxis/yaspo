import { faCircleUser, faEllipsisVertical } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import styled from "styled-components";
import { formatTime } from "../../../../../util/time.util";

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
`;
const Para = styled("p")`
	width: 100%;
	height: auto;
	margin-top: 20px;
`;

export default function Announcement({ announcement }) {

	const { created_at: createdAt, author, content } = announcement;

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
				<Ellipsis icon={faEllipsisVertical} />
			</ProfileSec>
			<Para>
				{content}
			</Para>
		</Posts>
	)
}
