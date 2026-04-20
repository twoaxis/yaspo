import axios from "axios";
import { logOut } from "../util/auth.util";
import { captureException } from "./sentry";

const authenticatedAxios = axios.create({
	baseURL: import.meta.env.VITE_API,
});


authenticatedAxios.interceptors.request.use((config) => {

	const accessToken = localStorage.getItem("access_token");

	if (accessToken) {
		config.headers["Authorization"] = `Bearer ${accessToken}`;
		config.headers["Content-Type"] = "application/json"
	}

	return config;

}, (error) => Promise.reject(error));

let isRefreshing = false;
let failedQueue = [];

const processQueue = (error, token = null) => {
	failedQueue.forEach(prom => {
		if (error) {
			prom.reject(error);
		} else {
			prom.resolve(token);
		}
	});
	failedQueue = [];
};

const waitForTokenRefresh = () => {
	return new Promise((resolve, reject) => {
		failedQueue.push({ resolve, reject });
	});
};


authenticatedAxios.interceptors.response.use(response => response, async (error) => {

	const originalRequest = error.config;

	if (error.response?.status === 401 && !originalRequest._retry) {

		if (isRefreshing) {

			const token = await waitForTokenRefresh();

			originalRequest.headers["Authorization"] = `Bearer ${token}`;
			return await authenticatedAxios(originalRequest);
		}

		originalRequest._retry = true;
		isRefreshing = true;

		try {
			const refreshToken = localStorage.getItem("refresh_token");
			const { data } = await axios.post(`${import.meta.env.VITE_API}/auth/refresh`, { "refresh_token": refreshToken });

			const newAccessToken = data["access_token"];
			localStorage.setItem("access_token", newAccessToken);
			localStorage.setItem("refresh_token", data["refresh_token"]);

			authenticatedAxios.defaults.headers.common["Authorization"] = `Bearer ${newAccessToken}`;
			processQueue(null, newAccessToken);

			return authenticatedAxios(originalRequest);
		} catch (err) {

			localStorage.removeItem("access_token");
			localStorage.removeItem("refresh_token");
			
			logOut()();

			return Promise.reject(err);

		} finally {
			isRefreshing = false;
		}
	}

	if (error.response?.status !== 401) {
		captureException(error, {
			url: error.config?.url,
			method: error.config?.method,
			status: error.response?.status,
			data: error.response?.data,
		});
	}

	return Promise.reject(error);
});
export default authenticatedAxios;
