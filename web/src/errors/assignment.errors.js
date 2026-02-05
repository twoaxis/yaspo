export class UpdateAssignmentNotFoundError extends Error {
	constructor() {
		super("Assignment not found.");
		this.name = "UpdateAssignmentNotFoundError";
	}
}