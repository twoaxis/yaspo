import Sidebar from "../../../../../common/sidebar/Sidebar";
import { Outlet } from "react-router-dom";
import styled from "styled-components";
import UserContext from "../../../../../../context/UserContext";
import { faChalkboard } from "@fortawesome/free-solid-svg-icons";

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
		route: "/student/classes",
		label: "Classes",
		icon: faChalkboard,
	},
];

export default function OrganizationStudentLayout() {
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
