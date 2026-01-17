import { useEffect, useRef, useState } from "react";
import { createBrowserRouter, Navigate, RouterProvider } from "react-router-dom";
import { decodeToken } from "./util/token.util";
import Announcements from "./ui/app/single-class/staff/announcements/AnnouncementsPage";
import Quizzes from "./ui/app/single-class/staff/quizzes/QuizzesPage";
import GradeSheets from "./ui/app/single-class/staff/grade-sheets/GradeSheetsPage";
import Assignments from "./ui/app/single-class/staff/assignments/AssignmentsPage";
import StudentsPage from "./ui/app/single-class/staff/students/StudentsPage";
import Settings from "./ui/app/single-class/staff/settings/SettingsPage";
import Notfound from "./ui/app/single-class/staff/notfound/NotfoundPage";
import UserContext from "./context/UserContext";
import StaffLayout from "./ui/app/single-class/staff/common/layout/StaffLayout";
import Signup from "./ui/onboarding/auth/Signup";
import OnboardingFlow from "./ui/onboarding/flow/OnboardingFlow";
import Login from "./ui/onboarding/auth/Login";
import StudentContext from "./context/StudentContext";
import { onLogout } from "./util/auth.util";
import AuthService from "./services/auth.service";


export default function App() {

	const authService = new AuthService();

	const hasFetched = useRef(false);

	const [ loading, setLoading ] = useState(true);
	const [user, setUser] = useState(null);
	const [pupil, setpupil] = useState([]);

	useEffect(() => {

		onLogout(() => {
			setUser(null);
		});

		if(localStorage.getItem("refresh_token")) {
			if(hasFetched.current) return;
			hasFetched.current = true;

			(async () => {
				const token = await authService.forceRefresh();

				setUser(decodeToken(token));
				setLoading(false);

			})();
		} else {
			setLoading(false);
		}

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
					element: <StudentsPage />,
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
    <UserContext.Provider value={{ user, setUser }}>
      <StudentContext.Provider value={{ pupil, setpupil }}>
        <RouterProvider router={router} />
      </StudentContext.Provider>
    </UserContext.Provider>
  );
}