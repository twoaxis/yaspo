import { createBrowserRouter, RouterProvider } from "react-router-dom";
import Layout from "./components/Admin/Layout/Layout";
import Announcements from "./components/Admin/Pages/Announcements/Announcements";
import Quizzes from "./components/Admin/Pages/Quizzes/Quizzes";
import GradeSheets from "./components/Admin/Pages/Grade Sheets/GradeSheets";
import Assignments from "./components/Admin/Pages/Assignments/Assignments";
import Students from "./components/Admin/Pages/Students/Students";
import Settings from "./components/Admin/Pages/Settings/Settings";
import Notfound from "./components/Admin/Pages/Notfound/Notfound";


export default function App() {
	const router = createBrowserRouter([
		{
			path: "/",
			element: <Layout />,
			children:[
				{
					index: true, element:<Announcements/>
				},
				{
					path: "Quizzes", element: <Quizzes/>
				},
				{
					path: "GradeSheets", element: <GradeSheets/>
				},
				{
					path: "Assignments", element: <Assignments/>
				},
				{
					path: "Students", element: <Students/>
				},
				{
					path: "Settings", element: <Settings/>
				},
				{
					path: "*", element: <Notfound/>
				}
			]
		}
	]);

	return (
		<RouterProvider router={router} />
	);
}