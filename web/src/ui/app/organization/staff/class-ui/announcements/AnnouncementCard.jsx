import {
	faCircleUser,
	faEllipsisV,
	faTrashAlt,
} from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import styled from "styled-components";
import { formatTime } from "../../../../../../util/time.util";
import { useState } from "react";
import AnnouncementService from "../../../../../../services/announcement.service";
import { trackEvent } from "../../../../../../lib/analytics";

const Card = styled("div")`
	width: 100%;
	border-bottom: 1px solid var(--color-border);
	background: white;
	padding: 16px 0;
`;

const TopRow = styled("div")`
	width: 100%;
	display: flex;
	align-items: flex-start;
	justify-content: space-between;
	position: relative;
`;

const Left = styled("div")`
	display: flex;
	gap: 12px;
	align-items: center;
`;

const Avatar = styled("div")`
	width: 36px;
	height: 36px;
	border-radius: 50%;
	background: #f1eaff;
	display: grid;
	place-items: center;
	flex-shrink: 0;
`;

const ProfileAvatar = styled(FontAwesomeIcon)`
	font-size: 18px;
	width: 35px;
	height: auto;
`;

const Details = styled("div")`
	display: flex;
	flex-direction: column;
	gap: 2px;
`;

const ProfileName = styled("p")`
	font-size: 16px;
	font-weight: 400;
	margin: 0;
`;

const DateText = styled("p")`
	font-size: 12px;
	color: #0000008c;
	margin: 0;
`;

const Optionss = styled("button")`
	width: 34px;
	height: 34px;
	border-radius: 10px;
	border: 1px solid transparent;
	background: transparent;
	cursor: pointer;
	display: grid;
	place-items: center;
	transition: 0.2s;
	z-index: 4;

	&:hover {
		background: var(--color-background-secondary);
		border-color: #00000012;
	}
`;

const Menu = styled("div")`
	position: absolute;
	top: 42px;
	right: 0;
	background: white;
	width: 140px;
	border-radius: 12px;
	border: 1px solid var(--color-border);
	box-shadow: 0 12px 30px #0000001a;
	z-index: 100;
	overflow: hidden;
	text-align: center;
`;

const MenuItem = styled("button")`
	cursor: pointer;
	width: 100%;
	display: flex;
	align-items: center;
	gap: 10px;
	text-align: left;
	background: none;
	border: none;
	padding: 12px 12px;
	font-size: 16px;

	&:hover {
		background: var(--color-background-secondary);
	}

	&:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}
`;

const Para = styled("p")`
	margin: 12px 0 0;
	font-size: 14px;
	line-height: 1.7;
	color: #000000d0;
	white-space: pre-wrap;
`;

export default function AnnouncementCard({
	announcement,
	showOptions,
	setShowOptions,
	removeAnnouncement,
}) {
	const announcementService = new AnnouncementService();
	const { id, created_at: createdAt, author, content } = announcement;

	const [pending, setPending] = useState(false);
	const [error, setError] = useState();

	const deleteAnnouncement = async () => {
		setPending(true);
		setError(null);

		try {
			if (!id) {
				removeAnnouncement();
				return;
			}

			await announcementService.deleteAnnouncement(id);
			trackEvent("delete_announcement", { announcement_id: id });
			removeAnnouncement();
		} catch {
			setError(true);
		} finally {
			setPending(false);
		}
	};

	return (
		<Card>
			<TopRow>
				<Left>
					<Avatar>
						<ProfileAvatar icon={faCircleUser} />
					</Avatar>

					<Details>
						<ProfileName>{author}</ProfileName>
						<DateText>{formatTime(new Date(createdAt))}</DateText>
					</Details>
				</Left>

				<Optionss type="button" aria-label="More options" onClick={() => setShowOptions()}>
					<FontAwesomeIcon icon={faEllipsisV} />
				</Optionss>

				{showOptions && (
					<Menu>
						<MenuItem
							onClick={() => deleteAnnouncement()}
							disabled={pending}
						>
							<FontAwesomeIcon icon={faTrashAlt} />
							Delete
						</MenuItem>
					</Menu>
				)}
			</TopRow>

			<Para>{content}</Para>
		</Card>
	);
}
