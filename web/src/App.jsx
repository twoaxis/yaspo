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
import Announcements from "./ui/app/single-class/staff/announcements/AnnouncementsPage";
import OrgAnnouncements from "./ui/app/organization/staff/class-ui/announcements/AnnouncementsPage";
import Quizzes from "./ui/app/single-class/staff/quizzes/QuizzesPage";
import OrgQuizzes from "./ui/app/organization/staff/class-ui/quizzes/QuizzesPage";
import GradeSheets from "./ui/app/single-class/staff/grade-sheets/GradeSheetsPage";
import OrgGradeSheets from "./ui/app/organization/staff/class-ui/grade-sheets/GradeSheetsPage";
import AssignmentsLayout from "./ui/app/single-class/staff/assignments/AssignmentsLayout";
import OrgAssignmentsLayout from "./ui/app/organization/staff/class-ui/assignments/AssignmentsLayout";
import AssignmentsDisplay from "./ui/app/single-class/staff/assignments/AssignmentsDisplay";
import OrgAssignmentsDisplay from "./ui/app/organization/staff/class-ui/assignments/AssignmentsDisplay";
import CreateNewAssignment from "./ui/app/single-class/staff/assignments/CreateNewAssignment";
import OrgCreateNewAssignment from "./ui/app/organization/staff/class-ui/assignments/CreateNewAssignment";
import AssignmentDetails from "./ui/app/single-class/staff/assignments/AssignmentDetails";
import OrgAssignmentDetails from "./ui/app/organization/staff/class-ui/assignments/AssignmentDetails";
import FinishAssignment from "./ui/app/single-class/staff/assignments/FinishAssignment";
import OrgFinishAssignment from "./ui/app/organization/staff/class-ui/assignments/FinishAssignment";
import StudentsPage from "./ui/app/single-class/staff/students/StudentsPage";
import OrgStudentsPage from "./ui/app/organization/staff/class-ui/students/StudentsPage";
import Settings from "./ui/app/single-class/staff/settings/SettingsPage";
import OrgClassSettings from "./ui/app/organization/staff/class-ui/settings/SettingsPage";
import NotFoundPage from "./ui/common/pages/notfound/NotFoundPage";
import UserContext from "./context/UserContext";

import OrganizationStaffLayout from "./ui/app/organization/staff/common/layout/OrganizationStaffLayout";
import ClassStaffLayout from "./ui/app/organization/staff/common/layout/ClassStaffLayout";
import OrganizationStudentLayout from "./ui/app/organization/student/common/layout/OrganizationStudentLayout";
import ClassStudentLayout from "./ui/app/organization/student/common/layout/ClassStudentLayout";
import ClassesPage from "./ui/app/organization/staff/class-ui/classes/ClassesPage";
import StudentClassesPage from "./ui/app/organization/student/class-ui/classes/StudentClassesPage";

