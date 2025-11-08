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
