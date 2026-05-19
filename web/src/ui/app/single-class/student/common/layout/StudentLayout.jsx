import Sidebar from "../../../../../common/sidebar/Sidebar";
import { Outlet } from "react-router-dom";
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

const navItems = [
	{
		route: "/student/announcements",
		label: "Announcements",
		icon: faMessage,
	},
	{
		route: "/student/meetings",
		label: "Meetings",
		icon: faVideo,
	},
	{
		route: "/student/quizzes",
		label: "Quizzes",
		icon: faBars,
	},
	{
		route: "/student/grades",
		label: "Grades",
		icon: faFile,
	},
	{
		route: "/student/assignments",
		label: "Assignments",
		icon: faSquareCheck,
	},
];

export default function StudentLayout() {
	useEffect(() => {
		localStorage.setItem('selectedClass', 'single');
	}, []);

	return (
		<>
			<UserContext.Consumer>
				{({ user }) =>
					<Sidebar
						tenant={user?.tenant?.name}
						name={user?.name}
						routes={navItems}
						type="STUDENT"
					/>
				}
			</UserContext.Consumer>
			<StudentPages>
				<Outlet></Outlet>
			</StudentPages>
		</>
	);
}
