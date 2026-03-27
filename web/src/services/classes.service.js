import axios from "axios";

export default class ClassesService {

    async getClasses() {
        return await axios.get(import.meta.env.VITE_API_URL + "/classes");
    }

    async createClass(classData) {
        return await axios.post(import.meta.env.VITE_API_URL + "/classes", classData);
    }
}
