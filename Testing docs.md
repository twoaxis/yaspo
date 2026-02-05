# Testing Documentation

## 1. Testing Overview

This document defines the **Manual Testing Process** for **YASPO** project.
It applies to the **YASPO full stack system**, including:

* Frontend (Web & Mobile UI)
* Backend (APIs, business logic)
* Authentication & authorization flows

The testing process is **fully manual**, focusing on validating system behavior from a real user and system perspective.

---

## 2. Purpose

The purpose of manual testing in YASPO is to:

* Validate that the system behaves as intended according to requirements
* Verify role-based access and permissions
* Detect functional and logical issues before push the project to production


---

## 3. Manual Testing Methodolgy

Testing in YASPO used **black-box and white-box manual testing approach**:

* The system is tested like the stackholder/stuff would use it
* API behavior is validated by verifying request structure (parameters, header, request method), response correctness, and enforced access rules
* UI behavior is validated by manually executing user journeys and confirming visual and functional results
* By depending on the source code, the functionality is checked to verify the correct functionality

The focus is on **The system does the right things** and **The system does the things right**.

---

## 4. Manual Test Types

### 4.1 Functional Testing

Validates that each feature works as expected.

Examples:

* User login and logout
* Token expiration and renewal behavior
* Creating and viewing announcements
* Viewing and updating grades

---

### 4.2 Role & Permission Testing

Ensures access control rules are correctly enforced.

Validated scenarios:

* Staff users can access administrative features
* Unprivileged staff cannot access unauthorized actions
* Students only access student features

---

### 4.3 UI Behavior Testing

Validates frontend behavior across screens and pages.

Checked aspects:

* Conditional rendering based on role
* Error messages, false set states and empty states
* Navigation correctness

---

### 4.4 API Testing

Backend endpoints are manually tested to verify:

* Correct request handling
* Proper validation and error responses
* Authorization and correct permission management

---

### 4.5 End-to-End Flow Testing

Validates complete user journeys across frontend and backend.

Examples:

* Application startup → authentication → dashboard
* Staff creating announcements → student viewing them
* Signup → create class → dashboard
* Grade updates reflected correctly for students

---


## 5. Authentication & Session Testing

Manually validated behaviors:

* Login with valid and invalid credentials
* Access token expiration behavior
* Refresh token flow
* Automatic session restoration and secure storage
* Logout, session cleanup and secure session management

---

## 6. Role-Based Access Validation

### Staff Users

Validated permissions:

* Manage Tenant
* Manage Billing
* Manage Students
* Manage Staff
* Educator

Validation examples:

* Staff without Educator permission cannot assign grades
* Staff without Manage Students cannot add or remove students

---

### Student Users

Validated behaviors:

* Can only view allowed class data
* Cannot access stuff endpoints
* Cannot perform write operations

---

## 7. Error & Edge Case Testing

Manually tested scenarios include:

* Unauthorized access attempts
* Invalid input handling
* Empty data states
* Network failure scenarios

---

## 8. Continuous Validation During Development

Validation activities include:

* All critical flows are manually validated
* Role and permission checks are re-tested
* Regression scenarios are executed

A release is approved only after manual validation passes.

---

## 9. Benefits

* Clear understanding of real system behavior
* Validation of frontend and backend integration
* Detection of real-world issues

---

## 10. Summary

The Manual Testing Process for YASPO:

* Covers frontend, backend, and APIs
* Focuses on real user and system behavior
* Ensures correctness, security, and stability
