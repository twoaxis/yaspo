import { setGlobalOptions } from "firebase-functions";
import admin from "firebase-admin";
import createSingleClass from "./functions/tenants/createSingleClass.js";
import addStudent from "./functions/StudentCrud/addStudent.js";
admin.initializeApp({
  projectId: "twoaxis-yaspo",
});

setGlobalOptions({
  maxInstances: 10,
  region: "europe-west1",
  timeoutSeconds: 30,
});

export { createSingleClass, addStudent };
