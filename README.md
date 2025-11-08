# node-angular-crud

A simple full-stack example showing a Node.js + Express CRUD API and an Angular frontend that consumes it.

Structure:
- backend/ - Express API (in-memory store), Jest + Supertest tests
- frontend/ - Angular app (generate with Angular CLI recommended), unit tests (Karma/Jasmine) and e2e tests (Cypress)
- .github/workflows/ci.yml - GitHub Actions CI to run backend tests and frontend tests if present

Quick start

1. Backend
   cd backend
   npm install
   npm test
   npm start
   Server runs at http://localhost:4000

2. Frontend (generate via Angular CLI)
   npx -p @angular/cli ng new frontend --routing=false --style=css
   cd frontend
   # add the provided service & components files from this repo (see /frontend files)
   npm install
   ng serve --open
   The frontend expects the backend at http://localhost:4000 (CORS enabled). You can set up a proxy or change environment API URL.

3. Run e2e (Cypress)
   cd frontend
   npm run cy:open   # or `npm run cy:run` for headless

Repository creation (local)
- Create the repository and push:
  git init
  git add .
  git commit -m "Initial import: backend + frontend scaffolding"
  # create repo on GitHub named node-angular-crud (public)
  git remote add origin git@github.com:asifsha/node-angular-crud.git
  git branch -M main
  git push -u origin main

License: MIT
