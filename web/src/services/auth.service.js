import axios, { AxiosError } from "axios";
import { UserExistsError } from "../errors/auth.errors";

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
		catch(error) {
			if(error instanceof AxiosError && error.response.status === 409) {
				throw new UserExistsError();
			}
			else throw error;
		}

	}
}

export default AuthService;