# Track 2 Student CRUD

A portable Java Enterprise Stack CRUD starter built around a **Student Management** use case.

## Technology mapping

- **Spring Boot** — REST backend
- **Spring Security** — stateless JWT authentication
- **JPA / Hibernate** — persistence layer
- **PostgreSQL** — primary database
- **OpenAPI / Swagger** — interactive API documentation
- **Vue.js** — web frontend
- **Vuetify** — Material Design UI components
- **Flutter** — optional cross-platform mobile client using the same REST API
- **GitHub Actions** — backend and frontend build checks

The repository intentionally uses a **modular monolith** instead of microservices because this is a simple CRUD project. That keeps it easy to understand, install, demonstrate, and extend later.

## Features

### Technologies used

- Spring Boot, Spring Security, JPA/Hibernate, and JWT for the REST API
- Vue.js and Vuetify for the web interface
- PostgreSQL for production, with H2 as an automatic local fallback
- OpenAPI/Swagger, Flutter, Docker Compose, and GitHub Actions

- Login with JWT-protected REST endpoints
- Create, read, update, delete students
- Search students
- Student statistics endpoint for a small analytics dashboard
- Validation and duplicate protection for student number/email
- Swagger UI
- Responsive Vuetify frontend
- Flutter mobile CRUD starter
- PostgreSQL Docker Compose setup
- Windows PowerShell helper scripts
- Backend integration tests and frontend production build validation

## Default development credentials

- Username: `admin`
- Password: `admin123`

Change these through environment variables before using the project outside a classroom/demo environment.

## Quick start on Windows

### Requirements

Install:

1. **Java 21 LTS**
2. **Node.js 20+**
3. **Maven 3.9+**
4. **Docker Desktop** (recommended for PostgreSQL) OR PostgreSQL 16+
5. **Git**
6. **Flutter SDK** only if you want to run the mobile client

Maven is optional when the included `apache-maven-*` folder is kept beside the project.

### 1. Clone the repository

```powershell
git clone YOUR_GITHUB_REPOSITORY_URL
cd track2-student-crud
```

### 2. Start the complete app

Double-click `start.bat`, or run:

```powershell
.\start.ps1
```

This starts the backend and frontend together. If PostgreSQL is unavailable, it automatically uses a local H2 database, so all student CRUD features still work. Open `http://localhost:5173` and sign in with `admin / admin123`.

### 3. Optional: start PostgreSQL

```powershell
Copy-Item .env.example .env
docker compose up -d postgres
```

If PostgreSQL is already installed locally, create a database named `track2_crud` and update the backend environment variables as needed.

### 4. Start the backend manually

Open PowerShell terminal 1:

```powershell
cd backend
mvn spring-boot:run
```

Backend: `http://localhost:8080`

Swagger UI: `http://localhost:8080/swagger-ui.html`

### 5. Start the web frontend manually

Open PowerShell terminal 2:

```powershell
cd frontend
npm install
npm run dev
```

Frontend: `http://localhost:5173`

Login with `admin / admin123`.


### One-command dependency/setup helper (Windows)

After installing Java, Maven, Node.js, Git, and optionally Docker Desktop, you can run:

```powershell
.\scripts\setup-windows.ps1
```

Then start the backend and frontend in separate terminals with the helper scripts.

## Run the Flutter mobile app

```powershell
cd mobile
flutter create .
flutter pub get
flutter run
```

For an Android emulator, the default backend URL is `http://10.0.2.2:8080`.
For a physical Android phone, change `ApiService.baseUrl` in `mobile/lib/api_service.dart` to your PC's LAN IP, for example `http://192.168.1.20:8080`. The phone and PC must be on the same network.

## Environment variables

Backend defaults can be overridden:

```text
DB_URL=jdbc:postgresql://localhost:5432/track2_crud
DB_USERNAME=track2_user
DB_PASSWORD=track2_password
APP_ADMIN_USERNAME=admin
APP_ADMIN_PASSWORD=admin123
JWT_SECRET=change-this-development-secret-32chars-minimum
```

## Useful API endpoints

- `POST /api/auth/login` — login and receive JWT
- `GET /api/students` — list/search students
- `GET /api/students/{id}` — get one student
- `POST /api/students` — create
- `PUT /api/students/{id}` — update
- `DELETE /api/students/{id}` — delete
- `GET /api/students/stats` — basic analytics
- `GET /api/health` — health check

Except for login, health, and Swagger documentation, API endpoints require:

```text
Authorization: Bearer <token>
```

## Verification

Backend:

```powershell
cd backend
mvn test
```

Frontend:

```powershell
cd frontend
npm install
npm run build
```

## Installing on another PC

You do **not** need to copy project folders manually once this is on GitHub. On another PC:

```powershell
git clone YOUR_GITHUB_REPOSITORY_URL
cd track2-student-crud
Copy-Item .env.example .env
docker compose up -d postgres
```

Then run the backend and frontend commands shown above.

## Suggested next upgrades

The current app deliberately keeps advanced features small. After the CRUD is accepted, you can extend it with:

- QR attendance module
- asynchronous notification processing
- email/push notification service
- richer analytics dashboard
- audit logs and role-based users
- microservice split only when the project becomes large enough to justify it
