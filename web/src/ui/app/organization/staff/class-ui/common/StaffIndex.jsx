import { useContext } from "react";
import { Navigate } from "react-router-dom";
import UserContext from "../../../../../../context/UserContext";

export default function StaffIndex() {
    const { user } = useContext(UserContext);

    if (!user) return <Navigate to="/auth/login" />;
    if (user.type !== "STAFF") return <Navigate to="/" />;

    const permissions = user.permissions || [];
    const isEducator = permissions.includes("EDUCATOR");

    if (isEducator) {
        return <Navigate to="/staff/announcements" />;
    }

    return <Navigate to="/staff/students" />;
}
