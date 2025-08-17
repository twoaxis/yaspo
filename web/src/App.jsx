import { createBrowserRouter, RouterProvider } from "react-router-dom";

export default function App() {
	const router = createBrowserRouter([
		{
			path: "/",
			element: <h1>Home</h1>
		}
	]);

	return (
		<RouterProvider router={router} />
	);
}