export function formatTime(input) {
	const date = new Date(input);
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
