import { useEffect, useRef, useState, useMemo } from "react";
import styled, { keyframes } from "styled-components";
import {
	createBrowserRouter,
	Navigate,
	Outlet,
	RouterProvider,
} from "react-router-dom";
import PageViewTracker from "./lib/PageViewTracker";
import { decodeToken } from "./util/token.util";
import OrgAnnouncements from "./ui/app/organization/staff/class-ui/announcements/AnnouncementsPage";
import OrgQuizzes from "./ui/app/organization/staff/class-ui/quizzes/QuizzesPage";
import OrgGradeSheets from "./ui/app/organization/staff/class-ui/grade-sheets/GradeSheetsPage";
import OrgAssignmentsLayout from "./ui/app/organization/staff/class-ui/assignments/AssignmentsLayout";
import OrgAssignmentsDisplay from "./ui/app/organization/staff/class-ui/assignments/AssignmentsDisplay";
import OrgCreateNewAssignment from "./ui/app/organization/staff/class-ui/assignments/CreateNewAssignment";
import OrgAssignmentDetails from "./ui/app/organization/staff/class-ui/assignments/AssignmentDetails";
import OrgFinishAssignment from "./ui/app/organization/staff/class-ui/assignments/FinishAssignment";
import OrgStudentsPage from "./ui/app/organization/staff/class-ui/students/StudentsPage";
import OrgClassSettings from "./ui/app/organization/staff/class-ui/settings/SettingsPage";
import NotFoundPage from "./ui/common/pages/notfound/NotFoundPage";
import UserContext from "./context/UserContext";

import OrganizationStaffLayout from "./ui/app/organization/staff/common/layout/OrganizationStaffLayout";
import ClassStaffLayout from "./ui/app/organization/staff/common/layout/ClassStaffLayout";
import OrganizationStudentLayout from "./ui/app/organization/student/common/layout/OrganizationStudentLayout";
import ClassStudentLayout from "./ui/app/organization/student/common/layout/ClassStudentLayout";
import ClassesPage from "./ui/app/organization/staff/class-ui/classes/ClassesPage";
import StudentClassesPage from "./ui/app/organization/student/class-ui/classes/StudentClassesPage";

import Login from "./ui/onboarding/auth/Login";
import ForgotPassword from "./ui/onboarding/auth/ForgotPassword";
import StudentContext from "./context/StudentContext";
import { onLogout } from "./util/auth.util";
import AuthService from "./services/auth.service";
import OrgAnnouncementStudent from "./ui/app/organization/student/class-ui/common/announcements/AnnouncementsPage";
import OrgStaffPage from "./ui/app/organization/staff/class-ui/staff/StaffPage";
import OrgStudentGradesPage from "./ui/app/organization/staff/class-ui/grade-sheets/StudentGradesPage";
import ProfilePage from "./ui/common/pages/profile/ProfilePage";
import OrgGradesPage from "./ui/app/organization/student/class-ui/common/grades/GradesPage";
import OrgStudentQuizzesPage from "./ui/app/organization/student/class-ui/common/quizzes/StudentQuizzesPage";
import OrgQuizSessionPage from "./ui/app/organization/student/class-ui/common/quizzes/QuizSessionPage";
import OrgQuizResultPage from "./ui/app/organization/student/class-ui/common/quizzes/QuizResultPage";
import OrgCreateQuizPage from "./ui/app/organization/staff/class-ui/quizzes/CreateQuizPage";
import OrgQuizDetailsPage from "./ui/app/organization/staff/class-ui/quizzes/QuizDetailsPage";
import OrgEditQuizPage from "./ui/app/organization/staff/class-ui/quizzes/EditQuizPage";
import OrgQuizSubmissionsPage from "./ui/app/organization/staff/class-ui/quizzes/QuizSubmissionsPage";
import OrgQuizQuestionsViewPage from "./ui/app/organization/staff/class-ui/quizzes/QuizQuestionsViewPage";
import RequirePermission from "./ui/common/auth/RequirePermission";
import OrganizationStaffIndex from "./ui/app/organization/staff/common/OrganizationStaffIndex";
import OrgAssignmentsPage from "./ui/app/organization/student/class-ui/common/assignments/AssignmentsPage";
import OrgAssignmentDetailsPage from "./ui/app/organization/student/class-ui/common/assignments/AssignmentDetailsPage";
import OrgAssignmentSubmissions from "./ui/app/organization/staff/class-ui/assignments/AssignmentSubmissions";
import OrgStaffMeetingsPage from "./ui/app/organization/staff/class-ui/meetings/MeetingsPage";
import OrgStudentMeetingsPage from "./ui/app/organization/student/class-ui/common/meetings/MeetingsPage";
import { MeetingProvider } from "./context/MeetingContext";

