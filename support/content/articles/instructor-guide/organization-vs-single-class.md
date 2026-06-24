# Organization vs. Single Class Tenants

Yaspo is built on a multi-tenant architecture designed to serve two distinct use cases. Understanding the difference between an **Organization** and a **Single Class** tenant is crucial for managing your workspace effectively.

## 1. Single-Class Tenant

The Single-Class tenant is built for speed and simplicity. It is perfect for independent tutors, freelance instructors, or anyone teaching a standalone cohort.

### Key Characteristics:
- **No Hierarchical Overhead**: You skip the master "Classes Dashboard" and land straight into your specific class hub.
- **No Co-Educators**: The environment assumes you are the sole instructor.
- **Simplified Roster**: You invite students directly to the class rather than an overarching directory.
- **Billing**: Billing (if applicable) is usually tied to your individual account limits rather than a broad organizational subscription.

## 2. Organization Tenant

The Organization tenant is designed for schools, universities, or larger tutoring businesses. It provides a robust administrative layer on top of the standard classroom features.

### Key Characteristics:
- **Multiple Classes**: You can create, archive, and manage dozens of concurrent classes from a central hub (`/staff/classes`).
- **Staff Directory**: You can invite other educators or administrators (`/staff/staff`) and assign them to specific classes.
- **Centralized Student Roster**: Students are invited to the *Organization* first (`/staff/students`). From there, they can be assigned to (or enroll in) specific classes.
- **Tenant & Billing Settings**: Organization Admins have access to a global settings panel (`/staff/settings`) where they can manage Stripe subscriptions, update organizational branding, and configure global API keys (like Discord webhooks).

## Can I switch?
Currently, your tenant type is locked in during the initial onboarding flow (`/onboarding`). If you need to upgrade a Single-Class account to an Organization, please contact Yaspo support.
