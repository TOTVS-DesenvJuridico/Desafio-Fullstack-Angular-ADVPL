import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import {
  PoPageAction,
  PoPageFilter,
  PoTableAction,
  PoTableColumn,
  PoNotificationService,
  PoDialogService,
  PoBreadcrumb
} from '@po-ui/ng-components';
import { PoModule } from '@po-ui/ng-components';
import { TarefasService } from './tarefas.service';
import { Tarefa } from '../model/tarefa.model';

@Component({
  selector: 'app-tarefas-list',
  standalone: true,
  imports: [CommonModule, PoModule],
  templateUrl: './tarefas-list.component.html'
})
export class TarefasListComponent implements OnInit {
  tarefas: Tarefa[] = [];
  filtroTitulo = '';
  filtroDescricao = '';
  carregando = false;

  readonly breadcrumb: PoBreadcrumb = {
    items: [{ label: 'Início', link: '/' }, { label: 'Tarefas' }]
  };

  readonly pageActions: PoPageAction[] = [
    { label: 'Nova Tarefa', action: () => this.novaTarefa(), icon: 'po-icon-plus' }
  ];

  readonly filter: PoPageFilter = {
    placeholder: 'Filtrar por título ou descrição',
    action: (filtro: string) => this.aplicarFiltro(filtro)
  };

  readonly columns: PoTableColumn[] = [
    { property: 'ZZG_CODIGO', label: 'Código', width: '80px' },
    { property: 'ZZG_TITULO', label: 'Título' },
    { property: 'ZZG_DESCRI', label: 'Descrição' },
    {
      property: 'ZZG_SITUAC',
      label: 'Situação',
      width: '120px',
      type: 'label',
      labels: [
        { value: '1', label: 'Pendente', color: 'color-07' },
        { value: '2', label: 'Andamento', color: 'color-08' },
        { value: '3', label: 'Concluída', color: 'color-11' },
        { value: '4', label: 'Cancelada', color: 'color-07' }
      ]
    },
    { property: 'ZZG_DTINC', label: 'Data Inclusão', type: 'date', format: 'dd/MM/yyyy', width: '120px' },
    { property: 'ZZG_DTCONC', label: 'Data Conclusão', type: 'date', format: 'dd/MM/yyyy', width: '120px' }
  ];

  readonly tableActions: PoTableAction[] = [
    { label: 'Editar', action: (row: Tarefa) => this.editar(row), icon: 'po-icon-edit' },
    { label: 'Excluir', action: (row: Tarefa) => this.excluir(row), icon: 'po-icon-delete', type: 'danger' }
  ];

  constructor(
    private tarefasService: TarefasService,
    private poNotification: PoNotificationService,
    private poDialog: PoDialogService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.carregar();
  }

  carregar(): void {
    this.carregando = true;
    this.tarefasService.listar(this.filtroTitulo, this.filtroDescricao).subscribe({
      next: (lista) => {
        this.tarefas = lista || [];
        this.carregando = false;
      },
      error: () => {
        this.poNotification.error('Erro ao carregar tarefas. Verifique se a API do Protheus está acessível.');
        this.tarefas = [];
        this.carregando = false;
      }
    });
  }

  aplicarFiltro(filtro: string): void {
    this.filtroTitulo = filtro;
    this.filtroDescricao = filtro;
    this.carregar();
  }

  novaTarefa(): void {
    this.router.navigate(['/tarefas/nova']);
  }

  editar(row: Tarefa): void {
    if (row.ZZG_CODIGO) {
      this.router.navigate(['/tarefas', row.ZZG_CODIGO, 'editar']);
    }
  }

  excluir(row: Tarefa): void {
    if (!row.ZZG_CODIGO) return;
    this.poDialog.confirm({
      title: 'Excluir tarefa',
      message: `Deseja realmente excluir a tarefa "${row.ZZG_TITULO}"?`,
      confirm: () => {
        this.tarefasService.excluir(row.ZZG_CODIGO!).subscribe({
          next: () => {
            this.poNotification.success('Tarefa excluída.');
            this.carregar();
          },
          error: () => this.poNotification.error('Erro ao excluir tarefa.')
        });
      }
    });
  }
}
