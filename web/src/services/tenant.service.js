import authenticatedAxios from "../lib/authenticated-client";
import { InvalidFieldsError} from "../errors/tenant.errors";
import { AxiosError } from "axios";

class TenantService {
  async createSingleClass(plan, name) {
    await authenticatedAxios.put("/tenant/single", {
      name,
      plan,
    });
  }
  async updateClassName(newName) {
    try {
      const response = await authenticatedAxios.post("/tenant", {
        name: newName,
      });
      return response.data;
    } catch (error) {
      if(error instanceof AxiosError && error.response.status === 400) {
        throw new InvalidFieldsError();
      }
      else throw error;
    }
  }

  async deleteTenant(password) {
    try {
      const response = await authenticatedAxios.delete("/tenant", {
        data: { password },
      });
      return response.data;
    } catch (error) {
      if(error instanceof AxiosError && error.response.status === 400) {
        throw new InvalidFieldsError();
      }
      else throw error;
    }
  }
}
export default TenantService;