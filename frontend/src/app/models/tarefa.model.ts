/**
 * Modelos de dados do Gerenciador de Tarefas.
 * Espelham as tabelas ZZG (Tarefas) e ZZH (Subtarefas) do Protheus.
 */

/** Situacao da Tarefa (ZZG_SITUAC) e Status da Subtarefa (ZZH_STATUS) */
export enum Situacao {
  Pendente = '1',
  Andamento = '2',
  Concluida = '3',
  Cancelada = '4'
}

/** Rotulos legiveis para exibir na tela */
export const SITUACAO_LABEL: Record<string, string> = {
  '1': 'Pendente',
  '2': 'Andamento',
  '3': 'Concluida',
  '4': 'Cancelada'
};

/**
 * Subtarefa - tabela ZZH.
 * ZZH_CODTAR e a FK para a tarefa pai, gerenciada pelo backend.
 */
export interface Subtarefa {
  ZZH_CODIGO?: string;   // Codigo (numeracao automatica)
  ZZH_CODTAR?: string;   // FK -> ZZG_CODIGO
  ZZH_DESCRI: string;    // Descricao (obrigatorio)
  ZZH_RESPON: string;    // Responsavel (obrigatorio)
  ZZH_STATUS: string;    // Status: 1=Pendente...4=Cancelada
  ZZH_DTCONC?: string;   // Data de conclusao (opcional)
}

/**
 * Tarefa - tabela ZZG.
 * Contem uma lista (possivelmente vazia) de subtarefas.
 */
export interface Tarefa {
  ZZG_CODIGO?: string;   // Codigo (numeracao automatica)
  ZZG_TITULO: string;    // Titulo (obrigatorio, 50 chars)
  ZZG_DESCRI: string;    // Descricao (obrigatorio, memo)
  ZZG_SITUAC: string;    // Situacao: 1=Pendente...4=Cancelada
  ZZG_USUINC?: string;   // Usuario de inclusao (preenchido pelo backend)
  ZZG_DTINC?: string;    // Data de inclusao (preenchida pelo backend)
  ZZG_DTCONC?: string;   // Data de conclusao (opcional)
  subtarefas?: Subtarefa[];
}
