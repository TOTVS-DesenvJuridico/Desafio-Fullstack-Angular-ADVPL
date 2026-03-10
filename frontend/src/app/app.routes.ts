import { Routes } from '@angular/router';

export const routes: Routes = [
  { path: '', pathMatch: 'full', redirectTo: 'tarefas' },
  { path: 'tarefas', loadComponent: () => import('./tarefas/tarefas-list.component').then(m => m.TarefasListComponent) },
  { path: 'tarefas/nova', loadComponent: () => import('./tarefas/tarefa-form/tarefa-form.component').then(m => m.TarefaFormComponent) },
  { path: 'tarefas/:id/editar', loadComponent: () => import('./tarefas/tarefa-form/tarefa-form.component').then(m => m.TarefaFormComponent) },
  { path: '**', redirectTo: 'tarefas' }
];
