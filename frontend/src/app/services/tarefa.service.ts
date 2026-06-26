
import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { Tarefa } from '../models/tarefa.model';
import { environment } from '../../environments/environment';

@Injectable({ providedIn: 'root' })
export class TarefaService {

  private readonly baseUrl = `${environment.apiUrl}/api/tarefas`;

  constructor(private http: HttpClient) {}

  /** GET: apenas Authorization (sem Content-Type, sem tenantId). */
  private headersGet(): HttpHeaders {
    return new HttpHeaders({
      'Authorization': 'Basic ' + btoa('admin:99')
    });
  }

  /** POST/PUT/DELETE: com Content-Type JSON. */
  private headersBody(): HttpHeaders {
    return new HttpHeaders({
      'Content-Type': 'application/json',
      'Authorization': 'Basic ' + btoa('admin:99')
    });
  }

  listar(): Observable<{ items: Tarefa[] }> {
    return this.http.get<{ items: Tarefa[] }>(this.baseUrl, { headers: this.headersGet() });
  }

  buscar(codigo: string): Observable<Tarefa> {
    return this.http.get<Tarefa>(`${this.baseUrl}/${codigo}`, { headers: this.headersGet() });
  }

  incluir(tarefa: Tarefa): Observable<Tarefa> {
    return this.http.post<Tarefa>(this.baseUrl, tarefa, { headers: this.headersBody() });
  }

  alterar(codigo: string, tarefa: Tarefa): Observable<Tarefa> {
    return this.http.put<Tarefa>(`${this.baseUrl}/${codigo}`, tarefa, { headers: this.headersBody() });
  }

  excluir(codigo: string): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${codigo}`, { headers: this.headersBody() });
  }
}
