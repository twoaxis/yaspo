## 2026-05-15 - [AddStaff Authorization Bypass]
**Vulnerability:** The `AddStaff` endpoint in `StaffController.cs` was only protected by the `RequireStaff` policy, allowing any staff member to create new staff accounts.
**Learning:** When creating endpoints that handle sensitive or administrative actions, ensure that specific, granular authorization policies (e.g., `RequireManageStaff`) are applied alongside general authentication/authorization checks.
**Prevention:** Always verify that endpoint-level authorization attributes match the required permission level for the action being performed.
