import { useEffect, useRef, useState } from "react";
import styled, { keyframes } from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faVideo,
	faVideoSlash,
	faMicrophone,
	faMicrophoneSlash,
	faPhone,
	faUsers,
	faCircleUser,
	faComment,
	faPaperPlane,
	faCompress,
	faExpand,
	faDesktop,
	faArrowUpRightFromSquare,
	faLink,
} from "@fortawesome/free-solid-svg-icons";
import MeetingService from "../../../../../../services/meeting.service";
import { useMeeting } from "../../../../../../context/MeetingContext";
import {
	Room,
	RoomEvent,
	Track,
} from "livekit-client";



const Overlay = styled.div`
	position: fixed;
	background: var(--color-background, #ffffff);
	z-index: 1000;
	display: flex;
	flex-direction: column;
	overflow: hidden;
	transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);

	${({ $minimized }) => $minimized ? `
		bottom: 24px;
		right: 24px;
		width: 320px;
		height: 240px;
		border-radius: 16px;
		box-shadow: 0 12px 40px rgba(0, 0, 0, 0.15);
		border: 1px solid var(--color-border, #e5e5e5);
	` : `
		inset: 0;
	`}
`;


const TopBar = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 0 24px;
	height: 80px;
	background: var(--color-background-secondary, #f7f7f7);
	border-bottom: 1px solid var(--color-border, #e5e5e5);
	flex-shrink: 0;
`;

const MeetingTitle = styled.div`
	display: flex;
	align-items: center;
	gap: 12px;
`;

const LiveBadge = styled.span`
	background: var(--color-primary, #c84b00);
	color: white;
	font-size: 10px;
	font-weight: 700;
	letter-spacing: 1px;
	padding: 3px 9px;
	border-radius: 20px;
	text-transform: uppercase;
`;

const TitleText = styled.p`
	color: var(--color-primary, #c84b00);
	font-size: 24px;
	font-weight: 700;
	margin: 0;
`;

const ParticipantCount = styled.div`
	display: flex;
	align-items: center;
	gap: 8px;
	color: #888;
	font-size: 14px;
`;


const MainArea = styled.div`
	flex: 1;
	display: flex;
	overflow: hidden;
`;


const ScreenShareLayout = styled.div`
	flex: 1;
	display: flex;
	flex-direction: column;
	overflow: hidden;
	background: var(--color-background, #ffffff);
`;

const ScreenShareMainTile = styled.div`
	flex: 1;
	background: #111111;
	position: relative;
	overflow: hidden;
	display: flex;
	align-items: center;
	justify-content: center;
	margin: 20px;
	border-radius: 16px;
	border: 1px solid var(--color-border, #e5e5e5);
	box-shadow: 0 4px 20px rgba(0,0,0,0.2);
`;

const ScreenShareRibbon = styled.div`
	height: 150px;
	display: flex;
	gap: 12px;
	padding: 0 20px 20px;
	overflow-x: auto;
	overflow-y: hidden;
	align-items: center;
	justify-content: flex-start;
	background: var(--color-background, #ffffff);
	flex-shrink: 0;
	&::-webkit-scrollbar {
		height: 6px;
	}
	&::-webkit-scrollbar-thumb {
		background: #ccc;
		border-radius: 3px;
	}
`;


const VideoGrid = styled.div`
	flex: 1;
	display: flex;
	flex-wrap: wrap;
	gap: 12px;
	padding: 20px;
	align-content: center;
	justify-content: center;
	overflow-y: nonhidden;
	background: var(--color-background, #ffffff);
`;

const VideoTile = styled.div`
	position: relative;
	background: var(--color-background-secondary, #f7f7f7);
	border: 1px solid var(--color-border, #e5e5e5);
	border-radius: 16px;
	overflow: hidden;
	aspect-ratio: 16/9;
	display: flex;
	align-items: center;
	justify-content: center;
	transition: border-color 0.2s, box-shadow 0.2s;
	flex: 1 1 300px;
	max-width: 800px;
	max-height: calc(100vh - 180px);
	&:first-child {
		border-color: var(--color-primary, #c84b00);
		box-shadow: 0 0 0 1px var(--color-primary, #c84b00);
	}
`;

const VideoElement = styled.video`
	width: 100%;
	height: 100%;
	object-fit: ${({ $objectFit }) => $objectFit || "cover"};
`;


const AvatarIcon = styled(FontAwesomeIcon)`
	font-size: 56px;
	color: #ccc;
`;

const TileLabel = styled.div`
	position: absolute;
	bottom: 10px;
	left: 12px;
	color: white;
	font-size: 12px;
	font-weight: 600;
	display: flex;
	align-items: center;
	gap: 5px;
	background: rgba(0, 0, 0, 0.45);
	padding: 3px 8px;
	border-radius: 20px;
	backdrop-filter: blur(4px);
`;

const MutedIcon = styled.div`
	position: absolute;
	top: 10px;
	right: 10px;
	color: #fff;
	font-size: 11px;
	background: rgba(220, 38, 38, 0.85);
	border-radius: 50%;
	width: 24px;
	height: 24px;
	display: grid;
	place-items: center;
`;


const ParticipantPanel = styled.div`
	width: 320px;
	background: var(--color-background-secondary, #f7f7f7);
	border-left: 1px solid var(--color-border, #e5e5e5);
	display: flex;
	flex-direction: column;
	overflow: hidden;
	flex-shrink: 0;
`;

const PanelHeader = styled.div`
	padding: 16px 20px 12px;
	color: #aaa;
	font-size: 11px;
	font-weight: 700;
	letter-spacing: 0.5px;
	text-transform: uppercase;
	border-bottom: 1px solid var(--color-border, #e5e5e5);
	display: flex;
	align-items: center;
	gap: 8px;
`;

const ParticipantList = styled.div`
	flex: 1;
	overflow-y: auto;
	padding: 8px 10px;
	background: var(--color-background, #ffffff);
	border-radius: 14px;
	margin: 10px;
	&::-webkit-scrollbar { width: 4px; }
	&::-webkit-scrollbar-thumb { background: #e0e0e0; border-radius: 4px; }
`;

const ParticipantItem = styled.div`
	display: flex;
	align-items: center;
	gap: 10px;
	padding: 10px 10px;
	border-radius: 8px;
	cursor: default;
	&:hover { background: var(--color-background-secondary, #f7f7f7); }
`;


const ParticipantAvatarIcon = styled(FontAwesomeIcon)`
	font-size: 26px;
	color: #bbb;
	flex-shrink: 0;
`;

const ParticipantName = styled.p`
	color: #111;
	font-size: 14px;
	flex: 1;
	margin: 0;
	overflow: hidden;
	text-overflow: ellipsis;
	white-space: nowrap;
	font-weight: 100;
`;

const YouTag = styled.span`
	font-size: 11px;
	color: var(--color-primary, #c84b00);
	font-weight: 600;
`;

const ParticipantMic = styled.span`
	color: ${({ $muted }) => $muted ? "#dc2626" : "#bbb"};
	font-size: 12px;
`;


const ControlsBar = styled.div`
	padding: 16px 24px;
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 12px;
	background: var(--color-background-secondary, #f7f7f7);
	border-top: 1px solid var(--color-border, #e5e5e5);
	flex-shrink: 0;
`;

const ControlBtn = styled.button`
	width: 50px;
	height: 50px;
	border-radius: 50%;
	border: 1px solid ${({ $active }) => $active === false ? "transparent" : "var(--color-border, #e5e5e5)"};
	cursor: pointer;
	display: grid;
	place-items: center;
	font-size: 17px;
	transition: background 0.15s, transform 0.1s;
	background: ${({ $active }) => $active === false ? "#f5e5e5" : "var(--color-background, #fff)"};
	color: ${({ $active }) => $active === false ? "#dc2626" : "#444"};
	&:hover {
		background: ${({ $active }) => $active === false ? "#fecaca" : "#f0f0f0"};
		transform: scale(1.05);
	}
	&:active { transform: scale(0.95); }
`;

const LeaveBtn = styled.button`
	width: 50px;
	height: 50px;
	border-radius: 50%;
	border: none;
	cursor: pointer;
	display: grid;
	place-items: center;
	font-size: 17px;
	background: #dc2626;
	color: white;
	transition: background 0.15s, transform 0.1s;
	&:hover { background: #b91c1c; transform: scale(1.05); }
	&:active { transform: scale(0.95); }
`;

const EndBtn = styled.button`
	height: 50px;
	border-radius: 25px;
	padding: 0 22px;
	border: none;
	cursor: pointer;
	display: flex;
	align-items: center;
	gap: 8px;
	font-size: 13px;
	font-weight: 600;
	background: #b91c1c;
	color: white;
	transition: background 0.15s, transform 0.1s;
	&:hover { background: #991b1b; transform: scale(1.02); }
	&:active { transform: scale(0.98); }
`;

const BtnLabel = styled.span`
	font-size: 11px;
	color: #999;
	margin-top: 4px;
	text-align: center;
`;

const BtnWithLabel = styled.div`
	display: flex;
	flex-direction: column;
	align-items: center;
	gap: 2px;
`;


const ConnectingOverlay = styled.div`
	position: absolute;
	inset: 0;
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	color: #555;
	gap: 16px;
	background: var(--color-background, #fff);
	z-index: 10;
`;

const spin = keyframes`
	to { transform: rotate(360deg); }
`;

const Spinner = styled.div`
	width: 40px;
	height: 40px;
	border: 3px solid #f0f0f0;
	border-top-color: var(--color-primary, #c84b00);
	border-radius: 50%;
	animation: ${spin} 0.8s linear infinite;
`;



const TabContainer = styled.div`
	display: flex;
	border-bottom: 1px solid var(--color-border, #e5e5e5);
	background: var(--color-background-secondary, #f7f7f7);
`;

const TabButton = styled.button`
	flex: 1;
	padding: 14px;
	border: none;
	background: transparent;
	font-size: 11px;
	font-weight: 700;
	color: ${({ $active }) => $active ? "var(--color-primary, #c84b00)" : "#888"};
	border-bottom: 2px solid ${({ $active }) => $active ? "var(--color-primary, #c84b00)" : "transparent"};
	cursor: pointer;
	text-transform: uppercase;
	letter-spacing: 0.5px;
	transition: color 0.15s, border-color 0.15s;
	display: flex;
	align-items: center;
	justify-content: center;
	&:hover {
		color: var(--color-primary, #c84b00);
	}
`;

const ChatArea = styled.div`
	display: flex;
	flex-direction: column;
	flex: 1;
	overflow: hidden;
	background: var(--color-background, #ffffff);
`;

const MessageList = styled.div`
	flex: 1;
	overflow-y: auto;
	padding: 12px;
	display: flex;
	flex-direction: column;
	gap: 10px;
	&::-webkit-scrollbar { width: 4px; }
	&::-webkit-scrollbar-thumb { background: #e0e0e0; border-radius: 4px; }
`;

const MessageBubble = styled.div`
	display: flex;
	flex-direction: column;
	max-width: 85%;
	padding: 8px 12px;
	border-radius: 12px;
	font-size: 13px;
	line-height: 1.4;
	align-self: ${({ $isMe }) => $isMe ? "flex-end" : "flex-start"};
	background: ${({ $isMe }) => $isMe ? "var(--color-primary, #c84b00)" : "var(--color-background-secondary, #f7f7f7)"};
	color: ${({ $isMe }) => $isMe ? "white" : "#222"};
	border: ${({ $isMe }) => $isMe ? "none" : "1px solid var(--color-border, #e5e5e5)"};
`;

const MessageMeta = styled.div`
	display: flex;
	justify-content: space-between;
	gap: 12px;
	font-size: 10px;
	margin-bottom: 3px;
	color: ${({ $isMe }) => $isMe ? "rgba(255, 255, 255, 0.7)" : "#888"};
	font-weight: 600;
`;

const ChatInputContainer = styled.div`
	padding: 10px;
	border-top: 1px solid var(--color-border, #e5e5e5);
	background: var(--color-background-secondary, #f7f7f7);
	display: flex;
	gap: 8px;
`;

const ChatInput = styled.input`
	flex: 1;
	padding: 8px 14px;
	border-radius: 20px;
	border: 1px solid var(--color-border, #e5e5e5);
	background: var(--color-background, #fff);
	font-size: 13px;
	outline: none;
	&:focus {
		border-color: var(--color-primary, #c84b00);
	}
`;

const SendBtn = styled.button`
	width: 32px;
	height: 32px;
	border-radius: 50%;
	border: none;
	background: var(--color-primary, #c84b00);
	color: white;
	display: grid;
	place-items: center;
	cursor: pointer;
	transition: opacity 0.15s;
	&:hover {
		opacity: 0.9;
	}
	&:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
`;

const MinimizedHeader = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 8px 12px;
	background: rgba(0, 0, 0, 0.05);
	font-size: 12px;
	font-weight: 600;
	color: #444;
	border-bottom: 1px solid var(--color-border, #e5e5e5);
	flex-shrink: 0;
`;

const MinimizedControls = styled.div`
	display: flex;
	justify-content: center;
	gap: 8px;
	padding: 8px;
	background: var(--color-background-secondary, #f7f7f7);
	border-top: 1px solid var(--color-border, #e5e5e5);
	flex-shrink: 0;
`;

const TinyControlBtn = styled.button`
	width: 32px;
	height: 32px;
	border-radius: 50%;
	border: 1px solid ${({ $active }) => $active === false ? "transparent" : "var(--color-border, #e5e5e5)"};
	cursor: pointer;
	display: grid;
	place-items: center;
	font-size: 12px;
	background: ${({ $active }) => $active === false ? "#f5e5e5" : "var(--color-background, #fff)"};
	color: ${({ $active }) => $active === false ? "#dc2626" : "#444"};
	transition: background 0.15s, transform 0.1s;
	&:hover {
		background: ${({ $active }) => $active === false ? "#fecaca" : "#f0f0f0"};
		transform: scale(1.05);
	}
	&:active { transform: scale(0.95); }
`;

function VideoTrackView({ track, objectFit = "cover" }) {
	const ref = useRef(null);
	useEffect(() => {
		if (ref.current && track) {
			track.attach(ref.current);
			return () => track.detach(ref.current);
		}
	}, [track]);
	return <VideoElement ref={ref} autoPlay muted playsInline $objectFit={objectFit} />;
}



function AudioTrackView({ track }) {
	const ref = useRef(null);
	useEffect(() => {
		if (ref.current && track) {
			track.attach(ref.current);
			return () => track.detach(ref.current);
		}
	}, [track]);
	return <audio ref={ref} autoPlay playsInline style={{ display: "none" }} />;
}



function getDisplayName(participant) {
	// LiveKit sets participant.name from the token's WithName() call
	return participant?.name || participant?.identity || "Participant";
}



export default function MeetingRoom({ token, meeting, isEducator, onLeave, onEnd }) {
	const [room, setRoom] = useState(null);
	const [connected, setConnected] = useState(false);
	const [connectionError, setConnectionError] = useState(null);
	const [participants, setParticipants] = useState([]);
	const [camOn, setCamOn] = useState(false);
	const [micOn, setMicOn] = useState(false);
	const [localVideoTrack, setLocalVideoTrack] = useState(null);
	const [remoteVideoTracks, setRemoteVideoTracks] = useState({});
	const [remoteAudioTracks, setRemoteAudioTracks] = useState({});
	const [remoteMicStatus, setRemoteMicStatus] = useState({});

	// screen sharing states
	const [remoteScreenShareTracks, setRemoteScreenShareTracks] = useState({});
	const [localScreenShareTrack, setLocalScreenShareTrack] = useState(null);
	const [screenShareOn, setScreenShareOn] = useState(false);

	// retrieve popoutMeeting from global context
	const { popoutMeeting } = useMeeting();

	const [activeTab, setActiveTab] = useState("participants"); // "participants" or "chat"
	const [minimized, setMinimized] = useState(false);
	const [chatMessages, setChatMessages] = useState([]);
	const [typedMessage, setTypedMessage] = useState("");
	const [sendingChat, setSendingChat] = useState(false);
	const chatEndRef = useRef(null);
	const meetingService = new MeetingService();

	const livekitUrl = import.meta.env.VITE_LIVEKIT_URL || "ws://127.0.0.1:7880";


	useEffect(() => {
		let mounted = true;
		const r = new Room({
			adaptiveStream: true,
			dynacast: true,
		});
		setRoom(r);

		const connect = async () => {
			await new Promise(resolve => setTimeout(resolve, 300));
			if (!mounted) return;

			try {
				await r.connect(livekitUrl, token);
				if (!mounted) { await r.disconnect(); return; }

				setConnected(true);
				refreshParticipants();
			} catch (err) {
				console.error("LiveKit connect error:", err);
				if (mounted) setConnectionError("Failed to connect to the LiveKit server. Please ensure it is running and try again.");
			}
		};

		const refreshParticipants = () => {
			setParticipants([r.localParticipant, ...Array.from(r.remoteParticipants.values())]);
		};

		const handleTrackSubscribed = (track, pub, participant) => {
			if (track.kind === Track.Kind.Video) {
				if (pub.source === Track.Source.ScreenShare) {
					setRemoteScreenShareTracks(prev => ({ ...prev, [participant.identity]: track }));
				} else {
					setRemoteVideoTracks(prev => ({ ...prev, [participant.identity]: track }));
				}
			} else if (track.kind === Track.Kind.Audio) {
				setRemoteAudioTracks(prev => ({ ...prev, [participant.identity]: track }));
			}
		};

		const handleTrackUnsubscribed = (track, pub, participant) => {
			if (track.kind === Track.Kind.Video) {
				if (pub.source === Track.Source.ScreenShare) {
					setRemoteScreenShareTracks(prev => {
						const next = { ...prev };
						delete next[participant.identity];
						return next;
					});
				} else {
					setRemoteVideoTracks(prev => {
						const next = { ...prev };
						delete next[participant.identity];
						return next;
					});
				}
			} else if (track.kind === Track.Kind.Audio) {
				setRemoteAudioTracks(prev => {
					const next = { ...prev };
					delete next[participant.identity];
					return next;
				});
			}
		};

		const handleMuted = (pub, participant) => {
			if (pub.kind === Track.Kind.Audio) {
				setRemoteMicStatus(prev => ({ ...prev, [participant.identity]: pub.isMuted }));
			}
		};

		const handleLocalTrackPublished = (pub) => {
			if (pub.kind === Track.Kind.Video) {
				if (pub.source === Track.Source.ScreenShare) {
					setLocalScreenShareTrack(pub.track);
				} else {
					setLocalVideoTrack(pub.track);
				}
			}
		};

		const handleLocalTrackUnpublished = (pub) => {
			if (pub.kind === Track.Kind.Video) {
				if (pub.source === Track.Source.ScreenShare) {
					setLocalScreenShareTrack(null);
				} else {
					setLocalVideoTrack(null);
				}
			}
		};

		const handleDataReceived = (payload, participant, kind) => {
			const decoder = new TextDecoder();
			try {
				const json = JSON.parse(decoder.decode(payload));
				if (json.type === "chat") {
					setChatMessages(prev => [...prev, {
						id: json.id || Math.random(),
						senderId: json.senderId,
						senderName: json.senderName,
						message: json.message,
						sentAt: json.sentAt
					}]);
				}
			} catch (err) {
				console.error("Error parsing chat payload:", err);
			}
		};

		r
			.on(RoomEvent.ParticipantConnected, refreshParticipants)
			.on(RoomEvent.ParticipantDisconnected, refreshParticipants)
			.on(RoomEvent.TrackSubscribed, handleTrackSubscribed)
			.on(RoomEvent.TrackUnsubscribed, handleTrackUnsubscribed)
			.on(RoomEvent.LocalTrackPublished, handleLocalTrackPublished)
			.on(RoomEvent.LocalTrackUnpublished, handleLocalTrackUnpublished)
			.on(RoomEvent.TrackMuted, handleMuted)
			.on(RoomEvent.TrackUnmuted, handleMuted)
			.on(RoomEvent.DataReceived, handleDataReceived)
			.on(RoomEvent.Disconnected, () => {
				if (mounted) {
					onLeave();
				}
			});

		connect();

		return () => {
			mounted = false;
			r.disconnect();
		};
	}, [livekitUrl, token]);

	// Fetch existing chat history
	useEffect(() => {
		if (connected && meeting?.id) {
			meetingService.getChatMessages(meeting.id)
				.then(setChatMessages)
				.catch(err => console.error("Error loading chat history:", err));
		}
	}, [connected, meeting?.id]);

	// Auto scroll chat list
	useEffect(() => {
		chatEndRef.current?.scrollIntoView({ behavior: "smooth" });
	}, [chatMessages]);

	// Tab leave handler on close
	useEffect(() => {
		const handleBeforeUnload = () => {
			if (room) room.disconnect();
		};
		window.addEventListener("beforeunload", handleBeforeUnload);
		return () => {
			window.removeEventListener("beforeunload", handleBeforeUnload);
		};
	}, [room]);

	// Monitor local screen share ended event (e.g. from browser stop sharing bar)
	useEffect(() => {
		if (localScreenShareTrack) {
			const handleEnded = () => {
				setLocalScreenShareTrack(null);
				setScreenShareOn(false);
			};
			const mediaTrack = localScreenShareTrack.mediaStreamTrack;
			if (mediaTrack) {
				mediaTrack.addEventListener("ended", handleEnded);
				return () => {
					mediaTrack.removeEventListener("ended", handleEnded);
				};
			}
		}
	}, [localScreenShareTrack]);


	const toggleCamera = async () => {
		if (!room?.localParticipant) return;
		const enabled = !camOn;
		try {
			await room.localParticipant.setCameraEnabled(enabled);
			setCamOn(enabled);
		} catch (err) {
			console.error("Error toggling camera:", err);
			alert("Failed to access camera. Please check your browser permissions.");
		}
	};

	const toggleMic = async () => {
		if (!room?.localParticipant) return;
		const enabled = !micOn;
		try {
			await room.localParticipant.setMicrophoneEnabled(enabled);
			setMicOn(enabled);
		} catch (err) {
			console.error("Error toggling mic:", err);
			alert("Failed to access microphone. Please check your browser permissions.");
		}
	};

	const handleLeave = async () => {
		if (room) await room.disconnect();
		onLeave();
	};

	const handleEnd = async () => {
		if (room) await room.disconnect();
		onEnd();
	};

	const toggleScreenShare = async () => {
		if (!room?.localParticipant) return;
		try {
			if (screenShareOn) {
				await room.localParticipant.setScreenShareEnabled(false);
				setLocalScreenShareTrack(null);
				setScreenShareOn(false);
			} else {
				const trackPub = await room.localParticipant.setScreenShareEnabled(true);
				setLocalScreenShareTrack(trackPub.track);
				setScreenShareOn(true);
			}
		} catch (err) {
			console.error("Error toggling screen share:", err);
			alert("Failed to share screen. Please make sure you have granted screen sharing permissions.");
		}
	};

	const handlePopout = () => {
		if (room) {
			room.disconnect();
		}
		popoutMeeting(token, meeting, isEducator);
	};

	const sendChat = async (e) => {
		if (e) e.preventDefault();
		if (!typedMessage.trim() || !room || sendingChat) return;

		const msgText = typedMessage.trim();
		setTypedMessage("");
		setSendingChat(true);

		try {
			const persistedMsg = await meetingService.sendChatMessage(meeting.id, msgText);

			const encoder = new TextEncoder();
			const data = encoder.encode(JSON.stringify({
				type: "chat",
				id: persistedMsg.id,
				senderId: persistedMsg.senderId,
				senderName: persistedMsg.senderName,
				message: persistedMsg.message,
				sentAt: persistedMsg.sentAt
			}));

			await room.localParticipant.publishData(data, { reliable: true });
			setChatMessages(prev => [...prev, persistedMsg]);
		} catch (err) {
			console.error("Error sending chat message:", err);
		} finally {
			setSendingChat(false);
		}
	};


	if (minimized) {
		return (
			<Overlay $minimized={true}>
				<MinimizedHeader>
					<span style={{ overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap", flex: 1, marginRight: 8 }}>
						{meeting?.name || "Meeting"}
					</span>
					<div style={{ display: "flex", gap: "6px" }}>
						<TinyControlBtn onClick={() => setMinimized(false)} title="Maximize">
							<FontAwesomeIcon icon={faExpand} />
						</TinyControlBtn>
						<TinyControlBtn onClick={handleLeave} style={{ background: "#dc2626", color: "white" }} title="Leave">
							<FontAwesomeIcon icon={faPhone} style={{ transform: "rotate(135deg)" }} />
						</TinyControlBtn>
					</div>
				</MinimizedHeader>

				<MainArea style={{ flex: 1, position: "relative" }}>
					<VideoGrid style={{ padding: "4px", gap: "4px" }}>
						<VideoTile style={{ flex: 1, height: "100%", width: "100%" }}>
							{localVideoTrack && camOn
								? <VideoTrackView track={localVideoTrack} />
								: <AvatarIcon icon={faCircleUser} style={{ fontSize: "28px" }} />
							}
							<TileLabel style={{ fontSize: "10px", padding: "2px 6px" }}>
								You
							</TileLabel>
							{!micOn && (
								<MutedIcon style={{ width: "16px", height: "16px", fontSize: "8px" }}>
									<FontAwesomeIcon icon={faMicrophoneSlash} />
								</MutedIcon>
							)}
						</VideoTile>
					</VideoGrid>
				</MainArea>

				<MinimizedControls>
					<TinyControlBtn $active={micOn} onClick={toggleMic} title={micOn ? "Mute" : "Unmute"}>
						<FontAwesomeIcon icon={micOn ? faMicrophone : faMicrophoneSlash} />
					</TinyControlBtn>
					<TinyControlBtn $active={camOn} onClick={toggleCamera} title={camOn ? "Stop Video" : "Start Video"}>
						<FontAwesomeIcon icon={camOn ? faVideo : faVideoSlash} />
					</TinyControlBtn>
				</MinimizedControls>

				{Object.values(remoteAudioTracks).map((track) => (
					<AudioTrackView key={track.sid} track={track} />
				))}
			</Overlay>
		);
	}

	const activeScreenShare = localScreenShareTrack
		? { identity: "local", track: localScreenShareTrack, name: "Your Screen" }
		: Object.keys(remoteScreenShareTracks).length > 0
			? {
				identity: Object.keys(remoteScreenShareTracks)[0],
				track: Object.values(remoteScreenShareTracks)[0],
				name: `${getDisplayName(participants.find(p => p.identity === Object.keys(remoteScreenShareTracks)[0]))}'s Screen`
			}
			: null;

	const isSomeoneElseSharing = activeScreenShare && activeScreenShare.identity !== "local";

	return (
		<Overlay>
			{!connected && !connectionError && (
				<ConnectingOverlay>
					<Spinner />
					<p style={{ margin: 0, fontSize: 14, color: "#888" }}>Connecting to room…</p>
				</ConnectingOverlay>
			)}

			{connectionError && (
				<ConnectingOverlay>
					<div style={{ color: "#dc2626", fontSize: 40, marginBottom: 16 }}>
						<FontAwesomeIcon icon={faVideoSlash} />
					</div>
					<p style={{ margin: 0, fontSize: 16, fontWeight: 600, color: "#333" }}>Connection Failed</p>
					<p style={{ margin: "8px 0 24px", fontSize: 14, color: "#666", textAlign: "center", maxWidth: 400 }}>{connectionError}</p>
					<button onClick={onLeave} style={{ border: "none", padding: "10px 24px", borderRadius: 8, background: "#dc2626", color: "white", textDecoration: "none", display: "inline-block", fontSize: 14, fontWeight: 600, cursor: "pointer" }}>
						Go Back
					</button>
				</ConnectingOverlay>
			)}

			<TopBar>
				<MeetingTitle>
					<LiveBadge>Live</LiveBadge>
					<TitleText>{meeting?.name || "Meeting"}</TitleText>
				</MeetingTitle>
				<div style={{ display: "flex", alignItems: "center", gap: 16 }}>
					<ParticipantCount>
						<FontAwesomeIcon icon={faUsers} />
						<span>{participants.length} {participants.length === 1 ? "participant" : "participants"}</span>
					</ParticipantCount>
				</div>
			</TopBar>

			<MainArea>
				{activeScreenShare ? (
					<ScreenShareLayout>
						<ScreenShareMainTile>
							<VideoTrackView track={activeScreenShare.track} objectFit="contain" />
							<TileLabel>{activeScreenShare.name}</TileLabel>
						</ScreenShareMainTile>
					</ScreenShareLayout>
				) : (
					<VideoGrid>
						<VideoTile key="local">
							{localVideoTrack && camOn
								? <VideoTrackView track={localVideoTrack} />
								: <AvatarIcon icon={faCircleUser} />
							}
							<TileLabel>
								{getDisplayName(room?.localParticipant)} (You)
							</TileLabel>
							{!micOn && (
								<MutedIcon><FontAwesomeIcon icon={faMicrophoneSlash} /></MutedIcon>
							)}
						</VideoTile>

						{participants.slice(1).map((p) => (
							<VideoTile key={p.identity}>
								{remoteVideoTracks[p.identity]
									? <VideoTrackView track={remoteVideoTracks[p.identity]} />
									: <AvatarIcon icon={faCircleUser} />
								}
								<TileLabel>{getDisplayName(p)}</TileLabel>
								{remoteMicStatus[p.identity] && (
									<MutedIcon><FontAwesomeIcon icon={faMicrophoneSlash} /></MutedIcon>
								)}
							</VideoTile>
						))}
					</VideoGrid>
				)}

				{Object.values(remoteAudioTracks).map((track) => (
					<AudioTrackView key={track.sid} track={track} />
				))}

				<ParticipantPanel>
					<TabContainer>
						<TabButton $active={activeTab === "participants"} onClick={() => setActiveTab("participants")}>
							<FontAwesomeIcon icon={faUsers} style={{ marginRight: 6 }} />
							Participants
						</TabButton>
						<TabButton $active={activeTab === "chat"} onClick={() => setActiveTab("chat")}>
							<FontAwesomeIcon icon={faComment} style={{ marginRight: 6 }} />
							Chat
						</TabButton>
					</TabContainer>

					{activeTab === "participants" ? (
						<ParticipantList style={{ flex: 1, margin: "10px 10px 10px" }}>
							{participants.map((p, i) => (
								<ParticipantItem key={p.identity || i}>
									<ParticipantAvatarIcon icon={faCircleUser} />
									<ParticipantName>
										{getDisplayName(p)}
									</ParticipantName>
									{i === 0 && <YouTag>You</YouTag>}
									<ParticipantMic $muted={i === 0 ? !micOn : remoteMicStatus[p.identity]}>
										<FontAwesomeIcon
											icon={
												(i === 0 ? !micOn : remoteMicStatus[p.identity])
													? faMicrophoneSlash
													: faMicrophone
											}
										/>
									</ParticipantMic>
								</ParticipantItem>
							))}
						</ParticipantList>
					) : (
						<ChatArea>
							<MessageList>
								{chatMessages.map((msg) => {
									const isMe = msg.senderId === room?.localParticipant?.identity;
									return (
										<MessageBubble key={msg.id} $isMe={isMe}>
											<MessageMeta $isMe={isMe}>
												<span>{isMe ? "You" : msg.senderName}</span>
												<span>{new Date(msg.sentAt).toLocaleTimeString(undefined, { hour: '2-digit', minute: '2-digit' })}</span>
											</MessageMeta>
											<div>{msg.message}</div>
										</MessageBubble>
									);
								})}
								<div ref={chatEndRef} />
							</MessageList>
							<form onSubmit={sendChat}>
								<ChatInputContainer>
									<ChatInput
										type="text"
										placeholder="Type a message..."
										value={typedMessage}
										onChange={(e) => setTypedMessage(e.target.value)}
										disabled={sendingChat}
									/>
									<SendBtn type="submit" disabled={sendingChat || !typedMessage.trim()}>
										<FontAwesomeIcon icon={faPaperPlane} style={{ fontSize: 12 }} />
									</SendBtn>
								</ChatInputContainer>
							</form>
						</ChatArea>
					)}
				</ParticipantPanel>
			</MainArea>

			<ControlsBar>
				<BtnWithLabel>
					<ControlBtn
						id="toggle-mic-btn"
						$active={micOn}
						onClick={toggleMic}
						title={micOn ? "Mute" : "Unmute"}
					>
						<FontAwesomeIcon icon={micOn ? faMicrophone : faMicrophoneSlash} />
					</ControlBtn>
					<BtnLabel>{micOn ? "Mute" : "Unmuted"}</BtnLabel>
				</BtnWithLabel>

				<BtnWithLabel>
					<ControlBtn
						id="toggle-cam-btn"
						$active={camOn}
						onClick={toggleCamera}
						title={camOn ? "Stop video" : "Start video"}
					>
						<FontAwesomeIcon icon={camOn ? faVideo : faVideoSlash} />
					</ControlBtn>
					<BtnLabel>{camOn ? "Stop video" : "Start video"}</BtnLabel>
				</BtnWithLabel>

				<BtnWithLabel>
					<ControlBtn
						id="toggle-screen-btn"
						$active={screenShareOn}
						onClick={toggleScreenShare}
						disabled={isSomeoneElseSharing}
						style={isSomeoneElseSharing ? { opacity: 0.5, cursor: "not-allowed" } : {}}
						title={
							isSomeoneElseSharing
								? "Someone else is sharing their screen"
								: screenShareOn
									? "Stop Sharing"
									: "Share Screen"
						}
					>
						<FontAwesomeIcon icon={faDesktop} />
					</ControlBtn>
					<BtnLabel>{screenShareOn ? "Sharing" : "Share screen"}</BtnLabel>
				</BtnWithLabel>

				<BtnWithLabel>
					<ControlBtn
						onClick={() => {
							const origin = window.location.origin;
							const link = `${origin}/staff/meetings?joinId=${meeting.id}`;
							navigator.clipboard.writeText(link);
							alert("Meeting join link copied to clipboard!");
						}}
						title="Copy join link"
					>
						<FontAwesomeIcon icon={faLink} />
					</ControlBtn>
					<BtnLabel>Copy Link</BtnLabel>
				</BtnWithLabel>

				<BtnWithLabel>
					<LeaveBtn
						id="leave-meeting-btn"
						onClick={handleLeave}
						title="Leave meeting"
					>
						<FontAwesomeIcon icon={faPhone} style={{ transform: "rotate(135deg)" }} />
					</LeaveBtn>
					<BtnLabel>Leave</BtnLabel>
				</BtnWithLabel>

				{isEducator && (
					<BtnWithLabel>
						<EndBtn
							id="end-meeting-btn"
							onClick={handleEnd}
							title="End meeting for everyone"
						>
							<FontAwesomeIcon icon={faPhone} style={{ transform: "rotate(135deg)" }} />
							End for All
						</EndBtn>
						<BtnLabel>Ends for everyone</BtnLabel>
					</BtnWithLabel>
				)}
			</ControlsBar>
		</Overlay>
	);
}