const spin = keyframes`
	0% { transform: rotate(0deg); }
	100% { transform: rotate(360deg); }
`;

const LoadingContainer = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	height: 100vh;
	width: 100vw;
	position: fixed;
	top: 0;
	left: 0;
	background-color: var(--color-background, #ffffff);
	z-index: 9999;
`;

const Spinner = styled.div`
	width: 60px;
	height: 60px;
	border: 6px solid rgba(167, 34, 34, 0.2);
	border-top: 6px solid var(--color-primary, #a72222);
	border-radius: 50%;
	animation: ${spin} 1s linear infinite;
`;

export default function App() {

	const Redirect = () => {
		if (!user) return "/auth/login";
		if (user.type === "STUDENT") {
			return "/student/classes";
		}
		return "/staff/classes";
	};


	const authService = new AuthService();

	const hasFetched = useRef(false);

	const [loading, setLoading] = useState(true);
	const [user, setUser] = useState(null);
	const [students, setStudents] = useState([]);

	useEffect(() => {
		onLogout(() => {
			setUser(null);
		});

		if (localStorage.getItem("refresh_token")) {
			if (hasFetched.current) return;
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

	const RootLayout = () => <><PageViewTracker /><Outlet /></>;

	const router = useMemo(() => createBrowserRouter([
		{
			element: <RootLayout />,
			children: [
				{
					path: "/",
					element: <Navigate to={Redirect()} />,
				},
				{
					path: "/meetings/popout",
					element: <PopoutMeetingRoom />
				},
				{
					path: "/staff",
					element:
						user && user.type === "STAFF" ? (
							Object.keys(user.tenant).length === 0 ? <Navigate to="/onboarding/" /> : (
								user.tenant.type === "ORGANIZATION" ? <Outlet /> : <StaffLayout />
							)
						) : (
							<Navigate to="/auth/login" />
						),
					children: [
						{
							element: <OrganizationStaffLayout />,
							children: [
								{
									index: true,
									element: <OrganizationStaffIndex />,
								},
								{
									path: "classes",
									element: <ClassesPage />
								},
								{
									path: "students",
									element: <OrgStudentsPage />,
								},
								{
									path: "staff",
									element: <OrgStaffPage />,
								},
								{
									path: "settings",
									element: <RequirePermission permissions={["MANAGE_TENANT", "MANAGE_BILLING"]}><Settings /></RequirePermission>,
								},
								{
									path: "profile",
									element: <ProfilePage />,
								},
							]
						},
						{
							path: "classes/:classId",
							element: <ClassStaffLayout />,
							children: [
								{
									index: true,
									element: <Navigate to="announcements" replace />
								},
								{
									path: "announcements",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgAnnouncements /></RequirePermission>,
								},
								{
									path: "quizzes",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgQuizzes /></RequirePermission>,
								},
								{
									path: "quizzes/create",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgCreateQuizPage /></RequirePermission>,
								},
								{
									path: "quizzes/:id",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgQuizDetailsPage /></RequirePermission>,
								},
								{
									path: "quizzes/:id/edit",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgEditQuizPage /></RequirePermission>,
								},
								{
									path: "quizzes/:id/submissions",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgQuizSubmissionsPage /></RequirePermission>,
								},
								{
									path: "quizzes/:id/questions",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgQuizQuestionsViewPage /></RequirePermission>,
								},
								{
									path: "gradesheets",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgGradeSheets /></RequirePermission>,
								},
								{
									path: "gradesheets/:id",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgStudentGradesPage /></RequirePermission>,
								},
								{
									path: "assignments",
									element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><OrgAssignmentsLayout /></RequirePermission>,
									children: [
										{
											index: true,
											element: <OrgAssignmentsDisplay />,
										},
										{
											path: "new",
											element: <OrgCreateNewAssignment />,
										},
										{
											path: ":id",
											element: <OrgAssignmentDetails />,
										},
										{
											path: ":id/edit",
											element: <OrgCreateNewAssignment mode="update" />,
										},
										{
											path: ":id/finish",
											element: <OrgFinishAssignment />,
										},
										{
											path: ":id/submissions",
											element: <OrgAssignmentSubmissions />,
										},
									],
								},
								{
									path: "meetings",
									element: <OrgStaffMeetingsPage isEducator={true} />,
								},
								{
									path: "settings",
									element: <RequirePermission permissions={["MANAGE_CLASSES"]}><OrgClassSettings /></RequirePermission>,
								},
							]
						},
						{
							path: "*",
							element: <NotFoundPage />,
						},
					],
				},
				{
					path: "/student",
					element:
						user && user.type === "STUDENT" ? (
							Object.keys(user.tenant).length === 0 ? <Navigate to="/onboarding/" /> : (
								user.tenant.type === "ORGANIZATION" ? <Outlet /> : <StudentLayout />
							)
						) : (
							<Navigate to="/staff/classes" />
						),
					children: [
						{
							element: <OrganizationStudentLayout />,
							children: [
								{
									index: true,
									element: <Navigate to="/student/classes" />,
								},
								{
									path: "classes",
									element: <StudentClassesPage />
								},
								{
									path: "profile",
									element: <ProfilePage />,
								},
							]
						},
						{
							path: "classes/:classId",
							element: <ClassStudentLayout />,
							children: [
								{
									index: true,
									element: <Navigate to="announcements" replace />
								},
								{
									path: "announcements",
									element: <OrgAnnouncementStudent />,
								},
								{
									path: "grades",
									element: <OrgGradesPage />,
								},
								{
									path: "quizzes",
									element: <OrgStudentQuizzesPage />,
								},
								{
									path: "quizzes/:id/result",
									element: <OrgQuizResultPage />,
								},
								{
									path: "assignments",
									element: <OrgAssignmentsPage />,
								},
								{
									path: "assignments/:id",
									element: <OrgAssignmentDetailsPage />,
								},
								{
									path: "meetings",
									element: <OrgStudentMeetingsPage />,
								},
							]
						},
						{
							path: "*",
							element: <NotFoundPage />,
						},
					],
				},
				{
					path: "/student/classes/:classId/quizzes/:id/take",
					element:
						user && user.type === "STUDENT" ? (
							<OrgQuizSessionPage />
						) : (
							<Navigate to="/auth/login" />
						),
				},
				{
					path: "/auth",
					children: [
						{
							index: true,
							element: user ? (
								<Navigate to="/" />
							) : (
								<Navigate to="/auth/login" />
							),
						},
						{
							path: "/auth/login",
							element: user ? <Navigate to="/" /> : <Login />,
						},
						{
							path: "/auth/signup",
							element: user ? <Navigate to="/" /> : <Signup />,
						},
						{
							path: "/auth/forgot-password",
							element: user ? <Navigate to="/" /> : <ForgotPassword />,
						},
					],
				},
				{
					path: "/onboarding",
					element: <OnboardingFlow />,
				},
				{
					path: "*",
					element: <NotFoundPage />,
				},
			],
		},
	]), [user]);

	if (loading || !router) {
		return (
			<LoadingContainer>
				<Spinner />
			</LoadingContainer>
		)
	}

	return (
		<UserContext.Provider value={{ user, setUser }}>
			<StudentContext.Provider value={{ students, setStudents }}>
				<MeetingProvider>
					<RouterProvider router={router} />
				</MeetingProvider>
			</StudentContext.Provider>
		</UserContext.Provider>
	);
}
