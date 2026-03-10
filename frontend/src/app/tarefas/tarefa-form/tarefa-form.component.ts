import { Component, OnInit, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, Router } from '@angular/router';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { PoModule, PoModalComponent, PoTableColumn, PoTableAction, PoModalAction } from '@po-ui/ng-components';
import { TarefasService } from '../tarefas.service';
import { Tarefa, Subtarefa, SituacaoTarefa, StatusSubtarefa } from '../../model/tarefa.model';

@Component({
  selector: 'app-tarefa-form',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, PoModule],
  templateUrl: './tarefa-form.component.html'
})
export class TarefaFormComponent implements OnInit {
  @ViewChild('modalSubtarefa', { static: false }) modalSubtarefa!: PoModalComponent;

  form: FormGroup;
  subtarefaForm: FormGroup;
  codigo: string | null = null;
  carregando = false;
  salvando = false;
  subtarefas: Subtarefa[] = [];
  subtarefaEditandoIndex = -1;

  situacoes: Array<{ label: string; value: SituacaoTarefa }> = [
    { label: 'Pendente', value: '1' },
    { label: 'Andamento', value: '2' },
    { label: 'Concluída', value: '3' },
    { label: 'Cancelada', value: '4' }
  ];

  statusSubtarefa: Array<{ label: string; value: StatusSubtarefa }> = [
    { label: 'Pendente', value: '1' },
    { label: 'Andamento', value: '2' },
    { label: 'Concluído', value: '3' },
    { label: 'Cancelada', value: '4' }
  ];

  colunasSubtarefas: PoTableColumn[] = [
    { property: 'ZZH_DESCRI', label: 'Descrição' },
    { property: 'ZZH_RESPON', label: 'Responsável' },
    {
      property: 'ZZH_STATUS',
      label: 'Status',
      type: 'label',
      labels: [
        { value: '1', color: 'color-07', label: 'Pendente' },
        { value: '2', color: 'color-08', label: 'Andamento' },
        { value: '3', color: 'color-10', label: 'Concluído' },
        { value: '4', color: 'color-01', label: 'Cancelada' }
      ]
    },
    { property: 'ZZH_DTCONC_DISPLAY', label: 'Data Conclusão' }
  ];

  acoesSubtarefa: PoTableAction[] = [
    { label: 'Editar', action: this.editarSubtarefa.bind(this) },
    { label: 'Excluir', action: this.excluirSubtarefa.bind(this) }
  ];

  modalPrimaryAction: PoModalAction = {
    label: 'Salvar',
    action: () => this.salvarSubtarefa()
  };

  modalSecondaryAction: PoModalAction = {
    label: 'Cancelar',
    action: () => this.fecharModal()
  };

