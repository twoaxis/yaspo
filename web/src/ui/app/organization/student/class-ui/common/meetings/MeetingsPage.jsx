// Student org meetings page – delegates to org staff page with isEducator=false
import OrgMeetingsPage from "../../../../staff/class-ui/meetings/MeetingsPage";

export default function OrgStudentMeetingsPage() {
	return <OrgMeetingsPage isEducator={false} />;
}
