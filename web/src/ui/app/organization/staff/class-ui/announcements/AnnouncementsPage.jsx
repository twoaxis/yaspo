import { useEffect, useState } from "react";
import styled from "styled-components";
import AnnouncementCard from "./AnnouncementCard";
import { useParams } from "react-router-dom";
import AnnouncementService from "../../../../../../services/announcement.service";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faPlus, faBullhorn } from "@fortawesome/free-solid-svg-icons";
import ErrorNotice from "../../../../../common/notice/Error";
import EmptyState from "../../../../../common/notice/EmptyState";
import Modal from "../../../../../common/prompts/Modal";
import AnnouncementCreateModal from "./AnnouncementCreateModal";
import {
	SkeletonCard,
	SkeletonAnnouncements,
	SkeletonPage,
	SkeletonOverlay,
} from "../../../../../common/skeleton/Skeleton.jsx";

const Page = styled("section")`
	width: 100%;
	min-height: 100vh;
`;

const Container = styled("div")`
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
`;

const Header = styled("div")`
	display: flex;
	align-items: center;
	justify-content: space-between;
	margin-bottom: 18px;
`;

const Title = styled("p")`
	font-size: 30px;
	margin-bottom: 5px;
`;

const AddButton = styled("button")`
	width: 34px;
	height: 34px;
	border-radius: 9px;
	border: 1px solid var(--color-border);
	background: var(--color-primary);
	color: white;
	display: grid;
	place-items: center;
	cursor: pointer;
	&:hover {
		background: #821616;
	}
`;

const PostsSection = styled("div")`
	width: 100%;
	display: flex;
	flex-direction: column;
	gap: 14px;
`;

const InvisibleTrigger = styled("div")`
	position: fixed;
	inset: 0;
	z-index: 3;
`;

export default function AnnouncementsPage() {
	const { classId } = useParams();
	const announcementService = new AnnouncementService();

	const [pending, setPending] = useState(true);
	const [announcements, setAnnouncements] = useState([]);
	const [error, setError] = useState(false);
	const [openedOptions, setOpenedOptions] = useState(null);

	const [openCreateModal, setOpenCreateModal] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				setAnnouncements(await announcementService.getAnnouncements(classId));
			} catch {
				setError(true);
			} finally {
				setPending(false);
			}
		})();
	}, [classId]);

	const addAnnouncement = (announcement) => {
		setAnnouncements((prev) => [announcement, ...prev]);
	};

	const removeAnnouncement = (idx) => {
		setOpenedOptions(null);
		setAnnouncements((prev) => prev.filter((_, i) => i !== idx));
	};

	const toggleOpenedOptions = (idx) => {
		if (openedOptions === idx) setOpenedOptions(null);
		else setOpenedOptions(idx);
	};

	return (
		<Page>
			<Container>
				<Header>
					<Title>Announcements</Title>

					<AddButton
						type="button"
						onClick={() => setOpenCreateModal(true)}
						aria-label="Create a new announcement"
					>
						<FontAwesomeIcon icon={faPlus} />
					</AddButton>
				</Header>

				<PostsSection>
					{pending && <SkeletonAnnouncements count={4} />}
					{error && (
						<ErrorNotice>Error loading announcements.</ErrorNotice>
					)}

					{!pending && !error && announcements.length === 0 && (
						<EmptyState
							message="No announcements have been made"
							icon={faBullhorn}
						/>
					)}

					{openedOptions != null && (
						<InvisibleTrigger
							onClick={() => setOpenedOptions(null)}
						/>
					)}

					{announcements.map((announcement, idx) => (
						<AnnouncementCard
							key={announcement.id ?? idx}
							announcement={announcement}
							showOptions={openedOptions === idx}
							setShowOptions={() => toggleOpenedOptions(idx)}
							removeAnnouncement={() => removeAnnouncement(idx)}
						/>
					))}
				</PostsSection>
			</Container>

			{openCreateModal && (
				<Modal onDismiss={() => setOpenCreateModal(false)} width={400}>
					<AnnouncementCreateModal
						addAnnouncement={(a) => {
							addAnnouncement(a);
							setOpenCreateModal(false);
						}}
					/>
				</Modal>
			)}
		</Page>
	);
}
