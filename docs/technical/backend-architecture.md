# Backend Architecture

# YASPO Project Documentation

## Overview

**YASPO** is a unified digital management system for educational classes, comprising three main components:

* **React-based web frontend**
* **Flutter mobile application**
* **C# / .NET backend**

The primary goal of YASPO is to streamline class administration and enhance the learning experience. It provides features such as:

* Video conferencing with robust audio controls
* Course and class management

YASPO specifically addresses common issues found in platforms like **Microsoft Teams** (e.g., accidental muting) and offers a more reliable and controlled class environment.

The system supports **two main user roles**:

* Students
* Staff

It is designed to work in both:

* **Single-class mode**
* **Multi-organization (multi-tenant) mode**

> Example: The mobile UI includes a dashboard of classes and resources.

This documentation focuses on the **backend implementation** in detail.

---

## Technologies Used

### .NET 9 (C#)

* Backend built using the **.NET platform**
* Free, cross-platform, open-source framework
* Chosen for:

  * High performance
  * Reliability
  * Rich ecosystem
* Supports modern features:

  * `async/await`
  * Memory-safe execution
  * Large standard library
* Ensures **security** and **scalability**

### MySQL

* Relational database used for persistence
* Chosen for:

  * Reliability
  * Performance
  * Scalability
* Well-suited for handling large educational datasets

### Entity Framework Core

* Used as the **Object-Relational Mapper (ORM)**
* Simplifies database access and management

Each technology was selected to fit its role:

* **.NET** → robust APIs
* **MySQL** → proven data storage

---

## Key Features

The YASPO backend is designed as a **secure, scalable, and maintainable API** serving both web and mobile clients.

It focuses on:

* Business logic
* Data integrity
* Security
* System extensibility

---

## 1. RESTful API Design

The backend exposes a set of **RESTful APIs** built using **ASP.NET Core Web API**.

Each resource is represented by a dedicated controller, such as:

* Announcements
* Assignments
* Authentication
* Users
* Tenants

### REST Principles Applied

* Clear and consistent endpoints
* Proper HTTP methods:

  * `GET`
  * `POST`
  * `PUT`
  * `DELETE`
* Standard HTTP status codes for success and error handling

This design ensures easy consumption by any client application.

---

## 2. Authentication & Authorization

The backend implements secure authentication and authorization using:

* **JWT (JSON Web Tokens)** for stateless authentication
* Access tokens attached to every protected request

### Authentication Responsibilities

* User login and token generation
* Token validation on each request
* Secure user identification without server-side sessions

### Authorization Guarantees

* Only authenticated users can access protected APIs
* Users can only perform actions allowed by their assigned role

---

## 3. Permission-Based Access Control (PBAC)

Access to API endpoints is determined by **permissions**, not roles alone.

### User Types

#### Staff

* Manage academic resources based on granted permissions
* Create, update, and delete announcements and assignments
* Perform administrative actions within the tenant

#### Student

* Read-only access to allowed resources
* View announcements, assignments, and personal academic data
* Cannot access management or administrative endpoints

### Enforcement Mechanisms

* Authorization attributes on controllers and endpoints
* Business logic validation inside the service layer

This approach prevents unauthorized operations and ensures fine-grained access control.

---

## 4. Multi-Tenancy Support

The backend supports multi-tenancy, enabling:

* Single-class tenant mode
* Organization-wide mode with multiple classes

### Key Characteristics

* Every user belongs to a specific tenant
* All data access is scoped by tenant
* Cross-tenant data access is prevented

This design allows seamless scalability without architectural changes.

---

## 5. Clean Architecture & Separation of Concerns

The backend follows **Clean Architecture**, ensuring clear responsibility boundaries.

### Architecture Layers

* **API Layer**

  * Handles HTTP requests and responses
  * Performs authorization and validation

* **Application Layer**

  * Contains business logic and use cases
  * Coordinates repositories and domain models

* **Domain Layer**

  * Defines core entities, enums, and business rules
  * Framework-independent

* **Infrastructure Layer**

  * Handles database access
  * Integrates external services

### Benefits

* Maintainability
* Testability
* Scalability
* Improved developer onboarding

---

