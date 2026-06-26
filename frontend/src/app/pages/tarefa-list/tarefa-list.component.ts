import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { CommonModule } from '@angular/common';
import {
  PoTableModule,
  PoTableColumn,
  PoTableAction,
  PoPageModule,
  PoPageAction,
  PoNotificationService,
  PoDialogService,
  PoLoadingModule
} from '@po-ui/ng-components';
import { TarefaService } from '../../services/tarefa.service';
import { Tarefa, SITUACAO_LABEL } from '../../models/tarefa.model';

/**
 * Tela de listagem de tarefas (po-page-default + po-table).
 * - Coluna de situacao com cores via type 'subtitle'.
 * - Acoes por linha: visualizar, editar, excluir.
 * - Acao de pagina: incluir nova tarefa.
 */
@Component({
  selector: 'app-tarefa-list',
  standalone: true,
  imports: [CommonModule, PoPageModule, PoTableModule, PoLoadingModule],
  templateUrl: './tarefa-list.component.html'
})
export class TarefaListComponent implements OnInit {

  tarefas: Tarefa[] = [];
  carregando = false;

  /** Colunas do po-table. Situacao usa subtitle para colorir por status. */
  colunas: PoTableColumn[] = [
    { property: 'ZZG_CODIGO', label: 'Codigo', width: '8%' },
    { property: 'ZZG_TITULO', label: 'Titulo', width: '22%' },
    { property: 'ZZG_DESCRI', label: 'Descricao', width: '28%' },
    {
      property: 'ZZG_SITUAC',
      label: 'Situacao',
      width: '14%',
      type: 'label',
      labels: [
        { value: '1', label: SITUACAO_LABEL['1'], color: 'color-08' }, // amarelo - Pendente
        { value: '2', label: SITUACAO_LABEL['2'], color: 'color-01' }, // azul - Andamento
        { value: '3', label: SITUACAO_LABEL['3'], color: 'color-11' }, // verde - Concluida
        { value: '4', label: SITUACAO_LABEL['4'], color: 'color-07' }  // vermelho - Cancelada
      ]
    },
    { property: 'ZZG_DTINC', label: 'Inclusao', width: '14%' },
    { property: 'ZZG_DTCONC', label: 'Conclusao', width: '14%' }
  ];

  /** Acoes por linha da tabela. */
  acoesLinha: PoTableAction[] = [
    { label: 'Visualizar', icon: 'po-icon-eye', action: (t: Tarefa) => this.visualizar(t) },
    { label: 'Editar', icon: 'po-icon-edit', action: (t: Tarefa) => this.editar(t) },
    { label: 'Excluir', icon: 'po-icon-delete', type: 'danger', action: (t: Tarefa) => this.confirmarExclusao(t) }
  ];

  /** Acoes do cabecalho da pagina. */
  acoesPagina: PoPageAction[] = [
    { label: 'Nova Tarefa', icon: 'po-icon-plus', action: () => this.novaTarefa() }
  ];

  constructor(
    private service: TarefaService,
    private router: Router,
    private notification: PoNotificationService,
    private dialog: PoDialogService
  ) {}

  ngOnInit(): void {
    this.carregar();
  }

  carregar(): void {
    this.carregando = true;
    this.service.listar().subscribe({
      next: (resp) => {
        this.tarefas = resp.items ?? [];
        this.carregando = false;
      },
      error: () => {
        this.notification.error('Erro ao carregar as tarefas.');
        this.carregando = false;
      }
    });
  }

  novaTarefa(): void {
    this.router.navigate(['/tarefas/novo']);
  }

  editar(t: Tarefa): void {
    this.router.navigate(['/tarefas/editar', t.ZZG_CODIGO]);
  }

  visualizar(t: Tarefa): void {
    this.router.navigate(['/tarefas/visualizar', t.ZZG_CODIGO]);
  }

  confirmarExclusao(t: Tarefa): void {
    this.dialog.confirm({
      title: 'Excluir Tarefa',
      message: `Deseja realmente excluir a tarefa "${t.ZZG_TITULO}"?`,
      confirm: () => this.excluir(t)
    });
  }

  private excluir(t: Tarefa): void {
    if (!t.ZZG_CODIGO) { return; }
    this.service.excluir(t.ZZG_CODIGO).subscribe({
      next: () => {
        this.notification.success('Tarefa excluida com sucesso.');
        this.carregar();
      },
      error: () => this.notification.error('Erro ao excluir a tarefa.')
    });
  }
}
