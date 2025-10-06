import React from 'react';
import { Navigate, Outlet } from "react-router-dom";

export default function RequireAuth() {
	let token = localStorage.getItem("token");
	return token ? <Outlet/>: <Navigate to="/auth/login" replace />;
}
