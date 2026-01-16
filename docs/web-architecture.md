## Web Application Architecture

This document serves as the official guide for the yaspo-web codebase structure, architectural patterns, and development guidelines.

##

### Technology Stack

Framework: React.js (v19).

Build Tool: Vite
Provides fast development server and optimized production builds.

Routing: React Router (v7)
Handles client-side navigation and page routing within the application.

HTTP Client: Axios
Used for making API requests and handling communication with the backend.

Styling: Styled-components
Used for writing CSS-in-JS and creating reusable, styled UI components.

Icons: FontAwesome, react-icons

Third-party:

- Firebase Analytics: Firebase (Analytics)
  Firebase Analytics is used to track user behavior and application usage.
- JWT-Decode: JWT-Decode is used to decode the JWT token and extract the user information.

### Project Structure & Modules

We follow a Modular Architecture, where the project is split into folders based on their specific purpose and responsibility.

1. ui/ (UI Module)
   This module contains all visual elements, including pages and components. It is divided into three key submodules:

common/: Shared components used across the entire application (Layouts, Buttons, Notices).

onboarding/: Handles the initial user flow, including Login, Signup, Tenant creation and Onboarding

The OnboardingFlow component acts as a State Machine for account setup:
Progression Management: Tracks steps (Tenant Type -> Plan -> Class Name) using useState.
Service Integration: Communicates with TenantService to create classes.
Session Refresh: Executes authService.forceRefresh() upon completion to update user permissions via a new JWT.
Global Update: Decodes the new token and updates the UserContext before navigating to the dashboard.

app/: Contains the main application features (Staff Dashboard, Announcements, Quizzes, etc.).

2. Services Module (/services)
   We follow a Service-Oriented Paradigm where all API interactions and business logic are encapsulated within service classes. This ensures that UI components focus only on rendering.

- A. AuthService
  This service manages the entire authentication lifecycle and session security:

User Registration & Authentication: Handles the signUp and login processes by communicating with the /auth endpoints.

Session Management: Contains the forceRefresh logic, which sends the refresh_token to the server to obtain a new access_token.

Security Cleanup: Automatically clears localStorage and triggers the logOut callback if a session expires (401 error) during a refresh attempt.

Error Handling: Specifically catches and re-throws UserExistsError for 409 status codes to be handled by the UI.

- B. TenantService
  Responsible for managing "Tenants" (the organizational units like classes or schools):

Class Creation: The createSingleClass method is used during onboarding to initialize a new class with a specific plan and name.

Tenant Management: Handles updating the organization's name and performing sensitive operations like deleteTenant.

Security Validation: During deletion, it catches 403 Forbidden errors and transforms them into a WrongPasswordError to notify the user of incorrect credentials.

- C. AnnouncementService
  Manages the communication and broadcasts within a specific tenant:

Content Retrieval: Fetches all relevant announcements for the authenticated user via getAnnouncements.

Broadcast Management: Provides methods to createAnnouncement (using a PUT request) and deleteAnnouncement for specific IDs.

Authenticated Requests: Utilizes the authenticatedAxios instance to ensure all broadcast actions are authorized.

3. context/ (Context Module)
   Uses React's Context API to manage global or shared state.

Example: UserContext.js is used to store and provide user data and authentication status throughout the app.

4. lib/ (Library Module)
   Reserved for third-party integrations and complex configurations.

authenticated-client.js: A custom Axios instance with interceptors for automatic token refreshing and authorization headers.

firebase.js: Firebase SDK initialization.

5. Utility Module (/util)
   This module contains "Pure Functions" meant for data transformation and UI formatting. These helpers are independent and do not perform any API calls.

- A. auth.util.js: Manages the application's global logout mechanism. It uses a callback system to notify the app when a user session is terminated.

- B. time.util.js: Provides the formatTime function to convert timestamps into human-readable "relative time" strings ("5 minutes ago" or "Yesterday at...").

- C. token.util.js: A specialized wrapper for jwt-decode. It extracts user data and permissions from the JWT strings received from the server.

6. errors/ (Error Module)
   Centralized custom error classes ( UserExistsError, WrongPasswordError) to handle specific API failure cases gracefully.

### Key Architectural Patterns

Authentication Flow
The app uses a Double-Token System (Access & Refresh tokens) stored in localStorage.

Initialization: On app load, AuthService.forceRefresh() is called to validate the session.

Interceptors: If a request fails with a 401 error, the authenticated-client interceptor automatically attempts to refresh the token and retry the failed request.

### Separation of Concerns

Components: Responsible for rendering and user interaction only.

Services: Responsible for data fetching and error handling.

Utils: Responsible for data transformation.

### Coding Guidelines

Class-Based Services: API services must be written as classes to group related functionality (AnnouncementService).

Naming Convention: Components/Pages: PascalCase.jsx

Utilities/Services: camelCase.service.js or camelCase.util.js

Environment Variables: Always use import.meta.env.VITE_API for backend URLs.
