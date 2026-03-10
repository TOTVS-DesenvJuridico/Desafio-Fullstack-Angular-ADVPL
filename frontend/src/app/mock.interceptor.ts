import { HttpInterceptorFn, HttpResponse } from '@angular/common/http';
import { of } from 'rxjs';
import { Tarefa } from './model/tarefa.model';

/** Base da URL mockada */
const MOCK_URL = '/api/gerenciadorTarefas';

/** Banco de dados em memória */
let mockDb: Tarefa[] = [
  {
    ZZG_CODIGO: '000001',
    ZZG_TITULO: 'Configurar ambiente de desenvolvimento',
    ZZG_DESCRI: 'Instalar Node.js, Angular CLI e dependências do projeto.',
    ZZG_SITUAC: '3',
    ZZG_USUINC: 'ADMIN',
    ZZG_DTINC: '20260101',
    ZZG_DTCONC: '20260103',
    subtarefas: [
      { ZZH_CODTAR: '000001', ZZH_CODIGO: '001', ZZH_DESCRI: 'Instalar Node.js', ZZH_RESPON: 'João Silva', ZZH_STATUS: '3', ZZH_DTCONC: '20260102' },
      { ZZH_CODTAR: '000001', ZZH_CODIGO: '002', ZZH_DESCRI: 'Instalar Angular CLI', ZZH_RESPON: 'João Silva', ZZH_STATUS: '3', ZZH_DTCONC: '20260103' }
    ]
  },
  {
    ZZG_CODIGO: '000002',
    ZZG_TITULO: 'Desenvolver tela de listagem de tarefas',
    ZZG_DESCRI: 'Criar componente Angular com tabela PO-UI para listar as tarefas do backend.',
    ZZG_SITUAC: '3',
    ZZG_USUINC: 'ADMIN',
    ZZG_DTINC: '20260105',
    ZZG_DTCONC: '20260108',
    subtarefas: [
      { ZZH_CODTAR: '000002', ZZH_CODIGO: '001', ZZH_DESCRI: 'Criar model Tarefa', ZZH_RESPON: 'Maria Souza', ZZH_STATUS: '3', ZZH_DTCONC: '20260106' },
      { ZZH_CODTAR: '000002', ZZH_CODIGO: '002', ZZH_DESCRI: 'Criar TarefasService', ZZH_RESPON: 'Maria Souza', ZZH_STATUS: '3', ZZH_DTCONC: '20260107' },
      { ZZH_CODTAR: '000002', ZZH_CODIGO: '003', ZZH_DESCRI: 'Montar colunas da po-table', ZZH_RESPON: 'Maria Souza', ZZH_STATUS: '3', ZZH_DTCONC: '20260108' }
    ]
  },
  {
    ZZG_CODIGO: '000003',
    ZZG_TITULO: 'Implementar formulário de tarefa',
    ZZG_DESCRI: 'Criar formulário reativo com campos de título, descrição e situação, usando PO-UI.',
    ZZG_SITUAC: '2',
    ZZG_USUINC: 'ADMIN',
    ZZG_DTINC: '20260110',
    subtarefas: [
      { ZZH_CODTAR: '000003', ZZH_CODIGO: '001', ZZH_DESCRI: 'Criar TarefaFormComponent', ZZH_RESPON: 'Carlos Lima', ZZH_STATUS: '3', ZZH_DTCONC: '20260111' },
      { ZZH_CODTAR: '000003', ZZH_CODIGO: '002', ZZH_DESCRI: 'Validações do formulário', ZZH_RESPON: 'Carlos Lima', ZZH_STATUS: '2' },
      { ZZH_CODTAR: '000003', ZZH_CODIGO: '003', ZZH_DESCRI: 'Integrar com a API REST', ZZH_RESPON: 'Carlos Lima', ZZH_STATUS: '1' }
    ]
  },
  {
    ZZG_CODIGO: '000004',
    ZZG_TITULO: 'Criar endpoints AdvPL REST',
    ZZG_DESCRI: 'Desenvolver o programa GerTaREST.prw com os métodos GET, POST, PUT e DELETE.',
    ZZG_SITUAC: '2',
    ZZG_USUINC: 'ADMIN',
    ZZG_DTINC: '20260112',
    subtarefas: [
      { ZZH_CODTAR: '000004', ZZH_CODIGO: '001', ZZH_DESCRI: 'Implementar GET (listar)', ZZH_RESPON: 'Pedro Costa', ZZH_STATUS: '3', ZZH_DTCONC: '20260113' },
      { ZZH_CODTAR: '000004', ZZH_CODIGO: '002', ZZH_DESCRI: 'Implementar POST (incluir)', ZZH_RESPON: 'Pedro Costa', ZZH_STATUS: '2' },
      { ZZH_CODTAR: '000004', ZZH_CODIGO: '003', ZZH_DESCRI: 'Implementar PUT (alterar)', ZZH_RESPON: 'Pedro Costa', ZZH_STATUS: '1' },
      { ZZH_CODTAR: '000004', ZZH_CODIGO: '004', ZZH_DESCRI: 'Implementar DELETE (excluir)', ZZH_RESPON: 'Pedro Costa', ZZH_STATUS: '1' }
    ]
  },
  {
    ZZG_CODIGO: '000005',
    ZZG_TITULO: 'Escrever documentação do projeto',
    ZZG_DESCRI: 'Atualizar README com instruções de setup, variáveis de ambiente e exemplos de uso da API.',
    ZZG_SITUAC: '1',
    ZZG_USUINC: 'ADMIN',
    ZZG_DTINC: '20260115',
    subtarefas: []
  },
  {
    ZZG_CODIGO: '000006',
    ZZG_TITULO: 'Deploy em ambiente de homologação',
    ZZG_DESCRI: 'Publicar o frontend e o backend no servidor de homologação e validar com o cliente.',
    ZZG_SITUAC: '4',
    ZZG_USUINC: 'ADMIN',
    ZZG_DTINC: '20260108',
    subtarefas: [
      { ZZH_CODTAR: '000006', ZZH_CODIGO: '001', ZZH_DESCRI: 'Build de produção Angular', ZZH_RESPON: 'Ana Ferreira', ZZH_STATUS: '4' },
      { ZZH_CODTAR: '000006', ZZH_CODIGO: '002', ZZH_DESCRI: 'Compilar RPO no Protheus', ZZH_RESPON: 'Ana Ferreira', ZZH_STATUS: '4' }
    ]
  }
];

