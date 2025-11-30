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


const InvisibleTrigger = styled("div")`
	position: fixed;
	top: 0;
	left: 0;
	width: 100%;
	height: 100%;
	z-index: 3; 
`;


export default function AnnouncementsPage() {
	
	const announcementService = new AnnouncementService();

	const [ pending, setPending ] = useState(true);
	const [ announcements, setAnnouncements ] = useState([]);
	const [ error, setError ] = useState(false);
	const [ openedOptions, setOpenedOptions ] = useState(null);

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
	const removeAnnouncement = (idx) => {
		setOpenedOptions(null);
		setAnnouncements(announcements.filter((_, i) => idx != i));
	}

	const toggleOpenedOptions = (idx) => {
		if(openedOptions === idx) {
			setOpenedOptions(null);
		}
		else {
			setOpenedOptions(idx);
		}
	}

	return (
		<Container>
			<AnnouncementCreateForm addAnnouncement={addAnnouncement} />
			<PostsSection>
				{pending && <LoadingSpinner icon={faSpinner} spin={true}/>}
				{error && <ErrorNotice>Error loading announcements.</ErrorNotice>}
				{openedOptions != null && <InvisibleTrigger onClick={() => setOpenedOptions(null)}/>	}
				{announcements.map((announcement, idx) =>
					<Announcement 
						announcement={announcement} 
						showOptions={openedOptions === idx} 
						setShowOptions={() => toggleOpenedOptions(idx)} 
						removeAnnouncement={() => removeAnnouncement(idx)}
					/>
				)}
			</PostsSection>
		</Container>
	)
}
