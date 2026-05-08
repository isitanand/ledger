# Ledger

**A Production-Grade Application Tracking System (ATS) for Students & Engineers**

Ledger is a disciplined, minimalism-first Flutter application designed to solve the chaos of internship and job hunting. It serves as a "Single Source of Truth" for an applicant's pipeline, replacing scattered spreadsheets and mental notes with a structured, reliable mobile tool.

## Project Philosophy

This repository is **not a prototype**. It is built with valid production constraints:

1.  **Engineering Completeness**: Full authentication flows, secure remote storage, and robust error handling from Day 1.
2.  **Clean Architecture**: Strict separation of concerns (UI ↔ Domain ↔ Data) ensures the codebase is testable and scalable.
3.  **Data Sovereignty**: Implements logic-layer and database-layer security (RLS) to guarantee complete data isolation between users.
4.  **No Fluff**: We strictly reject "nice-to-have" features (animations, social, AI) to focus entirely on core utility and stability.

## Architecture Overview

The project adheres to a clean, layered architecture:

*   **`lib/core`**: Configuration and foundational services (Auth, Supabase Clients).
*   **`lib/models`**: Pure Dart data classes defining the domain entities (`ApplicationModel`).
    *   *Note: "Applications" here is a generic domain term for any time-bound professional candidacy (Internship, Full-time, Contract).*
*   **`lib/services`**: The Repository layer. Handles data fetching and persistence, abstracting the backend interaction from the UI.
*   **`lib/screens`**: Presentation layer. Built with Flutter Material 3, focusing on state-driven UI updates without business logic coupling.

## Technology Stack

*   **Frontend**: Flutter (Mobile First)
*   **Backend**: Supabase (PostgreSQL + GoTrue Auth)
*   **Security**: PostgreSQL Row Level Security (RLS)
*   **State Management**: `ValueNotifier` / `SetState` (Minimalist, Native approach) - *Chosen to avoid unnecessary boilerplate for this specific scope.*

## Key Security Features

*   **Row Level Security (RLS)**: The database engine enforces data isolation. Even if the client code were compromised or buggy, a user physically cannot read or write another user’s records.
*   **Session Persistence**: Secure, token-based authentication handled via Supabase Auth.

## Getting Started

1.  **Clone the Repository**
2.  **Configure Backend**:
    *   Update `lib/core/config/supabase_config.dart` with your Supabase credentials.
    *   Execute `supabase_schema.sql` in your database dashboard to enforce the schema and security policies.
3.  **Run**:
    ```bash
    flutter pub get
    flutter run
    ```

---
*Built as a reference implementation for clean, constraint-based software development.*
