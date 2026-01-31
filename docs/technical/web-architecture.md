# Web Architecture

## 1. Project Overview

YASPO Web is a modern **React-based web application** designed to manage educational organizations
with a focus on scalability, security, and clean separation of concerns.
This document serves as the official guide for the **yaspo-web** codebase structure, architectural patterns, and development guidelines.

---

## 2. Purpose

The web application serves as the primary management interface for staff members, providing:

- Role-based dashboards
- **Secure authentication using access & refresh tokens**
- Modular feature development (Announcements, Quizzes, Billing)
- **A service-oriented architecture to keep UI logic clean**
- **Modular architecture** for easy feature expansion (e.g., multi-class or organization-wide modules)
- Centralized tenant-based data management
- Predictable permission enforcement across all modules

- **Reactive State Management**: Utilizing React Context to provide a "single source of truth" for user data across the entire application.

- **Graceful Error Recovery**: Custom exception handling to transform technical API errors into user-friendly notifications.

---

## 3. Technologies Used

- **React (v19)**  
  Component-based UI framework for building scalable user interfaces.

- **Vite**  
  Fast development server and optimized production builds.

- **React Router (v7)**  
  Client-side routing with nested layouts and protected routes.

- **Axios**  
  HTTP client used for all API communication with the backend.

- **Styled Components**  
  CSS-in-JS solution for scoped, reusable, and theme-aware components.

- **JWT Decode**  
  Used to extract user roles and permissions from JWT tokens.

- **Firebase Analytics**  
  Tracks user behavior and application events.

- **FontAwesome & react-icons**  
  Icon libraries used across the UI.

- **ESLint**  
  Enforces code quality and provides fast feedback during development.

- **React Helmet (v6.1.0)**  
  Used for managing the document head, ensuring dynamic titles and meta tags for better SEO and accessibility.

---

## 4. Key Features

### 4.1 Single Class Module

The Single Class module is the core functional unit of the web application, tailored for desktop management.

#### Staff Features

- Communication Hub: Create, edit, and manage announcements with real-time feedback.

- Academic Records: Full interface to record, update, and monitor student grades via the GradeSheets module.

- Directory Management: Comprehensive view of class information, including tenant details and student rosters.

- Access Control: Strict enforcement of role-based permissions, preventing unauthorized staff from performing sensitive actions.

#### Student Features

- View grades in the grade sheet.
- Access announcements related to their class.
- View class information, including staff and tenants.

---

### 4.2 Authentication & Session Management

- The application implements a robust, secure session lifecycle using a Double-Token System (Access & Refresh tokens).

- Token Persistence & Storage
  localStorage Mechanism: the web app manages session persistence via localStorage.

- Registration & Login: Upon successful signUp or login, the server returns an access_token and a refresh_token which are stored locally to maintain the session.

- The Authentication Lifecycle
  Initial Validation: On every application mount, **AuthService.forceRefresh()** is called to validate the existing session by exchanging the stored refresh_token for a fresh access_token.

- Token Decoding: The utility **decodeToken** (using jwt-decode) is used to extract user identity, permissions, and tenant details from the JWT string to hydrate the **UserContext**.

- Secure Requests: All sensitive API calls utilize **authenticatedAxios**, which automatically attaches the access_token to the Authorization header for every request.

- Automatic Session Recovery (Axios Interceptors)
  Silent Refresh: If a request fails with a 401 Unauthorized error, a custom interceptor pauses the request, attempts to refresh the tokens via the /auth/refresh endpoint, and retries the original request if successful.
  <img width="699" height="648" alt="Authenticated Client1" src="https://github.com/user-attachments/assets/cdb0890b-548e-46fd-936e-00886197d010" />
  <img width="934" height="789" alt="Authenticated Client2" src="https://github.com/user-attachments/assets/04b2200b-b43d-4868-95f3-8c33bb245d9a" />

Request Queueing: During an active refresh operation, concurrent API requests are added to a failedQueue and processed once the new token is obtained.

- Graceful Logout: If a refresh attempt fails (e.g., the refresh token is expired or invalid), the system automatically triggers a cleanup:

Removes all tokens from localStorage.

Executes the global logOut callback to clear the **UserContext** and redirect the user to the login page.

- Error Handling
  The service layer transforms standard HTTP errors into domain-specific exceptions, such as **UserExistsError** for 409 status codes during signup, to allow the UI to provide clear, actionable feedback.

 <img width="340" height="110" alt="Error" src="https://github.com/user-attachments/assets/d6c41ae3-e033-4163-bb93-1b92ea5ae819" />

