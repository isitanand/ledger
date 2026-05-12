# Ledger

A professional job and internship application tracker built with Flutter and Supabase, designed to help users manage their career search journey with ease.

## 🚀 Features

- **User Authentication**: Secure user signup and login powered by Supabase Auth.
- **Application Management**: Full CRUD operations for job and internship applications (add, edit, list, delete).
- **Dashboard**: A centralized overview of application metrics and current search status.
- **Status Tracking**: Monitor applications through key stages: `Applied`, `Interview`, `Offer`, and `Rejected`.
- **Detailed Notes**: Keep track of interview details, company research, or specific follow-up actions for each entry.
- **Temporal Logic**: Advanced domain modules for tracking application timelines and status consequences.

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (v3.10.4+)
- **Language**: [Dart](https://dart.dev/)
- **Backend**: [Supabase](https://supabase.com/) (PostgreSQL + Auth)
- **Key Packages**:
  - `supabase_flutter`: For seamless integration with Supabase backend.
  - `cupertino_icons`: For high-quality iOS-style iconography.
  - `flutter_lints`: Ensuring clean and consistent code standards.

## 📸 Screenshots

*(Screenshots will be added soon)*

| Dashboard | Application List | Add Application |
| :---: | :---: | :---: |
| [Placeholder] | [Placeholder] | [Placeholder] |

## 🏁 Getting Started

### Prerequisites

- Flutter SDK (v3.10.4 or higher)
- A Supabase project

### Setup Instructions

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/isitanand/ledger.git
    cd ledger
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Supabase Configuration**:
    - Create a new project on [Supabase](https://supabase.com/).
    - Run the provided `supabase_schema.sql` in your Supabase SQL Editor to set up the necessary tables and constraints.
    - Update `lib/core/config/supabase_config.dart` with your Supabase URL and Anon Key.

4.  **Run the app**:
    ```bash
    flutter run
    ```

## 📂 Project Structure

The project follows a modular architecture inspired by Clean Architecture principles:

- `lib/core`: Contains domain models, business logic (domain), services, and global configuration.
- `lib/infrastructure`: Implementation layer for data sources and repositories (Supabase interaction).
- `lib/models`: Data entities and serialization logic.
- `lib/presentation`: ViewModels for state management and reusable UI widgets.
- `lib/screens`: Main UI pages and layout definitions.

## ⚙️ How It Works

- **Architecture**: Ledger uses a **ViewModel-based (MVVM)** approach. The UI (`screens`) observes state changes in `ViewModels`, which in turn interact with `Repositories`.
- **Data Flow**: User actions in the UI trigger methods in the ViewModels. ViewModels call Repository methods that perform asynchronous operations with Supabase.
- **Domain Logic**: The `core/domain` layer contains unique modules like `temporal_physics.dart` and `status_consequences.dart` that handle complex logic related to application timelines and the implications of status changes.

## 📄 License

MIT License

Copyright (c) 2026 isitanand

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
