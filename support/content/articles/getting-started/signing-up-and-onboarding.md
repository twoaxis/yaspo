# Signing Up and Onboarding

Getting started with Yaspo is quick and easy. This guide will walk you through the process of creating your account, logging in, and completing the onboarding flow to set up your profile and workspace.

## 1. Creating an Account

1. Navigate to the **Yaspo Login Page** (`/auth/login`).
2. If you don't have an account, click on the **Sign Up** link to be redirected to `/auth/signup`.
3. Fill in your required credentials (e.g., Email, Password) and submit the form.
4. Verify your email if requested.

## 2. The Onboarding Flow

Once you have successfully logged in for the first time, you will be automatically redirected to the **Onboarding Flow** (`/onboarding/`). 

Because Yaspo serves multiple types of users, this step is crucial for customizing your experience.

### Selecting Your Role
You will be asked to select your primary role:
- **Staff (Educator/Admin)**: Choose this if you are a teacher, professor, or school administrator.
- **Student**: Choose this if you are enrolling in classes to learn.

### Selecting Your Tenant Type
If you are an Educator or Administrator, you will need to choose the structure of your educational environment:
- **Single Class**: Ideal for independent tutors or instructors managing exactly one class. It offers a simplified dashboard focused on your direct roster.
- **Organization**: Ideal for schools or larger institutions. This setup allows you to create multiple classes, manage a staff directory, and oversee broad billing and tenant settings.

### Profile Setup
Finally, you will be prompted to enter basic profile details such as your full name and display preferences.

## 3. Accessing Your Dashboard

After completing onboarding, Yaspo will automatically redirect you to your personalized dashboard:
- **Organization Staff**: Redirected to `/staff/classes` to view the master list of all classes.
- **Single-Class Staff**: Redirected directly to `/staff/announcements` for your specific class.
- **Students**: Redirected to `/student/classes` (if part of an organization) or their primary class hub.

If you ever need to log in again, simply visit `/auth/login`. Yaspo remembers your setup and will route you appropriately!
