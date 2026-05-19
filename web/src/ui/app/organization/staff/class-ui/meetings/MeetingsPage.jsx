import { useEffect, useState, useContext } from "react";
import { useParams } from "react-router-dom";
import styled, { keyframes } from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faPlus,
	faVideo,
	faVideoSlash,
	faMicrophone,
	faClock,
	faCircle,
	faCheckCircle,
} from "@fortawesome/free-solid-svg-icons";
import MeetingService from "../../../../../../services/meeting.service";
import EmptyState from "../../../../../common/notice/EmptyState";
import Modal from "../../../../../common/prompts/Modal";
import MeetingRoom from "../../../../single-class/staff/meetings/MeetingRoom";
import { ProfileListBody, SkeletonTable } from "../../../../../common/skeleton/Skeleton";
import { useMeeting } from "../../../../../../context/MeetingContext";

const Page = styled.section`
	width: 100%;
	min-height: 100vh;
`;
const Container = styled.div`
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
`;
const Header = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	margin-bottom: 28px;
`;
const Title = styled.p`
	font-size: 30px;
	margin-bottom: 4px;
`;
const Subtitle = styled.p`
	font-size: 13px;
	color: #888;
`;
const AddButton = styled.button`
	width: 34px;
	height: 34px;
	border-radius: 9px;
	border: 1px solid var(--color-border);
	background: var(--color-primary);
	color: white;
	display: grid;
	place-items: center;
	cursor: pointer;
	&:hover { opacity: 0.85; }
`;
const pulse = keyframes`0%,100%{opacity:1}50%{opacity:.4}`;
const ActiveBanner = styled.div`
	background: #fff8f0;
	border: 1px solid #ffd0a0;
	border-radius: 14px;
	padding: 18px 24px;
	display: flex;
	align-items: center;
	gap: 16px;
	margin-bottom: 28px;
`;
const LiveDot = styled(FontAwesomeIcon)`
	color: #e05f00;
	font-size: 10px;
	animation: ${pulse} 1.8s ease-in-out infinite;
`;
const BannerText = styled.div`flex: 1;`;
const BannerTitle = styled.p`font-weight:600;font-size:15px;margin:0;color:#c84b00;`;
const BannerSub = styled.p`font-size:12px;color:#a06030;margin:2px 0 0;`;
const JoinBannerButton = styled.button`
	background: var(--color-primary);
	color: white;
	border: none;
	border-radius: 9px;
	padding: 9px 20px;
	font-size: 14px;
	cursor: pointer;
	&:hover { opacity: 0.85; }
`;
const SectionLabel = styled.p`
	font-size:13px;font-weight:600;color:#aaa;
	letter-spacing:.5px;text-transform:uppercase;margin-bottom:12px;
`;
const MeetingList = styled.div`display:flex;flex-direction:column;gap:8px;`;
const MeetingCard = styled.div`
	background: var(--color-background-secondary,#f7f7f7);
	border: 1px solid var(--color-border,#e5e5e5);
	border-radius: 12px;
	padding: 16px 20px;
	display: flex;
	align-items: center;
	gap: 16px;
`;
const MeetingIcon = styled.div`
	width:40px;height:40px;border-radius:10px;
	background:#f0f0f0;display:grid;place-items:center;color:#aaa;font-size:16px;flex-shrink:0;
`;
const MeetingInfo = styled.div`flex:1;`;
const MeetingName = styled.p`font-size:15px;font-weight:600;margin:0;`;
const MeetingMeta = styled.p`font-size:12px;color:#888;margin:3px 0 0;`;
const StatusBadge = styled.span`
	padding:2px 8px;border-radius:20px;font-size:11px;font-weight:600;
	background:#f0f0f0;color:#888;
`;
const ModalContent = styled.div``;
const ModalTitle = styled.p`font-size:20px;font-weight:700;margin-bottom:20px;`;
const Label = styled.label`font-size:13px;font-weight:600;display:block;margin-bottom:6px;color:#555;`;
const Input = styled.input`
	width:100%;padding:10px 14px;border-radius:9px;
	border:1px solid var(--color-border,#ddd);font-size:14px;
	box-sizing:border-box;outline:none;
	&:focus{border-color:var(--color-primary);}
`;
const CreateButton = styled.button`
	width:100%;margin-top:18px;padding:12px;
	background:var(--color-primary);color:white;border:none;border-radius:10px;
	font-size:15px;font-weight:600;cursor:pointer;
	&:disabled{opacity:.5;cursor:not-allowed;}
`;

function formatTime(d) {
	return new Date(d).toLocaleString(undefined, { month:"short", day:"numeric", hour:"2-digit", minute:"2-digit" });
}

const meetingService = new MeetingService();

