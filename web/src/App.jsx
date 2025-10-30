import { useEffect, useState } from "react";
import { createBrowserRouter, Navigate, RouterProvider } from "react-router-dom";
import { decodeToken } from "./util/token.util";

import Announcements from "./ui/app/single-class/staff/announcements/AnnouncementsPage";
import Quizzes from "./ui/app/single-class/staff/quizzes/QuizzesPage";
import GradeSheets from "./ui/app/single-class/staff/grade-sheets/GradeSheetsPage";
import Assignments from "./ui/app/single-class/staff/assignments/AssignmentsPage";
import Students from "./ui/app/single-class/staff/students/Students";
<<<<<<< HEAD
import Settings from "./ui/app/single-class/staff/settings/SettingsPage";
import Notfound from "./ui/app/single-class/staff/notfound/NotfoundPage";
import UserContext from "./context/UserContext";
import StaffLayout from "./ui/app/single-class/staff/common/layout/StaffLayout";
import Signup from "./ui/onboarding/auth/Signup";
import OnboardingFlow from "./ui/onboarding/flow/OnboardingFlow";
import Login from "./ui/onboarding/auth/Login";



=======
import Settings from "./ui/app/single-class/staff/settings/Settings";
import Notfound from "./ui/app/single-class/staff/notfound/Notfound";
import ChooseTenant from "./ui/app/single-class/staff/singleclass/ChooseTenant";
>>>>>>> 704e214 (Change name of function from ChoosePlan to ChooseTenant)
export default function App() {

	const [ loading, setLoading ] = useState(true);
	const [ user, setUser ] = useState(null);

	useEffect(() => {

		// TODO: Refresh token on app startup.
		const token = localStorage.getItem("access_token");
		if(token) setUser(decodeToken(token));
		setLoading(false);

	}, []);

	const router = createBrowserRouter([
		{
			path: "/",
			element: user ? (user.type === "STUDENT" ? <Navigate to="/student/" /> : (Object.keys(user.tenant).length === 0 ? <Navigate to="/onboarding/" /> : <Navigate to="/staff/announcements" />)) : <Navigate to="/auth/login" />
		},
		{
			path: "/staff",
			element: <StaffLayout />,
			children: [
				{
					index: true,
					element: <Navigate to="/staff/announcements" />
				},
				{
					path: "announcements",
					element: <Announcements />,
				},
				{
					path: "quizzes",
					element: <Quizzes />,
				},
				{
					path: "gradesheets",
					element: <GradeSheets />,
				},
				{
					path: "assignments",
					element: <Assignments />,
				},
				{
					path: "students",
					element: <Students />,
				},
				{
					path: "settings",
					element: <Settings />,
				},
				{
					path: "*",
					element: <Notfound />,
				},
			],
		},
		{
			path: "/auth",
			children: [
				{
					index: true,
					element: user ? <Navigate to="/" /> : <Navigate to="/auth/login" />
				},
				{
					path: "/auth/login",
					element: user ? <Navigate to="/" /> : <Login/>
				},
				{
					path: "/auth/signup",
					element: user ? <Navigate to="/" /> : <Signup />
				},
			]
		},
		{
			path: "/onboarding",
			element: <OnboardingFlow />
		}
	]);

	if(loading) {
		return (
			<h1>Loading.</h1>
		)
	}

	return (
<<<<<<< HEAD
		<UserContext.Provider value={{ user, setUser }}>
			<RouterProvider router={router} />
		</UserContext.Provider>

=======
		// <RouterProvider router={router} />
		<ChooseTenant />
>>>>>>> 704e214 (Change name of function from ChoosePlan to ChooseTenant)
	);
}