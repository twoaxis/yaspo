import * as Sentry from "@sentry/react";

export function initSentry() {
	const dsn = import.meta.env.VITE_SENTRY_DSN;

	if (!dsn) {
		console.warn("[Sentry] No DSN found. Sentry will not be initialized.");
		return;
	}

	Sentry.init({
		dsn,
		environment: import.meta.env.VITE_SENTRY_ENV || "development",

		integrations: [
			Sentry.browserTracingIntegration(),
			Sentry.replayIntegration(),
		],

		// Distributed tracing - track requests to these targets
		tracePropagationTargets: ["localhost", /^https:\/\/api\..*\.yaspo\.twoaxis\.org/],

		// Performance Monitoring - sample 20% of transactions in production
		tracesSampleRate: import.meta.env.PROD ? 0.2 : 1.0,

		// Session Replay - capture 10% of sessions, 100% on errors
		replaysSessionSampleRate: 0.1,
		replaysOnErrorSampleRate: 1.0,

		// Sentry is enabled as long as a DSN is provided
		enabled: !!dsn,

		// Filter out noisy errors
		ignoreErrors: [
			// Browser extensions
			"top.GLOBALS",
			"originalCreateNotification",
			"canvas.contentDocument",
			// Network errors the user can't fix
			"Network Error",
			"Failed to fetch",
			"Load failed",
			// ResizeObserver (browser-level, not actionable)
			"ResizeObserver loop",
		],

		beforeSend(event, hint) {
			const error = hint?.originalException;

			// Don't send 401/403 auth errors - these are handled by the interceptor
			if (error?.response?.status === 401 || error?.response?.status === 403) {
				return null;
			}

			return event;
		},
	});
}

/**
 * Set the current user context in Sentry
 */
export function setSentryUser(user) {
	if (!user) {
		Sentry.setUser(null);
		return;
	}

	Sentry.setUser({
		id: user.id,
		email: user.email,
		username: user.name,
	});
}

/**
 * Capture an exception manually
 */
export function captureException(error, context = {}) {
	Sentry.captureException(error, {
		extra: context,
	});
}

/**
 * Capture a message manually
 */
export function captureMessage(message, level = "info") {
	Sentry.captureMessage(message, level);
}

export { Sentry };
