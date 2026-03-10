import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { Tarefa } from '../model/tarefa.model';

/**
 * URL base da API REST do Protheus (FWModel).
 * Ajuste conforme seu ambiente (ex: http://localhost:8080/rest).
 */
const API_BASE = '/api';

@Injectable({ providedIn: 'root' })
export class TarefasService {

  private readonly url = `${API_BASE}/gerenciadorTarefas`;

  constructor(private http: HttpClient) {}

  listar(filtroTitulo?: string, filtroDescricao?: string): Observable<Tarefa[]> {
    let params = new HttpParams();
    if (filtroTitulo?.trim()) params = params.set('titulo', filtroTitulo.trim());
    if (filtroDescricao?.trim()) params = params.set('descricao', filtroDescricao.trim());
    return this.http.get<Tarefa[]>(this.url, { params });
  }

  obter(codigo: string): Observable<Tarefa> {
    return this.http.get<Tarefa>(`${this.url}/${codigo}`);
  }

  incluir(tarefa: Tarefa): Observable<Tarefa> {
    return this.http.post<Tarefa>(this.url, tarefa);
  }

  alterar(codigo: string, tarefa: Tarefa): Observable<Tarefa> {
    return this.http.put<Tarefa>(`${this.url}/${codigo}`, tarefa);
  }

  excluir(codigo: string): Observable<void> {
    return this.http.delete<void>(`${this.url}/${codigo}`);
  }
}
