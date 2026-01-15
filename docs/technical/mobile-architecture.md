# Mobile Architecture
Mobile Architecture:

1. Project Overview

Yaspo is a Flutter-based mobile application designed to manage educational classes, staff, and students efficiently. The app follows a Modular architecture and clean design principles to provide a scalable, maintainable, and secure system.

Yaspo currently includes a Single Class module that allows staff to manage announcements, student grades, and class information, while students can view their grades and announcements.

The application ensures smooth user sessions using Hive for token storage and Cubit/Bloc for state management.


2. Purpose

The primary purpose of Yaspo is to provide a digital management solution for educational classes, offering:

⦁	Role-based access control for staff with permission restrictions.

⦁	Persistent authentication using Hive for access and refresh tokens.

⦁	Dynamic UI updates using Cubit and BlocBuilder.

⦁	A modular design for easy feature expansion (e.g., multi-class or organization-wide modules).


3. Technologies Used

⦁	Flutter & Dart: Core framework and language for cross-platform mobile development.

⦁	Hive: Local storage for access tokens and refresh tokens to maintain user sessions.

⦁	Cubit / BlocBuilder: State management for reactive UI updates and persistent user data.

⦁	Modular Architecture: Organizes the app into independent modules for scalability and maintainability.

⦁	setState: Handles local UI updates in individual widgets.

⦁	Dependency Injection (GetIt): Provides loosely coupled services and enables testing with mocks.


4. Key Features

4.1 Single Class Module

The Single Class module is the main feature currently implemented:

Staff Features

⦁	Create and manage announcements.

⦁	Record and update student grades.

⦁	View class information including tenants and student lists.

⦁	Permissions are role-based, restricting staff from unauthorized actions.

Student Features

⦁	View grades in the grade sheet.

⦁	Access announcements relevant to their class.

⦁	See class information including staff and tenants.


4.2 Authentication & Session Management

⦁	Tokens are stored securely using Hive.

⦁	App checks tokens at startup to determine whether the user is logged in.

⦁	Supports automatic login if tokens are valid.


4.3 State Management

⦁	UserCubit stores user data, permissions, and tenant information.

⦁	BlocBuilder rebuilds the UI dynamically based on Cubit state changes.

⦁	setState handles local UI updates for immediate feedback.


5. System Architecture & Folder Structure

Yaspo follows Modular architecture with Clean Architecture principles. Each layer has a distinct responsibility, ensuring maintainability and scalability.

5.1 Folder Structure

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
│   │       └── student    # Student screens (grades, announcements, class info)
│   ├── onboarding         # Authentication (login, signup, onboarding, notifications, tenant)
│   └── common             # Reusable components across screens
├── util            # Utility functions
├── values          # Constant values
├── firebase_options.dart
└── main.dart

5.2 Layer Responsibilities

⦁	Abstract Layer: Abstract service classes for dependency injection and mocking in tests.

⦁	Core Layer: API URLs, HTTP request utilities, token validation.

⦁	Cubit Layer: Holds app state, including user info, permissions, and tenant data.

⦁	Enums: Defines roles, permissions, and tenants.

⦁	Exceptions: Handles API errors and provides messages to the UI.

⦁	Model Layer: Converts API responses into Dart objects.

⦁	Services Layer: Implements actual API requests (GET, POST, PUT).

⦁	UI Layer: Contains modules for Single Class, Onboarding, and common reusable widgets.

⦁	Theme: Manages app colors, typography, and consistent styling.

⦁	Util & Values: Utility functions and constants used across the app.


6. User Roles & Permissions

Staff

⦁	Each staff member has specific permissions for announcements, grades, and class info.

⦁	Restricted from performing actions outside their allowed permissions.

Students

⦁	Can view grades, announcements, and class information.

⦁	Cannot modify any data.

⦁	Permissions are enforced using UserCubit, ensuring secure access control throughout the app.


7. User Flow

⦁	App launches → checks Hive for saved tokens.

⦁	If tokens exist → UserCubit retrieves user info and permissions → navigates to Single Class module.

⦁	If no tokens → navigates to AuthenticationModule for login/signup.

⦁	Staff actions (announcements, grade updates) → Cubit updates → UI rebuilt using BlocBuilder.

⦁	Student actions (view grades, announcements) → UI displays data from Cubit state.

