import { logEvent } from "firebase/analytics";
import { analytics } from "./firebase";

/**
 * Track an event with Firebase Analytics and log it to the console.
 * @param {string} eventName - Descriptive event name (e.g. "add_student")
 * @param {Object} [params={}] - Optional event parameters
 */
export function trackEvent(eventName, params = {}) {
	try {
		logEvent(analytics, eventName, params);
		console.log(`[Analytics] ${eventName}`, params);
	} catch (error) {
		console.warn(`[Analytics] Failed to track "${eventName}":`, error);
	}
}

/**
 * Track a page view event for SPA navigation.
 * @param {string} path - The current route path
 * @param {string} [title] - Optional page title
 */
export function trackPageView(path, title) {
	trackEvent("page_view", {
		page_path: path,
		page_title: title || document.title,
	});
}
