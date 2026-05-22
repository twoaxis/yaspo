## $(date +%Y-%m-%d) - [Log Unhandled Exceptions]
**Vulnerability:** Unhandled exceptions (`HttpStatusCode.InternalServerError`) were not being logged on the server.
**Learning:** Returning a generic 500 error to the client prevents stack trace leakage, but failing to log the exception on the server creates a blind spot. Attackers could trigger errors that go unnoticed, and operators lack visibility into critical application failures.
**Prevention:** Always log the exception details (with `ILogger.LogError`) before returning a sanitized 500 response in generic exception handling middleware.
