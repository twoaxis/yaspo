import authenticatedAxios from "../lib/authenticated-client";
import { AxiosError } from "axios";

class ClassService {
    async getClasses() {
        const response = await authenticatedAxios.get("/classes");
        return response.data;
    }

    async getMyClasses() {
        const response = await authenticatedAxios.get("/users/me/classes");
        return response.data;
    }

    async createClass(name) {
        const response = await authenticatedAxios.post("/classes", { name });
        return response.data;
    }

    async updateClass(id, name) {
        const response = await authenticatedAxios.put(`/classes/${id}`, { name });
        return response.data;
    }

    async deleteClass(id) {
        const response = await authenticatedAxios.delete(`/classes/${id}`);
        return response.data;
    }
}

export default ClassService;
