import { useContext } from "react";
import UserContext from "../context/UserContext";

export default function usePermission(permission) {
	const { user } = useContext(UserContext);

	if (!user || !user.permissions) return false;

	return user.permissions.includes(permission);
}
