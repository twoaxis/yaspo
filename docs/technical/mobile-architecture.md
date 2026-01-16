# Mobile Architecture
## 1. Project Overview

**Yaspo** is a Flutter-based mobile application designed to manage educational classes, staff, and students efficiently.  
The app follows a **Modular architecture** and clean design principles to provide a scalable, maintainable, and secure system.

Yaspo currently includes a **Single Class module** that allows staff to manage announcements, student grades, and class information, while students can view their grades and announcements.

The application ensures smooth user sessions using **Hive** for token storage and **Cubit / Bloc** for state management.

---
## 2. Purpose

The primary purpose of Yaspo is to provide a **digital management solution for educational classes**, offering:

- Role-based access control for staff with permission restrictions.
- Persistent authentication using Hive for access and refresh tokens.
- Dynamic UI updates using Cubit and BlocBuilder.
- A modular design that allows easy feature expansion (e.g., multi-class or organization-wide modules).

---

## 3. Technologies Used

- **Flutter & Dart**  
  Core framework and programming language for cross-platform mobile development.

- **Hive**  
  Local storage used to save access tokens and refresh tokens, enabling persistent user sessions.

- **Cubit / BlocBuilder**  
  State management solution for reactive UI updates and maintaining application state.

- **Modular Architecture**  
  Organizes the application into independent modules for better scalability and maintainability.

- **setState**  
  Handles local UI updates inside individual widgets.

- **Dependency Injection (GetIt)**  
  Provides loosely coupled services and enables easy mocking for testing.

---

## 4. Key Features

### 4.1 Single Class Module

The **Single Class module** is the main feature currently implemented.

#### Staff Features
- Create and manage announcements.
- Record and update student grades.
- View class information, including tenants and student lists.
- Role-based permissions restrict staff from unauthorized actions.

#### Student Features
- View grades in the grade sheet.
- Access announcements related to their class.
- View class information, including staff and tenants.

---

### 4.2 Authentication & Session Management

- Tokens are stored securely using Hive.
- The app checks tokens at startup to determine login status.
- Supports automatic login when valid tokens are available.

---

### 4.3 State Management

- `UserCubit` stores user data, permissions, and tenant information.
- `BlocBuilder` rebuilds the UI dynamically based on Cubit state changes.
- `setState` is used for immediate, local UI updates.

---

## 5. System Architecture & Folder Structure

Yaspo follows **Modular Architecture** combined with **Clean Architecture principles**.  
Each layer has a clear responsibility, ensuring maintainability and scalability.

---

### 5.1 Project Folder Structure

![Yaspo Project Folder Structure](images/project-module.png)