let nextCodigo = 7;

function padCodigo(n: number): string {
  return String(n).padStart(6, '0');
}

export const mockInterceptor: HttpInterceptorFn = (req, next) => {
  if (!req.url.startsWith(MOCK_URL)) {
    return next(req);
  }

  const urlParts = req.url.replace(MOCK_URL, '').split('/').filter(Boolean);
  const codigo = urlParts[0] ?? null;

  // GET /api/gerenciadorTarefas  (listar, com filtros opcionais)
  if (req.method === 'GET' && !codigo) {
    const titulo = req.params.get('titulo')?.toLowerCase() ?? '';
    const descricao = req.params.get('descricao')?.toLowerCase() ?? '';
    let resultado = [...mockDb];
    if (titulo) resultado = resultado.filter(t => t.ZZG_TITULO.toLowerCase().includes(titulo));
    if (descricao) resultado = resultado.filter(t => t.ZZG_DESCRI.toLowerCase().includes(descricao));
    return of(new HttpResponse({ status: 200, body: resultado }));
  }

  // GET /api/gerenciadorTarefas/:codigo
  if (req.method === 'GET' && codigo) {
    const tarefa = mockDb.find(t => t.ZZG_CODIGO === codigo);
    if (!tarefa) return of(new HttpResponse({ status: 404, body: null }));
    return of(new HttpResponse({ status: 200, body: tarefa }));
  }

  // POST /api/gerenciadorTarefas
  if (req.method === 'POST') {
    const body = req.body as Tarefa;
    const nova: Tarefa = {
      ...body,
      ZZG_CODIGO: padCodigo(nextCodigo++),
      ZZG_DTINC: new Date().toISOString().slice(0, 10).replace(/-/g, ''),
      ZZG_USUINC: 'MOCK'
    };
    mockDb.push(nova);
    return of(new HttpResponse({ status: 201, body: nova }));
  }

  // PUT /api/gerenciadorTarefas/:codigo
  if (req.method === 'PUT' && codigo) {
    const idx = mockDb.findIndex(t => t.ZZG_CODIGO === codigo);
    if (idx === -1) return of(new HttpResponse({ status: 404, body: null }));
    mockDb[idx] = { ...mockDb[idx], ...(req.body as Tarefa) };
    return of(new HttpResponse({ status: 200, body: mockDb[idx] }));
  }

  // DELETE /api/gerenciadorTarefas/:codigo
  if (req.method === 'DELETE' && codigo) {
    mockDb = mockDb.filter(t => t.ZZG_CODIGO !== codigo);
    return of(new HttpResponse({ status: 204, body: null }));
  }

  return next(req);
};
