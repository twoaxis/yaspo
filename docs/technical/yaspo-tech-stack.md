# YASPO Tech Stack

YASPO is a full-stack application built with a **mobile-first mindset**, a **scalable backend**, and a **modern web frontend**.  
This document outlines the core technologies used across the system and why they were chosen.

---

## 🏗 Architecture Overview

YASPO follows a **client–server architecture** with three main layers:

- **Mobile App** → Flutter
- **Web App** → React (Vite)
- **Backend API** → ASP.NET (C#)

All clients communicate with the backend via HTTP APIs.

---

## 📱 Mobile Application

**Framework:** Flutter  
**Language:** Dart  

### Why Flutter?
- Single codebase for **iOS and Android**
- Team Familiarity
- Strong UI control and consistent design across platforms

---

## 🌐 Web App

**Framework:** React  
**Build Tool:** Vite  
**Language:** TypeScript / JavaScript  

### Why React + Vite?
- Team Familiarity 
- Excellent ecosystem and community
- Vite provides **extremely fast dev startup** and builds

### Why not Next.js?
The entire app is locked behind a paywall. There are no static content for SSG, neither there is need for SSR since we don't care about SEO in the web app.

---

## ⚙️ Backend

**Framework:** ASP.NET  
**Language:** C#  

### Why ASP.NET?
- Team Familiarity
- Excellent support for REST APIs
- Production-proven for large systems

### Responsibilities
- Business logic
- Database access
- API endpoints for mobile and web clients
- Security, validation, and logging

---

## 🔗 Communication

- **Protocol:** HTTP / HTTPS
- **API Style:** REST (JSON)
- **Auth:** Token-based (Access & Refresh token implicit grant direct access)

---

## 🚀 Development Philosophy

- **Clear separation of concerns**
- **Scalable by default**
- **Mobile and web clients treated as clients**
- **Backend is the single source of truth**

---

## 🧠 Summary

| Layer     | Tech Stack            |
|----------|------------------------|
| Mobile   | Flutter (Dart)         |
| Web      | React + Vite           |
| Backend  | ASP.NET (C#)           |

YASPO’s stack is designed to be **fast to develop**, **easy to maintain**, and **ready to scale**.

---



