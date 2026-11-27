import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { API_BASE } from '../../../core/api/api-url';
import { Greeting } from '../models/greeting.model';

@Injectable({ providedIn: 'root' })
export class GreetingService {
  private readonly http = inject(HttpClient);

  getAll(): Observable<Greeting[]> {
    return this.http.get<Greeting[]>(`${API_BASE}/greetings`);
  }
}
