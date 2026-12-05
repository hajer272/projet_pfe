# 🏥 Healthcare Management Platform (PFE)

A full-stack healthcare management mobile application designed to connect **patients**, **doctors**, and **receptionists**, built with **Flutter** on the frontend and **Strapi (Node.js + SQLite)** on the backend.

---

## ✨ Key Features

- **Multi-Role System:** Dedicated workflows and access for **Patients**, **Doctors**, and **Receptionists**.
- **Online Payments:** Integrated card payment workflow using **Stripe** (Test Mode).
- **Real-Time Appointment Tracking:** Live countdown timer, payment status badges, and cancellation handling.
- **Medical Specialties & Departments:** Structured linking between medical categories/specialties, doctors, and receptionists.
- **Agendas & Scheduling:** Doctor agenda management and patient-doctor relation handling.
- **Profiles & Statistics:** User profile management and activity statistics endpoints.
- **REST API Backend:** Powered by Strapi headless CMS with database migrations and validation/test scripts (JavaScript & Python).

---

## 🛠️ Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Frontend (Mobile/Web)** | Flutter, Dart |
| **Backend (REST API)** | Strapi, Node.js, JavaScript |
| **Payments** | Stripe |
| **Database** | SQLite |
| **Testing & Scripts** | JavaScript (Node.js), Python |

---

## 📁 Project Structure

```text
├── frontend/     # Flutter cross-platform application (lib/, assets/, test/, pubspec.yaml)
└── backend/      # Strapi Node.js backend, database migrations, config, and API scripts
```

---

## 🚀 Getting Started

### 1. Backend Setup (Strapi)
```bash
cd backend
cp .env.example .env
npm install
npm run develop
```
> Configure your environment variables in `.env` based on `.env.example` before starting the server.

### 2. Frontend Setup (Flutter)
```bash
cd frontend
flutter pub get
flutter run
```

---

## 📱 App Screenshots

<p align="center">
  <img src="https://github.com/user-attachments/assets/d8f9f06d-6c88-44a3-8829-7baf67845723" width="240" alt="Appointments screen" />
  <img src="https://github.com/user-attachments/assets/b3c52017-d212-4075-83e0-84ac7d271908" width="240" alt="Stripe payment screen" />
  <img src="https://github.com/user-attachments/assets/9da2bbfa-f42e-487d-9377-e33e1fc8d8a6" width="240" alt="Sign up screen" />
</p>

---

## 👩‍💻 Author

**Hajer Grine**  
- GitHub: [github.com/hajer272](https://github.com/hajer272)
