import { useEffect, useState } from "react";
import MeetingRoom from "./MeetingRoom";

export default function PopoutMeetingRoom() {
	const [params, setParams] = useState(null);

	useEffect(() => {
		const searchParams = new URLSearchParams(window.location.search);
		const token = searchParams.get("token");
		const meetingId = searchParams.get("meetingId");
		const meetingName = searchParams.get("meetingName");
		const isEducator = searchParams.get("isEducator") === "true";

		if (token && meetingId) {
			setParams({
				token,
				meeting: { id: meetingId, name: meetingName || "Meeting" },
				isEducator,
			});
		}

		const handleUnload = () => {
			localStorage.removeItem("activeMeetingId");
			localStorage.removeItem("activeMeetingName");
			localStorage.removeItem("activeMeetingToken");
			localStorage.removeItem("activeMeetingIsEducator");
		};
		window.addEventListener("unload", handleUnload);
		return () => {
			window.removeEventListener("unload", handleUnload);
		};
	}, []);

	if (!params) {
		return (
			<div style={{ display: "grid", placeItems: "center", height: "100vh", fontFamily: "sans-serif", color: "#888" }}>
				Loading popout meeting…
			</div>
		);
	}

	return (
		<div style={{ width: "100vw", height: "100vh", overflow: "hidden", margin: 0, padding: 0 }}>
			<MeetingRoom
				token={params.token}
				meeting={params.meeting}
				isEducator={params.isEducator}
				onLeave={async () => {
					try {
						const classId = new URLSearchParams(window.location.search).get("classId");
						const url = classId 
							? `https://localhost:7215/api/classes/${classId}/meetings/${params.meeting.id}/leave`
							: `https://localhost:7215/api/meetings/${params.meeting.id}/leave`;
						
						await fetch(url, {
							method: "POST",
							headers: {
								"Authorization": `Bearer ${localStorage.getItem("token") || ""}`
							}
						});
					} catch (err) {
						console.error("Error leaving meeting from popout:", err);
					}
					localStorage.removeItem("activeMeetingId");
					localStorage.removeItem("activeMeetingName");
					localStorage.removeItem("activeMeetingToken");
					localStorage.removeItem("activeMeetingIsEducator");
					window.close();
				}}
				onEnd={async () => {
					try {
						const classId = new URLSearchParams(window.location.search).get("classId");
						const url = classId 
							? `https://localhost:7215/api/classes/${classId}/meetings/${params.meeting.id}/end`
							: `https://localhost:7215/api/meetings/${params.meeting.id}/end`;
						
						await fetch(url, {
							method: "POST",
							headers: {
								"Authorization": `Bearer ${localStorage.getItem("token") || ""}`
							}
						});
					} catch (err) {
						console.error("Error ending meeting from popout:", err);
					}
					localStorage.removeItem("activeMeetingId");
					localStorage.removeItem("activeMeetingName");
					localStorage.removeItem("activeMeetingToken");
					localStorage.removeItem("activeMeetingIsEducator");
					window.close();
				}}
			/>
		</div>
	);
}
