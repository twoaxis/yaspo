import React from "react";
import { Navigate, Outlet } from "react-router-dom";
import usePermission from "../../../hooks/usePermission";

export default function RequirePermission({ permissions, redirectPath = "/staff/announcements", children }) {
    const { hasAnyPermission } = usePermission();

    if (!hasAnyPermission(permissions)) {
        return <Navigate to={redirectPath} replace />;
    }

    return children ? children : <Outlet />;
}
