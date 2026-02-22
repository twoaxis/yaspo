import { useContext } from "react";
import UserContext from "../context/UserContext";

export default function usePermission() {
    const { user } = useContext(UserContext);

    const hasPermission = (permission) => {
        if (!user || !user.permissions) return false;
        return user.permissions.includes(permission);
    };

    const hasAnyPermission = (permissions) => {
        if (!user || !user.permissions) return false;
        if (!permissions || permissions.length === 0) return true;
        return permissions.some(p => user.permissions.includes(p));
    };

    return { hasPermission, hasAnyPermission };
}
