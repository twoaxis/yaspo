import { jwtDecode } from "jwt-decode";

export function decodeToken(token) {
	const decoded = jwtDecode(token);
	if (typeof decoded.tenant === "string") {
		try {
			decoded.tenant = JSON.parse(decoded.tenant);
		} catch (e) { }
	}
	if (typeof decoded.permissions === "string") {
		try {
			decoded.permissions = JSON.parse(decoded.permissions);
		} catch (e) { }
	}
	return decoded;
}
