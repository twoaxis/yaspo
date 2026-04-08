import { logEvent } from "firebase/analytics";
import { analytics } from "./firebase";

export function trackEvent(eventName, params = {}) {
	try {
		logEvent(analytics, eventName, params);
		console.log(`[Analytics] ${eventName}`, params);
	} catch (error) {
		console.warn(`[Analytics] Failed to track "${eventName}":`, error);
	}
}

export function trackPageView(path, title) {
	trackEvent("page_view", {
		page_path: path,
		page_title: title || document.title,
	});
}