## 6. Database Management with MySQL & EF Core

* Uses **MySQL** as the relational database
* Uses **Entity Framework Core** as the ORM

### Database Features

* Code-First approach
* Strong relational integrity via foreign keys
* Centralized database context management

---

## 7. Centralized Error Handling & Validation

The backend applies a consistent error-handling strategy:

* Custom exceptions for business rule violations
* Meaningful error messages
* Proper HTTP status codes:

  * `400 Bad Request`
  * `401 Unauthorized`
  * `403 Forbidden`
  * `404 Not Found`
  * `500 Internal Server Error`

This ensures predictable and debuggable API behavior.

---

## 8. Swagger API Documentation

The backend uses **Swagger (OpenAPI)** for documentation and testing.

### Swagger Features

* Auto-generated API documentation
* Detailed endpoint descriptions
* Request and response schemas
* Interactive API testing
* JWT authentication testing via Swagger UI

Swagger serves as the primary reference for backend API usage.

---

## 9. Scalability & Future Extensibility

The backend is designed for growth:

* Easy addition of new modules (attendance, reporting, analytics)
* Minimal coupling between layers
* Support for future integrations

This allows expansion without major refactoring.

---

## Architecture

The YASPO backend follows a **Clean / Layered Architecture**.

### Core Principles

* **Dependency Rule**: Dependencies point inward
* **Separation of Concerns**
* **Testability**
* **Scalability & Maintainability**

---

## Solution Structure

```text
YASPO-Backend
│
├── Api
├── Application
├── Application.Tests
├── Data
├── Domain
└── Infrastructure
```

---

## Project Breakdown

### 1. Api Project

**Responsibility**

* Entry point of the backend
* Handles HTTP requests and responses
* Authentication and authorization
* Routes requests to Application layer
* Swagger integration

**Key Characteristics**

* Contains Controllers only
* No business logic
* Communicates exclusively with Application layer

---

### 2. Application Project

**Responsibility**

* Contains business logic and use cases
* Enforces system behavior and rules

#### Folder Structure

```text
Application
│
├── DTOs
└── Services
```

#### DTOs

* Define data exchanged between layers
* Prevent exposing domain entities
* Validate API input/output

Examples:

* `CreateAnnouncementDto`
* `AnnouncementDto`
* `CreateAssignmentDto`

#### Services

* Implement business workflows
* Validate permissions
* Coordinate repository operations
* Depend on Domain interfaces only

---

### 3. Application.Tests Project

**Responsibility**

* Unit tests for Application layer

**Characteristics**

* Tests business logic in isolation
* Uses mocks/fakes
* Prevents regressions

---

### 4. Data Project

**Responsibility**

* Handles all database operations
* Persistence implementation layer

#### Folder Structure

```text
Data
│
├── Migrations
├── Repositories
├── AppDbContext.cs
└── AppDbContextFactory.cs
```

* **AppDbContext**: Database session & entity mapping
* **Repositories**: CRUD operations
* **Migrations**: Schema versioning

---

### 5. Domain Project

**Responsibility**

* Core business definitions
* Framework-independent

#### Folder Structure

```text
Domain
│
├── Entities
├── Enums
├── Exceptions
└── Interfaces
```

Examples:

* Entities: `User`, `Announcement`, `Assignment`, `Class`
* Enums: `UserRole`, `PermissionType`, `TenantType`
* Exceptions: `UnauthorizedActionException`, `EntityNotFoundException`

---

### 6. Infrastructure Project

**Responsibility**

* External integrations and technical services

#### Components

* **DiscordWebhookProvider**

  * Sends backend events to Discord
* **UserJwtProvider**

  * Handles JWT generation and validation

---

## User Roles and Permissions

### Staff

* Manage classes and users
* Create/edit announcements and assignments
* Grade student work
* View all class data
* Additional privileges in organization mode

### Student

* View personal class information
* Join classes
* Participate in live sessions
* No management permissions

---

## Security Model

* Permission-based authorization at API level
* Tenant-based isolation
* Tenant ID embedded in JWT
* Custom tenant filter validates data scope

This ensures:

* Secure access control
* No unauthorized or cross-tenant data access

