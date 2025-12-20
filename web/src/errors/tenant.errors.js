export class WrongPasswordError extends Error {
	constructor() {
		super("WrongPass");
		this.name = "WrongPasswordError";
	}
};