import StaffLayout from "./ui/app/single-class/staff/common/layout/StaffLayout";
import Signup from "./ui/onboarding/auth/Signup";
import OnboardingFlow from "./ui/onboarding/flow/OnboardingFlow";
import Login from "./ui/onboarding/auth/Login";
import ForgotPassword from "./ui/onboarding/auth/ForgotPassword";
import StudentContext from "./context/StudentContext";
import { onLogout } from "./util/auth.util";
import AuthService from "./services/auth.service";
import AnnouncementStudent from "./ui/app/single-class/student/common/announcements/AnnouncementsPage";
import OrgAnnouncementStudent from "./ui/app/organization/student/class-ui/common/announcements/AnnouncementsPage";
import StudentLayout from "./ui/app/single-class/student/common/layout/StudentLayout";
import StaffPage from "./ui/app/single-class/staff/staff/StaffPage";
import OrgStaffPage from "./ui/app/organization/staff/class-ui/staff/StaffPage";
import StudentGradesPage from "./ui/app/single-class/staff/grade-sheets/StudentGradesPage";
import OrgStudentGradesPage from "./ui/app/organization/staff/class-ui/grade-sheets/StudentGradesPage";
import ProfilePage from "./ui/common/pages/profile/ProfilePage";
import GradesPage from "./ui/app/single-class/student/common/grades/GradesPage";
import OrgGradesPage from "./ui/app/organization/student/class-ui/common/grades/GradesPage";
import StudentQuizzesPage from "./ui/app/single-class/student/common/quizzes/StudentQuizzesPage";
import OrgStudentQuizzesPage from "./ui/app/organization/student/class-ui/common/quizzes/StudentQuizzesPage";
import QuizSessionPage from "./ui/app/single-class/student/common/quizzes/QuizSessionPage";
import OrgQuizSessionPage from "./ui/app/organization/student/class-ui/common/quizzes/QuizSessionPage";
import QuizResultPage from "./ui/app/single-class/student/common/quizzes/QuizResultPage";
import OrgQuizResultPage from "./ui/app/organization/student/class-ui/common/quizzes/QuizResultPage";
import CreateQuizPage from "./ui/app/single-class/staff/quizzes/CreateQuizPage";
import OrgCreateQuizPage from "./ui/app/organization/staff/class-ui/quizzes/CreateQuizPage";
import QuizDetailsPage from "./ui/app/single-class/staff/quizzes/QuizDetailsPage";
import OrgQuizDetailsPage from "./ui/app/organization/staff/class-ui/quizzes/QuizDetailsPage";
import EditQuizPage from "./ui/app/single-class/staff/quizzes/EditQuizPage";
import OrgEditQuizPage from "./ui/app/organization/staff/class-ui/quizzes/EditQuizPage";
import QuizSubmissionsPage from "./ui/app/single-class/staff/quizzes/QuizSubmissionsPage";
import OrgQuizSubmissionsPage from "./ui/app/organization/staff/class-ui/quizzes/QuizSubmissionsPage";
import QuizQuestionsViewPage from "./ui/app/single-class/staff/quizzes/QuizQuestionsViewPage";
import OrgQuizQuestionsViewPage from "./ui/app/organization/staff/class-ui/quizzes/QuizQuestionsViewPage";
import RequirePermission from "./ui/common/auth/RequirePermission";
import StaffIndex from "./ui/app/single-class/staff/common/StaffIndex";
import OrganizationStaffIndex from "./ui/app/organization/staff/common/OrganizationStaffIndex";
import AssignmentsPage from "./ui/app/single-class/student/common/assignments/AssignmentsPage";
import OrgAssignmentsPage from "./ui/app/organization/student/class-ui/common/assignments/AssignmentsPage";
import AssignmentDetailsPage from "./ui/app/single-class/student/common/assignments/AssignmentDetailsPage";
import OrgAssignmentDetailsPage from "./ui/app/organization/student/class-ui/common/assignments/AssignmentDetailsPage";
import AssignmentSubmissions from "./ui/app/single-class/staff/assignments/AssignmentSubmissions";
import OrgAssignmentSubmissions from "./ui/app/organization/staff/class-ui/assignments/AssignmentSubmissions";
import StaffMeetingsPage from "./ui/app/single-class/staff/meetings/MeetingsPage";
import OrgStaffMeetingsPage from "./ui/app/organization/staff/class-ui/meetings/MeetingsPage";
import StudentMeetingsPage from "./ui/app/single-class/student/common/meetings/MeetingsPage";
import OrgStudentMeetingsPage from "./ui/app/organization/student/class-ui/common/meetings/MeetingsPage";
import { MeetingProvider } from "./context/MeetingContext";
import PopoutMeetingRoom from "./ui/app/single-class/staff/meetings/PopoutMeetingRoom";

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
		if (Object.keys(user.tenant).length === 0) return "/onboarding/";
		if (user.type === "STUDENT") {
			return user.tenant.type === "ORGANIZATION" ? "/student/classes" : "/student/";
		}
		return user.tenant.type === "ORGANIZATION" ? "/staff/classes" : "/staff";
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
					children: user?.tenant?.type === "ORGANIZATION" ? [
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
					] : [
						{
							index: true,
							element: <StaffIndex />,
						},
						{
							path: "announcements",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><Announcements /></RequirePermission>,
						},
						{
							path: "quizzes",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><Quizzes /></RequirePermission>,
						},
						{
							path: "quizzes/create",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><CreateQuizPage /></RequirePermission>,
						},
						{
							path: "quizzes/:id",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><QuizDetailsPage /></RequirePermission>,
						},
						{
							path: "quizzes/:id/edit",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><EditQuizPage /></RequirePermission>,
						},
						{
							path: "quizzes/:id/submissions",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><QuizSubmissionsPage /></RequirePermission>,
						},
						{
							path: "quizzes/:id/questions",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><QuizQuestionsViewPage /></RequirePermission>,
						},

						{
							path: "gradesheets",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><GradeSheets /></RequirePermission>,
						},
						{
							path: "profile",
							element: <ProfilePage />,
						},
						{
							path: "gradesheets/:id",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><StudentGradesPage /></RequirePermission>,
						},
						{
							path: "assignments",
							element: <RequirePermission permissions={["EDUCATOR"]} redirectPath="/staff"><AssignmentsLayout /></RequirePermission>,
							children: [
								{
									index: true,
									element: <AssignmentsDisplay />,
								},
								{
									path: "new",
									element: <CreateNewAssignment />,
								},
								{
									path: ":id",
									element: <AssignmentDetails />,
								},
								{
									path: ":id/edit",
									element: <CreateNewAssignment mode="update" />,
								},
								{
									path: ":id/finish",
									element: <FinishAssignment />,
								},
								{
									path: ":id/submissions",
									element: <AssignmentSubmissions />,
								},
							],
						},

						{
							path: "students",
							element: <StudentsPage />,
						},
						{
							path: "staff",
							element: <StaffPage />,
						},
						{
							path: "meetings",
							element: <StaffMeetingsPage isEducator={true} />,
						},
						{
							path: "settings",
							element: <RequirePermission permissions={["MANAGE_TENANT", "MANAGE_BILLING"]}><Settings /></RequirePermission>,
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
							user?.tenant?.type === "ORGANIZATION" ? <Navigate to="/staff/classes" /> : <Navigate to="/staff/announcements" />
						),
					children: user?.tenant?.type === "ORGANIZATION" ? [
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
					] : [
						{
							index: true,
							element: <Navigate to="/student/announcements" />,
						},
						{
							path: "announcements",
							element: <AnnouncementStudent />,
						},
						{
							path: "profile",
							element: <ProfilePage />,
						},
						{
							path: "grades",
							element: <GradesPage />,

						},
						{
							path: "quizzes",
							element: <StudentQuizzesPage />,
						},
						{
							path: "quizzes/:id/result",
							element: <QuizResultPage />,
						},
						{
							path: "assignments",
							element: <AssignmentsPage />,
						},
						{
							path: "assignments/:id",
							element: <AssignmentDetailsPage />,
						},
						{
							path: "meetings",
							element: <StudentMeetingsPage />,
						},
					],
				},
				{
					path: user?.tenant?.type === "ORGANIZATION" ? "/student/classes/:classId/quizzes/:id/take" : "/student/quizzes/:id/take",
					element:
						user && user.type === "STUDENT" ? (
							Object.keys(user.tenant).length === 0 ? <Navigate to="/onboarding/" /> : (user.tenant.type === "ORGANIZATION" ? <OrgQuizSessionPage /> : <QuizSessionPage />)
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
