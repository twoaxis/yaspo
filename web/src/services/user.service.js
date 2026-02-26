import authenticatedAxios from "../lib/authenticated-client";

class UserService {
    async updateSelfProfile(name) {
        await authenticatedAxios.post("/users/me", { name });
    }
}
export default UserService;
