import { faCircleUser, faEllipsisVertical } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import styled from "styled-components";

export const Posts = styled("div")`
	width: 100%;
	min-height: 100px;
	border: 1px solid var(--color-border);
	border-radius: 15px;
	padding: 15px 15px 15px 24px;
	margin: 25px 0;
`;
export const ProfileSec = styled("div")`
	width: 100%;
	height: 40px;
	display: flex;  
	justify-content: space-between;
`;
export const ProfileDetails = styled("div")`
	width: 100%;
	height: auto;
	display: flex;
	`;
export const ProfileAvatar = styled(FontAwesomeIcon)`
	width: 30px;
	height: auto;
	margin: 0 0 12px 0;
	align-items: center;
	`;
export const ProfileName = styled("p")`
	font-size: 12px;
	margin: 7px 10px;
	`;
export const Ellipsis = styled(FontAwesomeIcon)`
	margin: 7px 0 7px 10px;
	`;
export const Para = styled("p")`
	width: 100%;
	height: auto;
	`;

export default function Announcement({ content }) {
	return (
		<Posts>
			<ProfileSec>
				<ProfileDetails>
					<ProfileAvatar icon={faCircleUser} />
					<ProfileName>Mr. Mahmoud Morad</ProfileName>
				</ProfileDetails>
				<Ellipsis icon={faEllipsisVertical} />
			</ProfileSec>
			<Para>
				{content}
			</Para>
		</Posts>
	)
}
