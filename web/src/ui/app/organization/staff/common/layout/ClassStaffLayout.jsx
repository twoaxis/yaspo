import Sidebar from '../../../../../common/sidebar/Sidebar';
import { Navigate, Outlet, useParams } from 'react-router-dom';
import styled from 'styled-components';
import UserContext from '../../../../../../context/UserContext';
import { faBars, faFile, faGear, faMessage, faSquareCheck, faVideo } from '@fortawesome/free-solid-svg-icons';
import { useEffect } from 'react';

const AdminPages = styled("div")`
	width: calc(100% - 350px);
	height: 100vh;
	position: fixed;
	right: 0;
	top: 0;
	overflow-y: scroll;
`

function filterNav(items, permissions) {
	permissions = permissions || [];
	return items.filter(item => {
		if (!item.permissions) return true;
		return item.permissions.some(p =>
			permissions.includes(p)
		);
	});
}

export default function ClassStaffLayout() {
	const { classId } = useParams();

	useEffect(() => {
		if (classId) {
			localStorage.setItem('selectedClass', classId);
		}
	}, [classId]);

	const navItems = [
		{
			route: `/staff/classes/${classId}/announcements`,
			label: "Announcements",
			icon: faMessage,
			permissions: ["EDUCATOR"]
		},
		{
			route: `/staff/classes/${classId}/meetings`,
			label: "Meetings",
			icon: faVideo,
		},
		{
			route: `/staff/classes/${classId}/quizzes`,
			label: "Quizzes",
			icon: faBars,
			permissions: ["EDUCATOR"]
		},
		{
			route: `/staff/classes/${classId}/gradesheets`,
			label: "Grade Sheet",
			icon: faFile,
			permissions: ["EDUCATOR"]
		},
		{
			route: `/staff/classes/${classId}/assignments`,
			label: "Assignments",
			icon: faSquareCheck,
			permissions: ["EDUCATOR"]
		},
		{
			route: `/staff/classes/${classId}/settings`,
			label: "Settings",
			icon: faGear,
			permissions: ["MANAGE_CLASSES"]
		}
	];

	return (
		<>
			<UserContext.Consumer>
				{({ user }) =>
					<Sidebar
						tenant={user?.tenant?.name}
						name={user?.name}
						routes={filterNav(navItems, user?.permissions)}
						type="STAFF"
						showBackButton={true}
						backRoute="/staff/classes"
					/>
				}
			</UserContext.Consumer>

			<AdminPages>
				<Outlet></Outlet>
			</AdminPages>
		</>
	)
}