export default function OrgMeetingsPage({ isEducator = false }) {
	const { classId } = useParams();
	const [meetings, setMeetings] = useState([]);
	const [pending, setPending] = useState(true);
	const [error, setError] = useState(false);
	const [showCreateModal, setShowCreateModal] = useState(false);
	const [meetingName, setMeetingName] = useState("");
	const [creating, setCreating] = useState(false);
	// use global meeting context
	const { startOrJoin } = useMeeting();

	const activeMeetings = meetings.filter(m => m.status === "ACTIVE");
	const pastMeetings = meetings.filter(m => m.status !== "ACTIVE");

	useEffect(() => {
		(async () => {
			try {
				const data = await meetingService.getMeetings(classId);
				setMeetings(data);
			} catch { setError(true); }
			finally { setPending(false); }
		})();
	}, [classId]);

	const handleCreate = async () => {
		if (!meetingName.trim()) return;
		setCreating(true);
		try {
			const data = await meetingService.startMeeting(meetingName.trim(), classId);
			setMeetings(prev => [data.meeting, ...prev]);
			startOrJoin(data.token, data.meeting, isEducator, handleEndMeeting);
			setShowCreateModal(false);
			setMeetingName("");
		} catch { alert("Failed to start meeting."); }
		finally { setCreating(false); }
	};

	const handleJoin = async (meeting) => {
		try {
			const data = await meetingService.joinMeeting(meeting.id, classId);
			startOrJoin(data.token, meeting, isEducator, handleEndMeeting);
		} catch { alert("Failed to join meeting."); }
	};

	const handleEndMeeting = async (meetingId) => {
		try {
			await meetingService.endMeeting(meetingId, classId);
			setMeetings(prev => prev.map(m => m.id === meetingId ? { ...m, status: "COMPLETED" } : m));
		} catch {}
	};

	return (
		<Page>
			<Container>
				<Header>
					<div>
						<Title>Meetings</Title>
						<Subtitle>Join a live class session or review past meetings</Subtitle>
					</div>
					{isEducator && (
						<AddButton type="button" id="start-meeting-btn" onClick={() => setShowCreateModal(true)}>
							<FontAwesomeIcon icon={faPlus} />
						</AddButton>
					)}
				</Header>

				{pending && <ProfileListBody padding="0"><SkeletonTable rows={5} /></ProfileListBody>}

				{!pending && !error && (
					<>
						{activeMeetings.length > 0 && (
							<>
								<SectionLabel>Live Now</SectionLabel>
								{activeMeetings.map(m => (
									<ActiveBanner key={m.id}>
										<LiveDot icon={faCircle} />
										<BannerText>
											<BannerTitle>{m.name}</BannerTitle>
											<BannerSub><FontAwesomeIcon icon={faClock} style={{fontSize:10}} /> Started {formatTime(m.time)}</BannerSub>
										</BannerText>
										<JoinBannerButton id={`join-meeting-${m.id}`} onClick={() => handleJoin(m)}>
											<FontAwesomeIcon icon={faVideo} style={{marginRight:8}} />Join
										</JoinBannerButton>
									</ActiveBanner>
								))}
							</>
						)}
						{pastMeetings.length > 0 && (
							<>
								<SectionLabel style={{ marginTop: activeMeetings.length > 0 ? 24 : 0 }}>Past Meetings</SectionLabel>
								<MeetingList>
									{pastMeetings.map(m => (
										<MeetingCard key={m.id}>
											<MeetingIcon><FontAwesomeIcon icon={faCheckCircle} /></MeetingIcon>
											<MeetingInfo>
												<MeetingName>{m.name}</MeetingName>
												<MeetingMeta><FontAwesomeIcon icon={faClock} style={{fontSize:10}} /> {formatTime(m.time)}</MeetingMeta>
											</MeetingInfo>
											<StatusBadge>Ended</StatusBadge>
										</MeetingCard>
									))}
								</MeetingList>
							</>
						)}
						{meetings.length === 0 && <EmptyState message="No meetings yet. Start one to get going!" icon={faVideo} />}
					</>
				)}

				{error && <EmptyState message="Could not load meetings." icon={faVideoSlash} />}
			</Container>

			{showCreateModal && (
				<Modal onDismiss={() => setShowCreateModal(false)} width={420}>
					<ModalContent>
						<ModalTitle>Start a New Meeting</ModalTitle>
						<Label htmlFor="meeting-name-input">Meeting Name</Label>
						<Input
							id="meeting-name-input"
							type="text"
							placeholder="e.g. Chapter 5 Revision"
							value={meetingName}
							onChange={e => setMeetingName(e.target.value)}
							onKeyDown={e => e.key === "Enter" && handleCreate()}
							autoFocus
						/>
						<CreateButton onClick={handleCreate} disabled={creating || !meetingName.trim()}>
							{creating ? "Starting…" : "Start Meeting"}
						</CreateButton>
					</ModalContent>
				</Modal>
			)}
		</Page>
	);
}
