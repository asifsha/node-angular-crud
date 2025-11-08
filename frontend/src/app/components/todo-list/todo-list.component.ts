import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ApiService, Todo } from '../../services/api.service';

@Component({
  selector: 'app-todo-list',
  standalone: true,
  imports: [CommonModule, FormsModule],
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