  constructor(
    private fb: FormBuilder,
    private route: ActivatedRoute,
    private router: Router,
    private tarefasService: TarefasService
  ) {
    this.form = this.fb.group({
      ZZG_CODIGO: [{ value: '', disabled: true }],
      ZZG_TITULO: ['', [Validators.required, Validators.maxLength(50)]],
      ZZG_DESCRI: ['', Validators.required],
      ZZG_SITUAC: ['1', Validators.required],
      ZZG_DTINC: [{ value: '', disabled: true }],
      ZZG_DTCONC: ['']
    });

    this.subtarefaForm = this.fb.group({
      ZZH_DESCRI: ['', [Validators.required, Validators.maxLength(100)]],
      ZZH_RESPON: ['', [Validators.required, Validators.maxLength(50)]],
      ZZH_STATUS: ['1', Validators.required],
      ZZH_DTCONC: ['']
    });
  }

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (id && id !== 'nova') {
      this.codigo = id;
      this.carregar(id);
    }
  }

  get title(): string {
    if (this.codigo) {
      const titulo = this.form.get('ZZG_TITULO')?.value;
      return `Editando tarefa: ${titulo || ''}`;
    }
    return 'Nova Tarefa';
  }

  get breadcrumb(): { items: Array<{ label: string; link?: string }> } {
    return {
      items: [
        { label: 'Início', link: '/' },
        { label: 'Tarefas', link: '/tarefas' },
        { label: this.codigo ? 'Editar Tarefa' : 'Nova Tarefa' }
      ]
    };
  }

  get subtarefasDisplay(): Array<Subtarefa & { ZZH_DTCONC_DISPLAY: string }> {
    return this.subtarefas.map(s => ({
      ...s,
      ZZH_DTCONC_DISPLAY: this.formatDateDisplay(s.ZZH_DTCONC)
    }));
  }

  carregar(id: string): void {
    this.carregando = true;
    this.tarefasService.obter(id).subscribe({
      next: (t) => {
        this.form.patchValue({
          ZZG_CODIGO: t.ZZG_CODIGO || '',
          ZZG_TITULO: t.ZZG_TITULO,
          ZZG_DESCRI: t.ZZG_DESCRI,
          ZZG_SITUAC: t.ZZG_SITUAC || '1',
          ZZG_DTINC: this.toIso(t.ZZG_DTINC),
          ZZG_DTCONC: this.toIso(t.ZZG_DTCONC)
        });
        this.subtarefas = t.subtarefas ? [...t.subtarefas] : [];
        this.carregando = false;
      },
      error: () => {
        this.carregando = false;
      }
    });
  }

  salvar(): void {
    if (this.form.invalid) return;
    this.salvando = true;
    const raw = this.form.getRawValue();
    const value: Tarefa = {
      ZZG_TITULO: raw.ZZG_TITULO,
      ZZG_DESCRI: raw.ZZG_DESCRI,
      ZZG_SITUAC: raw.ZZG_SITUAC,
      ZZG_DTCONC: this.fromDateValue(raw.ZZG_DTCONC),
      subtarefas: this.subtarefas
    };
    if (this.codigo) {
      this.tarefasService.alterar(this.codigo, value).subscribe({
        next: () => this.voltar(),
        error: () => { this.salvando = false; }
      });
    } else {
      this.tarefasService.incluir(value).subscribe({
        next: () => this.voltar(),
        error: () => { this.salvando = false; }
      });
    }
  }

  voltar(): void {
    this.router.navigate(['/tarefas']);
  }

  abrirModalSubtarefa(indice = -1): void {
    this.subtarefaEditandoIndex = indice;
    this.subtarefaForm.reset({ ZZH_STATUS: '1' });
    if (indice >= 0) {
      const sub = this.subtarefas[indice];
      this.subtarefaForm.patchValue({
        ZZH_DESCRI: sub.ZZH_DESCRI,
        ZZH_RESPON: sub.ZZH_RESPON,
        ZZH_STATUS: sub.ZZH_STATUS,
        ZZH_DTCONC: this.toIso(sub.ZZH_DTCONC)
      });
    }
    this.modalSubtarefa.open();
  }

  salvarSubtarefa(): void {
    if (this.subtarefaForm.invalid) return;
    const raw = this.subtarefaForm.value;
    const sub: Subtarefa = {
      ZZH_DESCRI: raw.ZZH_DESCRI,
      ZZH_RESPON: raw.ZZH_RESPON,
      ZZH_STATUS: raw.ZZH_STATUS as StatusSubtarefa,
      ZZH_DTCONC: this.fromDateValue(raw.ZZH_DTCONC)
    };
    if (this.subtarefaEditandoIndex >= 0) {
      this.subtarefas = this.subtarefas.map((s, i) =>
        i === this.subtarefaEditandoIndex ? sub : s
      );
    } else {
      this.subtarefas = [...this.subtarefas, sub];
    }
    this.modalSubtarefa.close();
  }

  editarSubtarefa(row: Subtarefa): void {
    const idx = this.subtarefas.indexOf(row);
    if (idx === -1) {
      const found = this.subtarefas.findIndex(s =>
        s.ZZH_DESCRI === row.ZZH_DESCRI && s.ZZH_RESPON === row.ZZH_RESPON
      );
      this.abrirModalSubtarefa(found);
    } else {
      this.abrirModalSubtarefa(idx);
    }
  }

  excluirSubtarefa(row: Subtarefa): void {
    this.subtarefas = this.subtarefas.filter(s => s !== row);
  }

  fecharModal(): void {
    this.modalSubtarefa.close();
  }

  private toIso(yyyymmdd: string | undefined): string {
    if (!yyyymmdd || yyyymmdd.length !== 8) return '';
    return `${yyyymmdd.substring(0, 4)}-${yyyymmdd.substring(4, 6)}-${yyyymmdd.substring(6, 8)}`;
  }

  private fromDateValue(val: any): string {
    if (!val) return '';
    if (val instanceof Date) {
      const y = val.getFullYear();
      const m = String(val.getMonth() + 1).padStart(2, '0');
      const d = String(val.getDate()).padStart(2, '0');
      return `${y}${m}${d}`;
    }
    if (typeof val === 'string') {
      return val.substring(0, 10).replace(/-/g, '');
    }
    return '';
  }

  private formatDateDisplay(yyyymmdd: string | undefined): string {
    if (!yyyymmdd || yyyymmdd.length !== 8) return '';
    return `${yyyymmdd.substring(6, 8)}/${yyyymmdd.substring(4, 6)}/${yyyymmdd.substring(0, 4)}`;
  }
}
