import Sidebar from '../../../../../common/sidebar/Sidebar';
import { Navigate, Outlet } from 'react-router-dom';
import styled from 'styled-components';
import UserContext from '../../../../../../context/UserContext';
import { faGear, faPeopleGroup, faShield, faChalkboard } from '@fortawesome/free-solid-svg-icons';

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
		route: "/staff/classes",
		label: "Classes",
		icon: faChalkboard,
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

export default function OrganizationStaffLayout() {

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
