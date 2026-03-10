/**
 * Situação da tarefa (ZZG_SITUAC)
 * 1=Pendente, 2=Andamento, 3=Concluída, 4=Cancelada
 */
export type SituacaoTarefa = '1' | '2' | '3' | '4';

/**
 * Status da subtarefa (ZZH_STATUS)
 * 1=Pendente, 2=Andamento, 3=Concluída, 4=Cancelada
 */
export type StatusSubtarefa = '1' | '2' | '3' | '4';

export interface Subtarefa {
  ZZH_CODTAR?: string;
  ZZH_CODIGO?: string;
  ZZH_DESCRI: string;
  ZZH_RESPON: string;
  ZZH_STATUS: StatusSubtarefa;
  ZZH_DTCONC?: string;
}

export interface Tarefa {
  ZZG_CODIGO?: string;
  ZZG_TITULO: string;
  ZZG_DESCRI: string;
  ZZG_SITUAC: SituacaoTarefa;
  ZZG_USUINC?: string;
  ZZG_DTCONC?: string;
  ZZG_DTINC?: string;
  subtarefas?: Subtarefa[];
}

export const LABELS_SITUACAO: Record<SituacaoTarefa, string> = {
  '1': 'Pendente',
  '2': 'Andamento',
  '3': 'Concluída',
  '4': 'Cancelada'
};

export const LABELS_STATUS: Record<StatusSubtarefa, string> = {
  '1': 'Pendente',
  '2': 'Andamento',
  '3': 'Concluída',
  '4': 'Cancelada'
};
