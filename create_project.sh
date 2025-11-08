#!/usr/bin/env bash
set -euo pipefail

echo "Creating project files for node-angular-crud..."

# README.md
cat > README.md <<'EOF'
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
EOF

# .gitignore
cat > .gitignore <<'EOF'
/node_modules
/dist
/frontend/node_modules
/backend/node_modules
.env
.DS_Store
EOF

# LICENSE
cat > LICENSE <<'EOF'
MIT License

Copyright (c) 2025 asifsha

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED.
EOF

# Create backend
mkdir -p backend/src backend/test

cat > backend/package.json <<'EOF'
{
  "name": "node-angular-crud-backend",
  "version": "1.0.0",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "dev": "nodemon src/index.js",
    "test": "jest --runInBand"
  },
  "dependencies": {
    "body-parser": "^1.20.2",
    "cors": "^2.8.5",
    "express": "^4.18.2",
    "uuid": "^9.0.0"
  },
  "devDependencies": {
    "jest": "^29.6.1",
    "supertest": "^6.3.3",
    "nodemon": "^2.0.22"
  },
  "jest": {
    "testEnvironment": "node"
  }
}
EOF

cat > backend/src/index.js <<'EOF'
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(bodyParser.json());

let todos = [
  { id: uuidv4(), title: 'Sample todo', completed: false }
];

// GET /todos
app.get('/todos', (req, res) => {
  res.json(todos);
});

// GET /todos/:id
app.get('/todos/:id', (req, res) => {
  const t = todos.find(x => x.id === req.params.id);
  if (!t) return res.status(404).json({ message: 'Not found' });
  res.json(t);
});

// POST /todos
app.post('/todos', (req, res) => {
  const { title, completed = false } = req.body;
  if (!title) return res.status(400).json({ message: 'title is required' });
  const newTodo = { id: uuidv4(), title, completed };
  todos.push(newTodo);
  res.status(201).json(newTodo);
});

// PUT /todos/:id
app.put('/todos/:id', (req, res) => {
  const { title, completed } = req.body;
  const idx = todos.findIndex(x => x.id === req.params.id);
  if (idx === -1) return res.status(404).json({ message: 'Not found' });
  const updated = { ...todos[idx], ...(title !== undefined ? { title } : {}), ...(completed !== undefined ? { completed } : {}) };
  todos[idx] = updated;
  res.json(updated);
});

// DELETE /todos/:id
app.delete('/todos/:id', (req, res) => {
  const idx = todos.findIndex(x => x.id === req.params.id);
  if (idx === -1) return res.status(404).json({ message: 'Not found' });
  const [deleted] = todos.splice(idx, 1);
  res.json(deleted);
});

// utility route for tests to reset data (not for production)
app.post('/__reset', (req, res) => {
  todos = req.body.todos || [];
  res.json({ ok: true });
});

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server listening on http://localhost:${PORT}`);
  });
}

module.exports = app;
EOF

cat > backend/test/todos.test.js <<'EOF'
const request = require('supertest');
const app = require('../src/index');

