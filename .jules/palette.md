## 2025-05-01 - [Add Loading Spinners to Auth Forms]
**Learning:** Adding explicit disabling and FontAwesome loading spinners (`faSpinner` with `spin`) to the login and signup buttons provides critical visual feedback to users during network requests and prevents multiple sumissions.
**Action:** When adding or auditing async forms, always verify that the submit button includes a `disabled={pending}` state and a visual indicator (like a spinner) to indicate work is being done.
