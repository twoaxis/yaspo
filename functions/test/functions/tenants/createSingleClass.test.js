import initTests from "firebase-functions-test";
import { stub } from "sinon";
import admin from "firebase-admin";
import { describe, it } from "mocha";
import { HttpsError } from "firebase-functions/https";
import { expect } from "chai";

process.env.FIRESTORE_EMULATOR_HOST = "localhost:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST = "localhost:9099";

stub(admin, "initializeApp");

import { createSingleClass } from "../../../src/index.js";

const test = initTests();
const wrapped = test.wrap(createSingleClass);

describe("createSingleClass function", () => {

	let user;

	before(async () => {
		try {
			user = await admin.auth().createUser({
				email: "test@twoaxis.org",
				uid: "FAKE_UID"
			});
		}
		catch(error) {
			user = await admin.auth().getUser("FAKE_UID");
		}

	});

	it("Will fail on no authentication", async () => {
		try {
			await wrapped({});
			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("unauthenticated");
		}
	});

	it("Will fail if user has a type", async () => {
		try {
			await wrapped({ 
				auth: {
					token: {
						type: "FAKE_TYPE"
					}
				}
			});
			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("permission-denied");
		}
	});

	it("Will fail if user has a tenant", async () => {
		try {
			await wrapped({ 
				auth: {
					token: {
						tenant: "FAKE_TENANT"
					}
				}
			});
			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("permission-denied");
		}
	});

	it("Will fail if invalid data exists", async () => {
		try {
			await wrapped({ 
				auth: {
					token: {}
				}
			});

			await wrapped({ 
				auth: {
					token: {}
				},
				data: {
				}
			});

			await wrapped({ 
				auth: {
					token: {}
				},
				data: {
					name: "Fake Class"
				}
			});
			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("invalid-argument");
		}

		try {
			await wrapped({ 
				auth: {
					token: {}
				}
			});
			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("invalid-argument");
		}

		try {
			

			await wrapped({ 
				auth: {
					token: {}
				},
				data: {}
			});

			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("invalid-argument");
		}
		try {
			await wrapped({ 
				auth: {
					token: {}
				},
				data: {
					name: "Fake Class"
				}
			});
			throw new Error("Expected function to throw, but it did not.");

		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("invalid-argument");
		}

		try {
			await wrapped({ 
				auth: {
					token: {}
				},
				data: {
					billing: "Fake Billing"
				}
			});
			throw new Error("Expected function to throw, but it did not.");
		} catch (err) {
			expect(err).to.be.instanceOf(HttpsError);
			expect(err.code).to.equal("invalid-argument");
		}
	});

	it("Will create tenant with name", async () => {
		await wrapped({
			auth: {
				uid: user.uid,
				token: {}
			},
			data: {
				name: "Fake class",
				billing: "premium"
			}
		});

	});

});