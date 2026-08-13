# Track 2 Student CRUD

A Student Management CRUD application built with Spring Boot, Vue, Vuetify, and PostgreSQL. It supports secure login plus creating, viewing, editing, searching, and deleting student records.

## Technologies

- Spring Boot, Spring Security, JPA/Hibernate, and JWT
- Vue.js and Vuetify
- PostgreSQL, with H2 local fallback
- OpenAPI/Swagger, Docker Compose, and GitHub Actions

## Start the application

The application source is in the [`track2-student-crud`](./track2-student-crud) folder.

```powershell
cd track2-student-crud
.\start.ps1
```

Or double-click `track2-student-crud\\start.bat` in File Explorer.

Open `http://localhost:5173` and sign in with:

- Username: `admin`
- Password: `admin123`

When PostgreSQL is unavailable, the app automatically uses a local H2 database so CRUD features still work.

For setup details, API endpoints, and mobile instructions, read the [full project README](./track2-student-crud/README.md).
