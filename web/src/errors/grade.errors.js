export class GradeSheetNotFoundError extends Error {
	constructor(message = "Grade sheet not found") {
		super(message);
		this.name = "GradeSheetNotFoundError";
	}
}

