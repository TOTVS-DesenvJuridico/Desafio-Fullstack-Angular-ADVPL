import { Component, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { CommonModule } from '@angular/common';
import {
  PoPageModule,
  PoPageAction,
  PoFieldModule,
  PoModalModule,
  PoModalComponent,
  PoModalAction,
  PoTableModule,
  PoTableColumn,
  PoTableAction,
  PoNotificationService,
  PoLoadingModule,
  PoSelectOption
} from '@po-ui/ng-components';
import { TarefaService } from '../../services/tarefa.service';
import { Tarefa, Subtarefa, Situacao } from '../../models/tarefa.model';

/**
 * Formulario de inclusao / edicao / visualizacao de tarefa.
 *
 * Modo definido pela rota:
 *   /tarefas/novo                 -> inclusao
 *   /tarefas/editar/:codigo       -> edicao
 *   /tarefas/visualizar/:codigo   -> somente leitura
 *
 * Subtarefas: listadas em po-table, editadas/incluidas via po-modal.
 *
 * As 3 validacoes do teste tambem rodam aqui no front (alem do backend):
 *   R1 - todas subtarefas concluidas -> tarefa concluida
 *   R2 - nao concluir tarefa com subtarefa pendente
 *   R3 - data conclusao >= data inclusao
 */
@Component({
  selector: 'app-tarefa-form',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    PoPageModule,
    PoFieldModule,
    PoModalModule,
    PoTableModule,
    PoLoadingModule
  ],
  templateUrl: './tarefa-form.component.html'
})
export class TarefaFormComponent implements OnInit {

  @ViewChild('modalSub') modalSub!: PoModalComponent;

  tarefa: Tarefa = this.tarefaVazia();
  subtarefas: Subtarefa[] = [];
  modo: 'novo' | 'editar' | 'visualizar' = 'novo';
  carregando = false;

  // Subtarefa em edicao no modal
  subEdit: Subtarefa = this.subVazia();
  subEditIndex = -1;

  /** Opcoes dos selects de situacao/status. */
  opcoesSituacao: PoSelectOption[] = [
    { label: 'Pendente', value: Situacao.Pendente },
    { label: 'Andamento', value: Situacao.Andamento },
    { label: 'Concluida', value: Situacao.Concluida },
    { label: 'Cancelada', value: Situacao.Cancelada }
  ];

  /** Colunas do grid de subtarefas (somente exibicao; edicao via modal). */
  colunasSub: PoTableColumn[] = [
    { property: 'ZZH_CODIGO', label: 'Codigo', width: '10%' },
    { property: 'ZZH_DESCRI', label: 'Descricao', width: '35%' },
    { property: 'ZZH_RESPON', label: 'Responsavel', width: '25%' },
    {
      property: 'ZZH_STATUS',
      label: 'Status',
      width: '30%',
      type: 'subtitle',
      subtitles: [
        { value: '1', label: 'Pendente', content: '1', color: 'color-08' },
        { value: '2', label: 'Andamento', content: '2', color: 'color-01' },
        { value: '3', label: 'Concluida', content: '3', color: 'color-11' },
        { value: '4', label: 'Cancelada', content: '4', color: 'color-07' }
      ]
    }
  ];

  acoesSub: PoTableAction[] = [
    { label: 'Editar', icon: 'po-icon-edit', action: (s: Subtarefa) => this.editarSubtarefa(s) },
    { label: 'Remover', icon: 'po-icon-delete', type: 'danger', action: (s: Subtarefa) => this.removerSubtarefa(s) }
  ];

  acoesPagina: PoPageAction[] = [];

  // Acoes do modal de subtarefa
  modalConfirmar: PoModalAction = {
    label: 'Confirmar',
    action: () => this.confirmarSubtarefa()
  };
  modalCancelar: PoModalAction = {
    label: 'Cancelar',
    action: () => this.modalSub.close()
  };

  constructor(
    private service: TarefaService,
    private route: ActivatedRoute,
    private router: Router,
    private notification: PoNotificationService
  ) {}

  ngOnInit(): void {
    const url = this.route.snapshot.url.map(s => s.path);
    const codigo = this.route.snapshot.paramMap.get('codigo');

    if (url.includes('visualizar')) {
      this.modo = 'visualizar';
    } else if (url.includes('editar')) {
      this.modo = 'editar';
    } else {
      this.modo = 'novo';
    }

    this.montarAcoes();

    if (codigo && this.modo !== 'novo') {
      this.carregar(codigo);
    }
  }

  get somenteLeitura(): boolean {
    return this.modo === 'visualizar';
  }

  get titulo(): string {
    return this.modo === 'novo' ? 'Nova Tarefa'
         : this.modo === 'editar' ? 'Editar Tarefa'
         : 'Visualizar Tarefa';
  }

  private montarAcoes(): void {
    if (this.somenteLeitura) {
      this.acoesPagina = [
        { label: 'Voltar', icon: 'po-icon-arrow-left', action: () => this.voltar() }
      ];
    } else {
      this.acoesPagina = [
        { label: 'Salvar', icon: 'po-icon-ok', action: () => this.salvar() },
        { label: 'Adicionar Subtarefa', icon: 'po-icon-plus', action: () => this.novaSubtarefa() },
        { label: 'Cancelar', icon: 'po-icon-close', action: () => this.voltar() }
      ];
    }
  }

