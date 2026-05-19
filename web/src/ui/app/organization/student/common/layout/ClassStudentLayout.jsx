import Sidebar from "../../../../../common/sidebar/Sidebar";
import { Outlet, useParams } from "react-router-dom";
import styled from "styled-components";
import UserContext from "../../../../../../context/UserContext";
import { faBars, faFile, faMessage, faSquareCheck, faVideo } from "@fortawesome/free-solid-svg-icons";
import { useEffect } from "react";

const StudentPages = styled("div")`
	width: calc(100% - 350px);
	height: 100vh;
	position: fixed;
	right: 0;
	top: 0;
	overflow-y: scroll;
`;

export default function ClassStudentLayout() {
	const { classId } = useParams();

	useEffect(() => {
		if (classId) {
			localStorage.setItem('selectedClass', classId);
		}
	}, [classId]);

	const navItems = [
		{
			route: `/student/classes/${classId}/announcements`,
			label: "Announcements",
			icon: faMessage,
		},
		{
			route: `/student/classes/${classId}/meetings`,
			label: "Meetings",
			icon: faVideo,
		},
		{
			route: `/student/classes/${classId}/quizzes`,
			label: "Quizzes",
			icon: faBars,
		},
		{
			route: `/student/classes/${classId}/grades`,
			label: "Grades",
			icon: faFile,
		},
		{
			route: `/student/classes/${classId}/assignments`,
			label: "Assignments",
			icon: faSquareCheck,
		},
	];

	return (
		<>
			<UserContext.Consumer>
				{({ user }) =>
					<Sidebar
						tenant={user?.tenant?.name}
						name={user?.name}
						routes={navItems}
						type="STUDENT"
						showBackButton={true}
						backRoute="/student/classes"
					/>
				}
			</UserContext.Consumer>
			<StudentPages>
				<Outlet></Outlet>
			</StudentPages>
		</>
	);
}
