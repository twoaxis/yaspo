import { createContext, useContext } from "react";
import MeetingService from "../services/meeting.service";
import { getDefaultClassId } from "../util/class.util";

const meetingService = new MeetingService();
const MeetingContext = createContext();

let meetingWindowRef = null;

export function MeetingProvider({ children }) {
	const startOrJoin = (token, meeting, isEducator, onEndCallback) => {
		const activeMeetingId = localStorage.getItem("activeMeetingId");
		if (activeMeetingId) {
			alert("You are already in an active meeting session. Please leave or close your current meeting before starting or joining a new one.");
			if (meetingWindowRef && !meetingWindowRef.closed) {
				meetingWindowRef.focus();
			}
			return;
		}

		localStorage.setItem("activeMeetingId", meeting.id);
		localStorage.setItem("activeMeetingName", meeting.name);
		localStorage.setItem("activeMeetingToken", token);
		localStorage.setItem("activeMeetingIsEducator", isEducator ? "true" : "false");

		const classId = getDefaultClassId();
		const url = `/meetings/popout?token=${encodeURIComponent(token)}&meetingId=${meeting.id}&meetingName=${encodeURIComponent(meeting.name)}&isEducator=${isEducator}&classId=${classId}`;
		
		meetingWindowRef = window.open(url, "MeetingRoomPopout", "width=1280,height=800,resizable=yes,scrollbars=no,status=no");
	};

	const leaveMeeting = async () => {
		const activeMeetingId = localStorage.getItem("activeMeetingId");
		if (activeMeetingId) {
			try {
				const classId = getDefaultClassId();
				await meetingService.leaveMeeting(activeMeetingId, classId);
			} catch (err) {
				console.error("Error calling leaveMeeting endpoint:", err);
			}
		}
		localStorage.removeItem("activeMeetingId");
		localStorage.removeItem("activeMeetingName");
		localStorage.removeItem("activeMeetingToken");
		localStorage.removeItem("activeMeetingIsEducator");
	};

	return (
		<MeetingContext.Provider value={{ startOrJoin, leaveMeeting }}>
			{children}
		</MeetingContext.Provider>
	);
}

export function useMeeting() {
	return useContext(MeetingContext);
}
export default MeetingContext;
