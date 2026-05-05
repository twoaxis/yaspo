import { useEffect, useState } from "react";
import styled from "styled-components";
import AnnouncementCard from "./AnnouncementCard";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faBullhorn } from "@fortawesome/free-solid-svg-icons";
import AnnouncementService from "../../../../../../../services/announcement.service";
import ErrorNotice from "../../../../../../common/notice/Error";
import EmptyState from "../../../../../../common/notice/EmptyState";
import { SkeletonAnnouncements } from "../../../../../../common/skeleton/Skeleton";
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


const LoadingSpinner = styled(FontAwesomeIcon)`
	text-align: center;
	margin: 0 auto;
	display: block;
	margin-top: 30px;
	font-size: 55px;
`;

const PostsSection = styled("div")`
	width: 100%;
	display: flex;
	flex-direction: column;
	gap: 14px;
`;

export default function AnnouncementsPage() {
	const announcementService = new AnnouncementService();

	const [pending, setPending] = useState(true);
	const [announcements, setAnnouncements] = useState([]);
	const [error, setError] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				setAnnouncements(await announcementService.getAnnouncements());
			} catch {
				setError(true);
			} finally {
				setPending(false);
			}
		})();
	}, []);

	return (
		<Page>
			<Container>
				<Header>
					<Title>Announcements</Title>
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

					{announcements.map((announcement, idx) => (
						<AnnouncementCard
							key={announcement.id ?? idx}
							announcement={announcement}
						/>
					))}
				</PostsSection>
			</Container>
		</Page>
	);
}
