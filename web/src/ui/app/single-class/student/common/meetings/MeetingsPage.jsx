// Student meetings page – same as staff but isEducator=false
import MeetingsPage from "../../../staff/meetings/MeetingsPage";

export default function StudentMeetingsPage() {
	return <MeetingsPage isEducator={false} />;
}
