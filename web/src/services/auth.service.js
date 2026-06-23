import axios, { AxiosError } from "axios";
import { UserExistsError } from "../errors/auth.errors";
import { logOut } from "../util/auth.util";
import authenticatedAxios from "../lib/authenticated-client";

class AuthService {
	async signUp(name, email, password) {
		try {
			const response = await axios(`${import.meta.env.VITE_API}/auth/signup`, {
				method: "POST",
				headers: {
					"Content-Type": "application/json"
				},
				data: { name, email, password }
			});

			return response.data;
		}
		catch (error) {
			if (error instanceof AxiosError && error.response.status === 409) {
				throw new UserExistsError();
			}
			else throw error;
		}

	}
	async signUpVerify(email, otp) {
		const response = await axios(`${import.meta.env.VITE_API}/auth/signup/verify`, {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			data: { email, otp }
		});
		return response.data;
	}
	async login(email, password) {
		try {
			const response = await axios(`${import.meta.env.VITE_API}/auth/login`, {
				method: "POST",
				headers: {
					"Content-Type": "application/json"
				},
				data: { email, password }
			});

			return response.data;
		}
		catch (error) {
			if (error instanceof AxiosError && error.response.status === 401) {
				throw new UserExistsError();
			}
			else throw error;
		}

	}

	async resetPassword(email) {
		const response = await axios(`${import.meta.env.VITE_API}/auth/reset-password`, {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			data: { email }
		});
		return response.data;
	}

	async resetPasswordVerify(email, otp) {
		const response = await axios(`${import.meta.env.VITE_API}/auth/reset-password/verify`, {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			data: { email, otp }
		});
		return response.data;
	}

	async resetPasswordSubmit(email, otp, new_password) {
		const response = await axios(`${import.meta.env.VITE_API}/auth/reset-password/submit`, {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			data: { email, otp, new_password }
		});
		return response.data;
	}

	async logout() {
		try {
			await authenticatedAxios.post("/auth/logout", {
				refresh_token: localStorage.getItem("refresh_token"),
			});
		} catch (error) {
			console.error("Logout error:", error);
		} finally {
			localStorage.removeItem("access_token");
			localStorage.removeItem("refresh_token");

			const logoutCb = logOut();
			if (logoutCb) logoutCb();
		}
	}

	async forceRefresh() {

		try {
			const response = await axios(`${import.meta.env.VITE_API}/auth/refresh`, {
				method: "POST",
				headers: {
					"Content-Type": "application/json"
				},
				data: { "refresh_token": localStorage.getItem("refresh_token") }
			});

			localStorage.setItem("access_token", response.data["access_token"]);
			localStorage.setItem("refresh_token", response.data["refresh_token"]);

			return response.data["access_token"];
		}
		catch (error) {
			if (error instanceof AxiosError && error.response.status === 401) {

				localStorage.removeItem("access_token");
				localStorage.removeItem("refresh_token");

				logOut()();
			}
			else throw error;
		}
	}
}

export default AuthService;