describe('Todos API', () => {
  const initial = [
    { id: '1111', title: 'one', completed: false },
    { id: '2222', title: 'two', completed: true }
  ];

  beforeEach(async () => {
    await request(app).post('/__reset').send({ todos: initial });
  });

  test('GET /todos returns list', async () => {
    const res = await request(app).get('/todos');
    expect(res.statusCode).toBe(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBe(2);
  });

  test('GET /todos/:id returns a todo', async () => {
    const res = await request(app).get('/todos/1111');
    expect(res.statusCode).toBe(200);
    expect(res.body.title).toBe('one');
  });

  test('POST /todos creates a todo', async () => {
    const res = await request(app).post('/todos').send({ title: 'three' });
    expect(res.statusCode).toBe(201);
    expect(res.body.id).toBeDefined();
    expect(res.body.title).toBe('three');

    const list = await request(app).get('/todos');
    expect(list.body.length).toBe(3);
  });

  test('PUT /todos/:id updates a todo', async () => {
    const res = await request(app).put('/todos/1111').send({ title: 'updated', completed: true });
    expect(res.statusCode).toBe(200);
    expect(res.body.title).toBe('updated');
    expect(res.body.completed).toBe(true);
  });

  test('DELETE /todos/:id deletes a todo', async () => {
    const res = await request(app).delete('/todos/2222');
    expect(res.statusCode).toBe(200);
    const list = await request(app).get('/todos');
    expect(list.body.length).toBe(1);
  });
});
EOF

# Frontend helper files (these are helper files you should copy into a real Angular project generated by the CLI).
mkdir -p frontend/src/app/services frontend/src/app/components/todo-list frontend/cypress/e2e

cat > frontend/package.json <<'EOF'
{
  "name": "frontend",
  "version": "0.0.0",
  "scripts": {
    "ng": "ng",
    "start": "ng serve",
    "build": "ng build",
    "test": "ng test --watch=false --browsers=ChromeHeadless",
    "lint": "ng lint",
    "e2e": "ng e2e",
    "cy:open": "cypress open",
    "cy:run": "cypress run"
  }
}
EOF

cat > frontend/src/app/services/api.service.ts <<'EOF'
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface Todo {
  id?: string;
  title: string;
  completed?: boolean;
}

@Injectable({
  providedIn: 'root'
})
export class ApiService {
  private base = (window as any).__env?.API_URL || 'http://localhost:4000';

  constructor(private http: HttpClient) { }

  list(): Observable<Todo[]> {
    return this.http.get<Todo[]>(`${this.base}/todos`);
  }

  get(id: string): Observable<Todo> {
    return this.http.get<Todo>(`${this.base}/todos/${id}`);
  }

  create(todo: Partial<Todo>) {
    return this.http.post<Todo>(`${this.base}/todos`, todo);
  }

  update(id: string, todo: Partial<Todo>) {
    return this.http.put<Todo>(`${this.base}/todos/${id}`, todo);
  }

  delete(id: string) {
    return this.http.delete(`${this.base}/todos/${id}`);
  }
}
EOF

cat > frontend/src/app/components/todo-list/todo-list.component.ts <<'EOF'
import { Component, OnInit } from '@angular/core';
import { ApiService, Todo } from '../../services/api.service';

@Component({
  selector: 'app-todo-list',
  templateUrl: './todo-list.component.html',
  styleUrls: ['./todo-list.component.css']
})
export class TodoListComponent implements OnInit {
  todos: Todo[] = [];
  newTitle = '';
  loading = false;
  error = '';

  constructor(private api: ApiService) {}

  ngOnInit(): void {
    this.load();
  }

  load() {
    this.loading = true;
    this.api.list().subscribe({
      next: (data) => { this.todos = data; this.loading = false; },
      error: (err) => { this.error = 'Could not load todos'; this.loading = false; }
    });
  }

  add() {
    if (!this.newTitle.trim()) return;
    this.api.create({ title: this.newTitle.trim() }).subscribe({
      next: () => { this.newTitle = ''; this.load(); }
    });
  }

  toggle(todo: Todo) {
    this.api.update(todo.id!, { completed: !todo.completed }).subscribe(() => this.load());
  }

  remove(todo: Todo) {
    this.api.delete(todo.id!).subscribe(() => this.load());
  }
}
EOF

cat > frontend/src/app/components/todo-list/todo-list.component.html <<'EOF'
<div class="todo-app">
  <h2>Todos</h2>
  <div>
    <input [(ngModel)]="newTitle" placeholder="New todo" />
    <button (click)="add()">Add</button>
  </div>

  <div *ngIf="loading">Loading...</div>
  <div *ngIf="error">{{ error }}</div>

  <ul>
    <li *ngFor="let t of todos">
      <label>
        <input type="checkbox" [checked]="t.completed" (change)="toggle(t)" />
        <span [style.text-decoration]="t.completed ? 'line-through' : 'none'">{{ t.title }}</span>
      </label>
      <button (click)="remove(t)">Delete</button>
    </li>
  </ul>
</div>
EOF

cat > frontend/src/app/services/api.service.spec.ts <<'EOF'
import { TestBed } from '@angular/core/testing';
import { HttpClientTestingModule, HttpTestingController } from '@angular/common/http/testing';
import { ApiService } from './api.service';

describe('ApiService', () => {
  let service: ApiService;
  let httpMock: HttpTestingController;
  const base = 'http://localhost:4000';

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [HttpClientTestingModule],
      providers: [ApiService]
    });
    service = TestBed.inject(ApiService);
    httpMock = TestBed.inject(HttpTestingController);
  });

  it('should fetch list', () => {
    const dummy = [{ id: '1', title: 't1', completed: false }];
    service.list().subscribe(data => {
      expect(data.length).toBe(1);
      expect(data).toEqual(dummy);
    });
    const req = httpMock.expectOne(`${base}/todos`);
    expect(req.request.method).toBe('GET');
    req.flush(dummy);
    httpMock.verify();
  });
});
EOF

