export function formatTime(input) {
	let date = new Date(input);
	if (typeof input === 'string' && !input.endsWith('Z') && !/[+-]\d{2}:?\d{2}$/.test(input)) {
		// If the string does not end with Z and has no timezone offset, browsers like Safari/Chrome might parse it as local time.
		// By appending Z, we force it to parse as UTC.
		const parsed = new Date(input + 'Z');
		if (!isNaN(parsed)) {
			date = parsed;
		}
	}

	if (isNaN(date)) return "";

	const now = new Date();
	const diffMs = now - date;

	if (diffMs < 0) {
		return "In the future";
	}

	const sec = Math.floor(diffMs / 1000);
	const min = Math.floor(sec / 60);
	const hr	= Math.floor(min / 60);
	const day = Math.floor(hr / 24);

	if (sec < 10) return "Now";
	if (min < 1) return `${sec} second${sec === 1 ? "" : "s"} ago`;
	if (min < 60) return `${min} minute${min === 1 ? "" : "s"} ago`;
	if (hr < 24) return `${hr} hour${hr === 1 ? "" : "s"} ago`;

	if (day === 1) {
		const timeStr = date.toLocaleTimeString([], {
			hour: "numeric",
			minute: "2-digit",
			hour12: true
		});
		return `Yesterday at ${timeStr}`;
	}

	if (day < 7) return `${day} day${day === 1 ? "" : "s"} ago`;

	const dateStr = date.toLocaleDateString([], {
		year: "numeric",
		month: "numeric",
		day: "numeric"
	});
	const timeStr = date.toLocaleTimeString([], {
		hour: "numeric",
		minute: "2-digit",
		hour12: true
	});
	return `${dateStr} at ${timeStr}`;
}
