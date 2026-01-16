# Mobile Architecture

## 1. Project Overview

YASPO is a full-stack application built with a **mobile-first mindset**, a **scalable backend**, and a **modern web frontend**.
This document outlines the core technologies used across the system and why they were chosen.

---

## 2. Purpose

The primary purpose of Yaspo is to provide a **digital management solution for educational classes**, offering:

* **Role-based access control** for staff with permission restrictions.
* **Persistent authentication** using Hive for access and refresh tokens.
* **Dynamic UI updates** using Cubit and BlocBuilder.
* A **modular design** for easy feature expansion (e.g., multi-class or organization-wide modules).

---

## 3. Technologies Used

* **Flutter & Dart**
  Core framework and language for cross-platform mobile development.

* **Hive**
  Local storage for access tokens and refresh tokens to maintain user sessions.

* **Cubit / BlocBuilder**
  State management for reactive UI updates and persistent user data.

* **Modular Architecture**
  Organizes the app into independent modules for scalability and maintainability.

* **setState**
  Handles local UI updates in individual widgets.

* **Dependency Injection (GetIt)**
  Provides loosely coupled services and enables testing with mocks.

* **Mocks**
  Mock implementations of abstract services used for testing without relying on real APIs or databases.

* **Firebase**
  Used for **Firebase Cloud Messaging (FCM)** notifications and **Firebase Analytics** to track app events.

---

## 4. Key Features

### 4.1 Single Class Module

The **Single Class module** is the main feature currently implemented.

#### Staff Features

* Create and manage announcements.
* Record and update student grades.
* View class information, including tenants and student lists.
* Role-based permissions restrict staff from unauthorized actions.

#### Student Features

* View grades in the grade sheet.
* Access announcements related to their class.
* View class information, including staff and tenants.

---

4.2 Authentication & Session Management

* Tokens are stored using Hive.

* When the user logs in or signs up, the access token and refresh token are saved in Hive.

* The access token is used to make API requests and expires after 10 minutes.

* When the access token expires, a request is made using the refresh token to obtain a new access token.

* The app checks tokens at startup to determine login status and supports automatic login if tokens are valid.
<img width="645" height="697" alt="Screenshot 2026-01-16 171854" src="https://github.com/user-attachments/assets/b9e9d5e7-f971-44c5-9808-d1a80c3f862b" />

---

### 4.3 State Management

* `UserCubit` stores user data, permissions, and tenant information.
* `BlocBuilder` rebuilds the UI dynamically based on Cubit state changes.
* `setState` is used for immediate, local UI updates.

---

## 5. System Architecture & Folder Structure

Yaspo follows **Modular Architecture** combined with **Clean Architecture principles**. Each module has a clear responsibility, ensuring maintainability and scalability.

### 5.1 Folder Structure

```text
lib/
├── abstract        # Abstract API services for dependency injection and testing
├── core            # Base API URLs, request utilities, token validation
├── cubit           # State management using Cubits
├── enums           # User roles, permissions, tenants
├── exceptions      # API error handling and custom exceptions
├── helpers         # Helper functions and utilities
├── model           # Models for API response data
├── services        # Remote API services implementing abstract classes
├── theme           # Color schemes and styles
├── ui              # User interface
│   ├── app
│   │   └── single-class
│   │       ├── staff      # Staff screens (announcements, grade sheet, class info)
│   │       └── student    # Student screens (grades, announcements, assignments)
│   ├── onboarding         # Authentication (login, signup, onboarding, tenant)
│   └── common             # Reusable components across screens
├── util            # Utility functions
├── values          # Constant values
├── firebase_options.dart
└── main.dart
```

### 5.2 Modules Responsibilities

* **Abstract Module**: Abstract service classes for dependency injection and mocking in tests.
* **Core Module**: API URLs, HTTP request utilities, token validation.
* **Cubit Module**: Holds app state, including user info, permissions, and tenant data.
* **Enums**: Defines roles, permissions, and tenants.
* **Exceptions**: Handles API errors and provides messages to the UI.
* **Model Module**: Converts API responses into Dart objects.
* **Services Module**: Implements actual API requests (GET, POST, PUT).
* **UI Module**: Contains modules for Single Class, Onboarding, and common reusable widgets.
* **Theme**: Manages app colors, typography, and consistent styling.
* **Util & Values**: Utility functions and constants used across the app.

### 5.2.1 Abstract Service Module   
The **Abstract Service Module** defines the base contract for all API services in the application.  
It enables the application to switch between **Remote Services** and **Mock Services** without impacting the UI or business logic.

This module uses **GetIt** for dependency injection so that services can be accessed from `main.dart` and the UI layer without exposing their concrete implementations.

<img width="600" height="488" alt="Screenshot 2026-01-16 175333" src="https://github.com/user-attachments/assets/5a705057-6346-4be5-a7e7-5c59192b4005" />   