User Action
↓
UI Component
↓
Service Layer
↓
Authenticated Axios
↓
Backend API

---

### 4.3 State Management

The application uses React’s native Context API for efficient global state distribution.

- **UserContext**: Serves as the "Single Source of Truth," storing user profiles, permission sets, and tenant data.

- **Reactive Updates**: UI components subscribe to the UserContext and automatically re-render when the user state or permissions change (e.g., after onboarding).

- **Local State Management**: useState and useRef are used for handling component-level UI logic, such as form inputs and step-tracking in the onboarding flow

---

## 5. System Architecture & Folder Structure

We follow a **Modular Architecture**, where the project is split into folders based on their specific purpose and responsibility.
<img width="402" height="808" alt="Structure" src="https://github.com/user-attachments/assets/85d33418-02f0-49c9-a5b2-e95f1e5d0baf" />

### 5.1 Folder Structure

```text
src/
├── context
│   └── UserContext.js        # Global user state (auth, roles, permissions)
│
├── errors
│   ├── auth.errors.js        # Authentication-related custom errors
│   └── tenant.errors.js     # Tenant and permission-related errors
│
├── lib
│   ├── authenticated-client.js  # Axios instance with auth & refresh interceptors
│   └── firebase.js              # Firebase initialization (Analytics)
│
├── services
│   ├── AuthService.js        # Authentication & session lifecycle
│   ├── TenantService.js      # Tenant & class management
│   └── AnnouncementService.js# Announcements domain logic
│
├── ui
│   ├── app
│   │   └── single-class
│   │       └── staff
│   │           ├── announcements   # Staff announcements screens
│   │           ├── assignments     # Assignments management
│   │           ├── grade-sheets    # Grade sheets & evaluations
│   │           ├── quizzes         # Quizzes creation & review
│   │           ├── students        # Students management
│   │           ├── settings        # Class settings
│   │           ├── singleclass     # Class overview & main layout
│   │           ├── common          # Shared components inside single-class module
│   │           └── notfound        # Module-level 404 handling
│   │
│   ├── common
│   │   ├── input                  # Reusable input components
│   │   ├── notice                 # Alerts, notices, banners
│   │   └── prompts                # Confirmation & action prompts
│   │
│   └── onboarding
│       ├── auth                   # Login & signup screens
│       ├── flow                   # Onboarding flow & step handling
│       └── single-class           # Class creation during onboarding
│
├── util
│   ├── auth.util.js               # Global logout & auth helpers
│   ├── time.util.js               # Relative time formatting helpers
│   └── token.util.js              # JWT decoding & permission extraction
│
├── App.jsx                        # Root application component
├── main.jsx                       # App bootstrap & providers
├── index.css                      # Global styles
```

---

## 5.2 Modules Responsibilities

- **Context Module**: Uses React Context API to provide a "single source of truth" for user data, permissions, and session status across the app.

- **Services Module**: Encapsulates all API interactions (GET, POST, PUT, DELETE) within service classes, ensuring UI components remain logic-free.

- **UI Module**: Organized into app/ for features, onboarding/ for entry flows, and common/ for reusable atoms like buttons and inputs.

- **Lib Module**: Contains core infrastructure like the **authenticated-client.js** for handled network requests and Firebase initialization.

- **Errors Module**: Centralized custom exception classes (e.g., **UserExistsError**) to map API status codes to meaningful UI actions.

- **Util Module**: Pure utility functions for data transformation, token decoding, and time formatting.

---

### 5.2.1 Service-Oriented Architecture (The API Layer)

- The Services Module serves as the bridge between the Backend and the UI. By using Class-based services, we ensure that API logic is centralized, reusable, and easy to maintain.

- Logic Isolation: UI components call methods like AuthService.login() or TenantService.deleteTenant() without knowing the endpoint URLs or header configurations.

- Error Transformation: Services catch raw Axios errors and throw custom exceptions, allowing the UI to handle specific failure cases gracefully.
  <img width="656" height="689" alt="AuthService1" src="https://github.com/user-attachments/assets/f02a0f6d-08b1-4e88-b509-b1b7c245b0d5" />
  <img width="656" height="466" alt="AuthService2" src="https://github.com/user-attachments/assets/2a408f2b-69dd-42df-8170-88d4a4d0a93d" />
  <img width="944" height="743" alt="Tenant Service" src="https://github.com/user-attachments/assets/a17712a4-6d76-4eec-9378-1bca4bf5728b" />

