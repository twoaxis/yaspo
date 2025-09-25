import { createBrowserRouter, RouterProvider } from "react-router-dom";
import Layout from "./ui/app/single-class/staff/common/layout/Layout";
import Announcements from "./ui/app/single-class/staff/announcements/AnnouncementsPage";
import Quizzes from "./ui/app/single-class/staff/quizzes/QuizzesPage";
import GradeSheets from "./ui/app/single-class/staff/grade-sheets/GradeSheetsPage";
import Assignments from "./ui/app/single-class/staff/assignments/AssignmentsPage";
import Students from "./ui/app/single-class/staff/students/Students";
import Settings from "./ui/app/single-class/staff/settings/SettingsPage";
import Notfound from "./ui/app/single-class/staff/notfound/NotfoundPage";
import ChooseTenant from "./ui/app/single-class/staff/onboarding/singleclass/ChooseTenant";
import CreateAccount from "./ui/app/single-class/staff/onboarding/CreateAccount";
import ChoosePlan from "./ui/app/single-class/staff/onboarding/singleclass/ChoosePlan";
import ChooseClassName from "./ui/app/single-class/staff/onboarding/singleclass/ChooseClassName";
export default function App() {
  const router = createBrowserRouter([
    {
      path: "/",
      element: <Layout />,
      children: [
        {
          index: true,
          element: <Announcements />,
        },
        {
          path: "Quizzes",
          element: <Quizzes />,
        },
        {
          path: "GradeSheets",
          element: <GradeSheets />,
        },
        {
          path: "Assignments",
          element: <Assignments />,
        },
        {
          path: "Students",
          element: <Students />,
        },
        {
          path: "Settings",
          element: <Settings />,
        },
        {
          path: "*",
          element: <Notfound />,
        },
      ],
    },
    { path: "CreateAccount", element: <CreateAccount /> },
    { path: "ChooseTenant", element: <ChooseTenant /> },
    { path: "ChoosePlan", element: <ChoosePlan /> },
    { path: "ChooseClassName", element: <ChooseClassName /> },
  ]);

  return <RouterProvider router={router} />;
}
