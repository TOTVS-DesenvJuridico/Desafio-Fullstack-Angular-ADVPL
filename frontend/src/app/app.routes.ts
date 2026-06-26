import { Routes } from '@angular/router';
import { TarefaListComponent } from './pages/tarefa-list/tarefa-list.component';
import { TarefaFormComponent } from './pages/tarefa-form/tarefa-form.component';

/**
 * Rotas da aplicacao:
 *   /tarefas            -> lista de tarefas
 *   /tarefas/novo       -> formulario de inclusao
 *   /tarefas/editar/:codigo    -> formulario de edicao
 *   /tarefas/visualizar/:codigo -> visualizacao (somente leitura)
 *   /                   -> redireciona para /tarefas
 */
export const routes: Routes = [
  { path: 'tarefas', component: TarefaListComponent },
  { path: 'tarefas/novo', component: TarefaFormComponent },
  { path: 'tarefas/editar/:codigo', component: TarefaFormComponent },
  { path: 'tarefas/visualizar/:codigo', component: TarefaFormComponent },
  { path: '', redirectTo: '/tarefas', pathMatch: 'full' }
];
