import { useContext } from "react";
import { Navigate } from "react-router-dom";
import UserContext from "../../../../../context/UserContext";

export default function OrganizationStaffIndex() {
    const { user } = useContext(UserContext);

    if (!user) return <Navigate to="/auth/login" />;
    if (user.type !== "STAFF") return <Navigate to="/" />;

    return <Navigate to="/staff/classes" />;
}
