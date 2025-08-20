import { onCall, HttpsError } from "firebase-functions/https";
import pkg from "firebase-admin";
const { firestore, auth } = pkg;

export default onCall(async (request) => {
	if(!request.auth || request.auth == {}) {
		throw new HttpsError("unauthenticated");
	}
	if(request.auth.token.type || request.auth.token.tenant) {
		throw new HttpsError("permission-denied");
	}
	
	if(!request.data || !request.data.name || !request.data.billing) {
		throw new HttpsError("invalid-argument")
	}

	if(!["basic", "pro", "premium"].includes(request.data.billing)) {
		throw new HttpsError("invalid-argument")
	}

	const tenant = await firestore().collection("tenants").add({
		name: request.data.name,
		type: "single_class",
		billing: request.data.billing,
		active: true, // TODO: Change on payment addon.
	});

	const singleClass = await firestore().collection("classes").add({
		name: request.data.name,
		tenant: {
			id: tenant.id,
			name: request.data.name
		}
	});

	await auth().setCustomUserClaims(request.auth.uid, {
		tenant: {
			type: "single_class",
			name: request.data.name,
			class: singleClass.id
		},
		type: "staff"
	});
});