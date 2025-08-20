import { createBrowserRouter, RouterProvider } from "react-router-dom";
import Layout from "./components/Layout/Layout";
import Announcements from "./components/Announcements/Announcements";
import Quizzes from "./components/Quizzes/Quizzes";
import GradeSheets from "./components/Grade Sheets/GradeSheets";
import Assignments from "./components/Assignments/Assignments";
import Students from "./components/Students/Students";
import Settings from "./components/Settings/Settings";
import Notfound from "./components/Notfound/Notfound";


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