import React from "react";
import Sidebar from "../sidebar/Sidebar";
import { Navigate, Outlet } from "react-router-dom";
import styled from "styled-components";
import UserContext from "../../../../../../context/UserContext";

export const StudentPages = styled("div")`
	width: calc(100% - 350px);
	height: 100vh;
	position: fixed;
	right: 0;
	top: 0;
	overflow-y: scroll;
`;
export default function StaffLayout() {
	return (
		<>
			<UserContext.Consumer>
				{({ user }) =>
					user ? (
						user.type != "STAFF" ? (
							<Navigate to="/student/" />
						) : (
							user.tenant == {} && <Navigate to="/onboarding/" />
						)
					) : (
						<Navigate to="/auth/login" />
					)
				}
			</UserContext.Consumer>
			<Sidebar />
			<StudentPages>
				<Outlet></Outlet>
			</StudentPages>
		</>
	);
}
