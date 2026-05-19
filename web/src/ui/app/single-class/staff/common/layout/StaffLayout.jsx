import Sidebar from '../../../../../common/sidebar/Sidebar';
import { Navigate, Outlet } from 'react-router-dom';
import styled from 'styled-components';
import UserContext from '../../../../../../context/UserContext';
import { faBars, faFile, faGear, faMessage, faPeopleGroup, faShield, faSquareCheck, faVideo } from '@fortawesome/free-solid-svg-icons';
import { useEffect } from 'react';

const AdminPages = styled("div")`
	width: calc(100% - 350px);
	height: 100vh;
	position: fixed;
	right: 0;
	top: 0;
	overflow-y: scroll;
`


const navItems = [
	{
		route: "/staff/announcements",
		label: "Announcements",
		icon: faMessage,
		permissions: ["EDUCATOR"]
	},
	{
		route: "/staff/meetings",
		label: "Meetings",
		icon: faVideo,
	},
	{
		route: "/staff/quizzes",
		label: "Quizzes",
		icon: faBars,
		permissions: ["EDUCATOR"]
	},
	{
		route: "/staff/gradesheets",
		label: "Grade Sheet",
		icon: faFile,
		permissions: ["EDUCATOR"]
	},
	{
		route: "/staff/assignments",
		label: "Assignments",
		icon: faSquareCheck,
		permissions: ["EDUCATOR"]
	},
	{
		route: "/staff/students",
		label: "Students",
		icon: faPeopleGroup,
	},
	{
		route: "/staff/staff",
		label: "Staff",
		icon: faShield,
	},
	{
		route: "/staff/settings",
		label: "Settings",
		icon: faGear,
		permissions: ["MANAGE_TENANT", "MANAGE_BILLING"]
	}
];

function filterNav(items, permissions) {
	permissions = permissions || [];
	return items.filter(item => {
		if (!item.permissions) return true;
		return item.permissions.some(p =>
			permissions.includes(p)
		);
	});
}

export default function StaffLayout() {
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
						routes={filterNav(navItems, user?.permissions)}
						type="STAFF"
					/>
				}
			</UserContext.Consumer>

			<AdminPages>
				<Outlet></Outlet>
			</AdminPages>
		</>
	)
}