  private carregar(codigo: string): void {
    this.carregando = true;
    this.service.buscar(codigo).subscribe({
      next: (t) => {
        this.tarefa = t;
        this.subtarefas = t.subtarefas ?? [];
        this.carregando = false;
      },
      error: () => {
        this.notification.error('Erro ao carregar a tarefa.');
        this.carregando = false;
      }
    });
  }

  // ----- Subtarefas via modal -----

  novaSubtarefa(): void {
    this.subEdit = this.subVazia();
    this.subEditIndex = -1;
    this.modalSub.open();
  }

  editarSubtarefa(s: Subtarefa): void {
    this.subEditIndex = this.subtarefas.indexOf(s);
    this.subEdit = { ...s };   // copia para editar sem afetar a lista
    this.modalSub.open();
  }

  confirmarSubtarefa(): void {
    if (!this.subEdit.ZZH_DESCRI?.trim()) {
      this.notification.warning('A descricao da subtarefa e obrigatoria.');
      return;
    }
    if (!this.subEdit.ZZH_RESPON?.trim()) {
      this.notification.warning('O responsavel da subtarefa e obrigatorio.');
      return;
    }

    if (this.subEditIndex >= 0) {
      // edicao: substitui na posicao
      this.subtarefas[this.subEditIndex] = { ...this.subEdit };
    } else {
      // inclusao: adiciona no fim
      this.subtarefas = [...this.subtarefas, { ...this.subEdit }];
    }
    this.subtarefas = [...this.subtarefas];   // forca atualizacao da tabela
    this.modalSub.close();
  }

  removerSubtarefa(s: Subtarefa): void {
    this.subtarefas = this.subtarefas.filter(item => item !== s);
  }

  // ----- Salvar tarefa -----

  salvar(): void {
    if (!this.validar()) { return; }

    this.aplicarAutoConclusao();   // R1

    this.tarefa.subtarefas = this.subtarefas;
    this.carregando = true;

    const obs = this.modo === 'novo'
      ? this.service.incluir(this.tarefa)
      : this.service.alterar(this.tarefa.ZZG_CODIGO!, this.tarefa);

    obs.subscribe({
      next: () => {
        this.notification.success('Tarefa salva com sucesso.');
        this.carregando = false;
        this.voltar();
      },
      error: (err) => {
        // Captura a mensagem de erro vinda do backend (campo 'erro' do JSON).
        // Ex: regra de subtarefa pendente ou data invalida.
        let msg = 'Erro ao salvar a tarefa.';
        if (err?.error?.erro) {
          msg = err.error.erro;
        } else if (typeof err?.error === 'string') {
          // Backend pode retornar string JSON nao parseada
          try {
            const parsed = JSON.parse(err.error);
            if (parsed?.erro) { msg = parsed.erro; }
          } catch {
            // mantem msg padrao
          }
        }
        this.notification.error(msg);
        this.carregando = false;
      }
    });
  }

  /** Validacoes do teste, espelhadas no front para feedback rapido. */
  private validar(): boolean {
    if (!this.tarefa.ZZG_TITULO?.trim()) {
      this.notification.warning('O titulo e obrigatorio.');
      return false;
    }
    if (!this.tarefa.ZZG_DESCRI?.trim()) {
      this.notification.warning('A descricao e obrigatoria.');
      return false;
    }

    // R2: nao concluir tarefa com subtarefa pendente
    const temPendente = this.subtarefas.some(s => s.ZZH_STATUS === Situacao.Pendente);
    if (this.tarefa.ZZG_SITUAC === Situacao.Concluida && temPendente) {
      this.notification.warning('Existem subtarefas pendentes. Conclua-as antes de concluir a tarefa.');
      return false;
    }

    // R3: data conclusao nao pode ser anterior a data de inclusao.
    // Na inclusao o ZZG_DTINC ainda nao existe (e preenchido pelo backend),
    // entao usamos a data de hoje como referencia, igual ao backend (dDataBase).
    if (this.tarefa.ZZG_DTCONC) {
      const dtInc = this.tarefa.ZZG_DTINC
        ? new Date(this.tarefa.ZZG_DTINC)
        : this.hojeSemHora();
      const dtConc = new Date(this.tarefa.ZZG_DTCONC);

      // Zera a hora para comparar apenas as datas
      dtInc.setHours(0, 0, 0, 0);
      dtConc.setHours(0, 0, 0, 0);

      if (dtConc < dtInc) {
        this.notification.warning('A data de conclusao nao pode ser anterior a data de inclusao.');
        return false;
      }
    }

    return true;
  }

  /** Data de hoje com hora zerada, para comparacoes de data. */
  private hojeSemHora(): Date {
    const d = new Date();
    d.setHours(0, 0, 0, 0);
    return d;
  }

  /** R1: se todas subtarefas concluidas, marca tarefa como concluida. */
  private aplicarAutoConclusao(): void {
    if (this.subtarefas.length > 0 &&
        this.subtarefas.every(s => s.ZZH_STATUS === Situacao.Concluida)) {
      this.tarefa.ZZG_SITUAC = Situacao.Concluida;
    }
  }

  voltar(): void {
    this.router.navigate(['/tarefas']);
  }

  private tarefaVazia(): Tarefa {
    return {
      ZZG_TITULO: '',
      ZZG_DESCRI: '',
      ZZG_SITUAC: Situacao.Pendente
    };
  }

  private subVazia(): Subtarefa {
    return {
      ZZH_DESCRI: '',
      ZZH_RESPON: '',
      ZZH_STATUS: Situacao.Pendente
    };
  }
}