<img width="670" height="340" alt="Screenshot 2026-01-16 154345" src="https://github.com/user-attachments/assets/3a9e5e61-66d4-40a2-b506-59ba885ded05" />

---

## 5.2.1.1 Remote Services

Remote Services are responsible for communicating with real backend APIs.  
They implement the abstract service contract and contain the actual network logic used in production environments.

Remote Services act as the primary data source for the application when connected to live backend systems.   


<img width="513" height="549" alt="Screenshot 2026-01-16 184631" src="https://github.com/user-attachments/assets/9f91c799-36e5-49c3-800c-91a0abb3d98e" />

---

### Remote Services in main.dart

In `main.dart`, Remote Services are registered using **GetIt** as application-wide dependencies.  
Only the abstract service type is exposed, while the concrete remote implementation remains hidden.

This ensures:
- Centralized dependency configuration
- Easy replacement of service implementations
- No direct dependency between the UI and remote service classes
  
  
<img width="685" height="286" alt="Screenshot 2026-01-16 184001" src="https://github.com/user-attachments/assets/64494db1-07c8-4454-8668-d7a50bb2dfdc" />

---

### Remote Services in UI Module

The UI Module accesses services through **GetIt** using the abstract service interface.  
The UI does not depend on the remote service implementation and remains unaware of how or where the data is fetched.

This approach:
- Keeps UI components clean and focused on presentation
- Supports future changes without UI refactoring
- Follows dependency inversion principles  

  
<img width="651" height="511" alt="Screenshot 2026-01-16 183948" src="https://github.com/user-attachments/assets/5a3ecc4a-d66c-49ac-b6d1-36c2cb76c2d8" />

---

## 5.2.1.2 Mock Services

Mock Services are used exclusively for **ui testing**.  
They implement the same abstract service contract as Remote Services but do not perform real network operations.

Instead, Mock Services return predefined responses to simulate different scenarios.  

<img width="386" height="466" alt="Screenshot 2026-01-16 184857" src="https://github.com/user-attachments/assets/b34d6323-35b0-4a19-9c40-8f75de627965" />

---

### Mock Services in Unit Testing

Mock Services are registered in place of Remote Services during unit tests.  
This allows tests to validate application behavior without relying on backend availability.

Mock Services are used to cover:
- Successful responses
- Failure scenarios
- Error handling logic
- Edge cases and invalid inputs

By using Mock Services, unit tests remain fast, deterministic, and isolated from external dependencies.   

<img width="622" height="745" alt="Screenshot 2026-01-16 185016" src="https://github.com/user-attachments/assets/530a5f2d-09b4-4cc3-a5e8-d7b800f20c4e" />

---

## 6. User Roles & Permissions

### 6.1 Staff User

A **Staff User** is a privileged user with elevated access and a configurable **permission system**. Each permission defines a specific scope of control within an organization tenant.

#### Staff Permissions

* **Manage Tenant**
  Ability to update tenant details (such as the tenant name) or delete a tenant.

* **Manage Billing**
  Ability to view and manage billing settings, including upgrading plans and reviewing due bills.

* **Manage Students**
  Ability to add, edit, or delete students, and assign them to classes within the organization.

* **Manage Staff**
  Ability to add, edit, or delete staff members and configure their permissions.

* **Manage Self Profile**
  Ability to manage personal profile information such as name, job title, and other self-related details.

* **Educator**
  A teacher or professor role with the ability to post announcements, create assignments and quizzes, and assign grades.

This permission system enables **fine-grained access control** and is **expandable**, allowing the platform to support many job roles with different responsibilities.

> **Educator Permission (Special Case)**
> The **Educator** permission is the only permission that is **class-specific** within an organization tenant. Each class can have its own educator, independent of other classes in the same tenant.

#### Default Behavior

* When a user signs up, they are **automatically assigned as a Staff User with all permissions enabled** by default.
<img width="241" height="234" alt="Screenshot 2026-01-16 154434" src="https://github.com/user-attachments/assets/9ee44639-4fe1-4af8-90be-ac188e2f0552" />

---

### 6.2 Student User

A student user represents a student. They do not sign up and must be added manually by a staff member with the Manage Students permission.

Students do not have any administrative powers. They do student-specific tasks like submitting quizzes, assignments and seeing their grades from grade sheets.

Students can be added to specific classes in an organization tenant.

---

## 7. User Flow

1. App launches → checks Hive for saved tokens.
2. If tokens exist → `UserCubit` retrieves user info and permissions → navigates to the **Single Class module**.
3. If no tokens → navigates to the **Authentication module** (login / signup).
4. Staff actions (announcements, grade updates) → Cubit state updates → UI rebuilt using `BlocBuilder`.
5. Student actions (view grades, announcements) → UI displays data from Cubit state.