cat > frontend/cypress/e2e/todos.cy.js <<'EOF'
describe('Todos app e2e', () => {
  const apiBase = 'http://localhost:4000';

  beforeEach(() => {
    cy.request('POST', `${apiBase}/__reset`, { todos: [
      { id: 'a1', title: 'e2e todo', completed: false }
    ]});
    cy.visit('/');
  });

  it('shows existing todo and can add one', () => {
    cy.contains('e2e todo');
    cy.get('input[placeholder="New todo"]').type('from cypress');
    cy.get('button').contains('Add').click();
    cy.contains('from cypress');
  });
});
EOF

# GitHub Actions workflow
mkdir -p .github/workflows
cat > .github/workflows/ci.yml <<'EOF'
name: CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  backend-tests:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: 18

      - name: Install backend deps
        working-directory: backend
        run: npm ci

      - name: Run backend tests
        working-directory: backend
        run: npm test

  frontend-tests:
    runs-on: ubuntu-latest
    needs: backend-tests
    if: ${{ always() && (exists('frontend/package.json')) }}
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: 18

      - name: Install frontend deps
        working-directory: frontend
        run: npm ci

      - name: Run frontend unit tests
        working-directory: frontend
        run: npm test
EOF

echo "Files created."

cat <<'EOF'

NEXT STEPS (run these locally):

1) If you haven't already, generate a full Angular app (recommended) so you get the full CLI structure and tooling:
   npx -p @angular/cli ng new frontend --routing=false --style=css
   # then copy the helper frontend files this script created into that generated project:
   # - frontend/src/app/services/api.service.ts
   # - frontend/src/app/components/todo-list/*
   # - frontend/src/app/services/api.service.spec.ts
   # - frontend/cypress/e2e/todos.cy.js
   # Update app.module.ts to import HttpClientModule and FormsModule and declare TodoListComponent.

2) Install backend deps and run backend tests:
   cd backend
   npm ci
   npm test
   # run the server:
   npm start
   # server will run at http://localhost:4000

3) From the repo root, create the initial commit and push to GitHub (replace if needed):
   git init
   git add .
   git commit -m "Initial import: backend + frontend scaffolding"
   git branch -M main
   git remote add origin git@github.com:asifsha/node-angular-crud.git
   git push -u origin main

(If you prefer HTTPS remote use: https://github.com/asifsha/node-angular-crud.git)

Notes:
- This script creates helper frontend files but not a full Angular CLI scaffold; I strongly recommend running the ng new command in step (1) to get the proper Angular workspace. After generating the Angular app, copy the created helper files into the generated frontend folder.
- I cannot push to your GitHub for you from here. After you push the initial commit I will verify the repo and help adjust anything else (CI, extra tests, or generate a full Angular project for you if you prefer).

EOF

echo "Done."