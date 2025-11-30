import { useEffect, useState } from 'react';
import styled from 'styled-components';
import  Button  from '../../../../common/input/Button';
import Announcement from './Announcement';
import AnnouncementCreateForm from './AnnouncementCreateForm';
import AnnouncementService from '../../../../../services/announcement.service';
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import { faSpinner } from '@fortawesome/free-solid-svg-icons';
import ErrorNotice from '../../../../common/notice/Error';

const Container = styled("section")`
	width: 500px;
	margin: 50px auto;
`;

const LoadingSpinner = styled(FontAwesomeIcon)`
	text-align: center;
	margin: 0 auto;
	display: block;
	margin-top: 30px;
	font-size: 60px;
`;

const PostsSection = styled("div")`
	width: 100%;
`;

export default function AnnouncementsPage() {
	
	const announcementService = new AnnouncementService();

	const [ pending, setPending ] = useState(true);
	const [ announcements, setAnnouncements ] = useState([]);
	const [ error, setError ] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				setAnnouncements(await announcementService.getAnnouncements());
			}	
			catch {
				setError(true);
			}
			finally {
				setPending(false);
			}
		})();
	}, []);

	const addAnnouncement = (announcement) => {
		setAnnouncements([
			announcement,
			...announcements
		]);
	}

	return (
		<Container>
			<AnnouncementCreateForm addAnnouncement={addAnnouncement} />
			<PostsSection>
				{pending && <LoadingSpinner icon={faSpinner} spin={true}/>}
				{error && <ErrorNotice>Error loading announcements.</ErrorNotice>}
				{announcements.map((announcement) =>
					<Announcement announcement={announcement} />
				)}
			</PostsSection>
		</Container>
	)
}