---

### 5.2.2 The Network Client (Authenticated Axios)

- The authenticated-client.js is the core utility for secure communication. It mimics the "Dependency Injection" feel by providing a pre-configured instance used by all services.

- Request Interceptors: Automatically injects the Authorization: Bearer <token> header into every outgoing request.

- Response Interceptors: Monitors for 401 errors to trigger the automatic token refresh flow.

### 5.2.3 State Management Flow (UserContext)

- Instead of Cubits, we use React Context. When a service (like AuthService) successfully completes a task or refreshes a token, the result is pushed to the UserContext.

- Global Access: Any component in the RouterProvider tree can access the current user state via useContext(UserContext).

- Reactive UI: When the user state is updated (e.g., after a successful onboarding), the UI automatically rebuilds to reflect new permissions or navigation paths.

---

### 6. User Roles & Permissions

- The application implements a robust Role-Based Access Control (RBAC) system. Permissions are embedded within the JWT token and extracted on the frontend using token.util.js to dynamically adjust the UI.

---

### 6.1 Staff User

A Staff User is a privileged account with access to the management dashboard. Their capabilities are defined by a granular permission system.

#### Staff Permissions:

- **Manage Tenant**: Update organization details or perform sensitive operations like deleting the tenant.

- **Manage Billing**: Access billing cycles, upgrade plans, and monitor due payments.

- **Manage Students**: Administrative control to add, edit, or remove students from the system.

- **Manage Staff**: Control over other staff members, including the ability to modify their specific permissions.

- **Manage Self Profile**: Personal account management (name, title, etc.).

- **Educator**: A specialized role allowing the creation of announcements, quizzes, assignments, and grade management.

- **Educator Permission (Special Case)**: Unlike other permissions, the Educator role is class-specific, allowing teachers to manage their specific assigned classes independently within a single organization.

Default Behavior:
Upon initial Signup, users are automatically granted Staff status with all permissions enabled by default to facilitate immediate organization setup.

### 6.2 Student User

Student accounts are restricted entities designed for consumption of educational content.

No Self-Registration: Students cannot sign up; they must be manually added by a Staff member with Manage Students permissions.

Restricted Access: Students are limited to viewing announcements, submitting assignments/quizzes, and checking their personal grades.

Class Assignment: Students are linked to specific classes within an organization tenant.

---

### 7. User Flow

The web application follows a reactive data flow to ensure session persistence and dynamic UI updates based on user roles.

App Initialization: Upon launch, the app checks localStorage for a refresh_token.

Session Restoration:

If a token exists: **_AuthService.forceRefresh()_** is called to validate the session and obtain a new access_token.

The **_UserContext_** is then hydrated with decoded user data (identity and permissions) via decodeToken().

Conditional Routing:

Authenticated: If the user has a valid tenant, they are navigated to the Staff Dashboard (/staff/announcements).

New User: If the user is authenticated but has no tenant, they are redirected to the **Onboarding Flow**.

Unauthenticated: If no tokens exist, the user is navigated to the Login page (/auth/login).

Staff Actions: Operations like creating announcements or updating grades trigger calls to the Service Layer (e.g., AnnouncementService). Upon success, the UI reflects the changes through local state updates or re-fetching data.

**_Session Expiry:_** If a 401 error occurs during any action, the Axios Interceptor attempts a background refresh. If it fails, the onLogout callback clears the UserContext and redirects the user to login.
![Data Flow](https://github.com/user-attachments/assets/1fd1d854-7acd-4ea7-8da2-96fe9bad5fdf)

---

### 8. Development & Contribution Guide

**How to get started?**

- Clone the Repository: git clone [repo-url]

- Environment Setup: Create a .env file in the root and add **_VITE_API=your_backend_url_**.

- Install Dependencies: npm install.

- Launch: npm run dev to start the Vite development server.

**_ How to locate specific logic?_**

- API Calls: Every service class (Auth, Tenant, Announcement) is located in src/services/.

- Network Interceptors: The token refresh and auto-retry logic is in src/lib/authenticated-client.js.

- UI Components: Divided into src/ui/app/ (Dashboard) and src/ui/onboarding/ (Auth/Setup).

- Global State: The UserContext.js in src/context/ manages the authenticated user's session.
