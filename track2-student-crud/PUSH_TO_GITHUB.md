# Push This Project to GitHub

Recommended repository name: `Track2-Student-CRUD`

## Option A — Starting from the source ZIP

1. Create a **new empty repository** on GitHub. Do not add a README, `.gitignore`, or license during repository creation.
2. Extract `track2-student-crud-source.zip`.
3. Open PowerShell inside the extracted `track2-student-crud` folder.
4. Run:

```powershell
git init
git add .
git commit -m "Create Track 2 student CRUD app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/Track2-Student-CRUD.git
git push -u origin main
```

## Option B — Starting from the Git bundle

The included `track2-student-crud.bundle` already contains the prepared Git commit.

```powershell
git clone track2-student-crud.bundle track2-student-crud
cd track2-student-crud
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/Track2-Student-CRUD.git
git push -u origin main
```

## Clone on another PC

After the GitHub push succeeds:

```powershell
git clone https://github.com/YOUR_USERNAME/Track2-Student-CRUD.git
cd Track2-Student-CRUD
.\scripts\setup-windows.ps1
```

Then run these in two PowerShell terminals:

```powershell
.\scripts\run-backend.ps1
```

```powershell
.\scripts\run-frontend.ps1
```
