## YYYY-MM-DD - [Missing Authorization on UserProfile Endpoint]
**Vulnerability:** The `GetUserProfile` endpoint in `backend/Api/Controllers/UserController.cs` was missing the `[Authorize]` attribute, allowing unauthenticated enumeration of user profiles (including sensitive emails) by brute-forcing UUIDs.
**Learning:** Even if an endpoint uses a `TenantFilter` (which parses headers), it does not enforce authentication. Controllers without class-level `[Authorize]` must explicitly define it on sensitive endpoints to prevent unauthenticated access.
**Prevention:** Always verify that endpoints returning Personally Identifiable Information (PII) enforce proper authentication and authorization. Ensure `[Authorize]` is applied either at the class level or to each specific sensitive route.
