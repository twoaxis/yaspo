const functions = require("firebase-functions");
import { onCall, HttpsError } from "firebase-functions/https";
import admin from "firebase-admin";
const { firestore, auth } = admin;

exports.addStudent = functions.https.onCall(async (data, context) => {
  if (!context.auth || context.auth.token.type !== "staff") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Only staff can add students."
    );
  }

  const { name, email, password, tenantId, classId, tenantName } = data;

  let userRecord;
  try {
    userRecord = await admin.auth().createUser({
      email: email,
      password: password, //manually or automatic genration
      displayName: name,
    });
  } catch (error) {
    throw new functions.https.HttpsError(
      "internal",
      "Error creating user: " + error.message
    );
  }

  const studentData = {
    name: name,
    email: email,
    tenant: tenantId,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  try {
    await admin
      .firestore()
      .collection("students")
      .doc(userRecord.uid)
      .set(studentData);
  } catch (error) {
    // Rollback user creation if Firestore fails
    await admin.auth().deleteUser(userRecord.uid);
    throw new functions.https.HttpsError(
      "internal",
      "Error adding student to Firestore: " + error.message
    );
  }

  const customClaims = {
    type: "student",
    tenant: {
      type: "single_class",
      name: tenantName,
      class: classId,
    },
  };

  try {
    await admin.auth().setCustomUserClaims(userRecord.uid, customClaims);
  } catch (error) {
    throw new functions.https.HttpsError(
      "internal",
      "Error setting custom claims: " + error.message
    );
  }

  return { success: true, userId: userRecord.uid };
});
