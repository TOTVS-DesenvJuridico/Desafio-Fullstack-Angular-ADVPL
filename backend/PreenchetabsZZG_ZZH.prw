#Include "Protheus.ch"

/*/{Protheus.doc} PopTab
Função para popular as tabelas ZZG (Tarefas) e ZZH (SubTarefas)
com alguns registros de exemplo para casos de teste.

@example
    U_PopTab("99", "01")
/*/
User Function PopTab(cEmp, cFil)
    Local aArea := GetArea()

    Default cEmp := "99"
    Default cFil := "01"

    RpcSetType(3)
    RpcSetEnv(cEmp, cFil)

    Processa({|| fGeraZZG()}, ;
             "Processando", ;
             "Gerando dados de teste nas tabelas ZZG/ZZH...")

    MsgInfo("Dados de teste incluidos em ZZG e ZZH.", "Atenção")

    RpcClearEnv()
    RestArea(aArea)

Return

/*---------------------------------------------------------------------*
 | fGeraZZG                                                            |
 | Gera Tarefas (ZZG) e SubTarefas (ZZH) de teste                      |
 *---------------------------------------------------------------------*/
Static Function fGeraZZG()
    Local aArea := GetArea()
    Local aTarefas := {}
    Local aSubs    := {}
    Local nI, nJ
    Local cCodTar  := ""
    Local cFilZZG  := xFilial("ZZG")
    Local cFilZZH  := xFilial("ZZH")

    // Tarefas de exemplo:
    // { Título, Descrição, Situação }
    aAdd(aTarefas, { "Implementar API de Tarefas", ;
                     "Criar endpoints REST para inclusão, alteração e consulta de tarefas.", ;
                     "1" }) // Pendente
    aAdd(aTarefas, { "Criar Tela Angular", ;
                     "Desenvolver tela Angular para manutenção de tarefas e subtarefas.", ;
                     "2" }) // Andamento
    aAdd(aTarefas, { "Documentar Projeto", ;
                     "Gerar documentação técnica e funcional do gerenciador de tarefas.", ;
                     "1" }) // Pendente

    // Subtarefas por tarefa:
    // Cada posição de aSubs é um array de subtarefas
    // Subtarefa: { Descrição, Responsavel, Status }
    aSubs := {}

    // Subtarefas da Tarefa 1
    aAdd(aSubs, {})
    aAdd(aSubs[1], { "Definir modelo de dados", "João Silva", "3" }) // Concluída
    aAdd(aSubs[1], { "Criar serviços básicos (CRUD)", "Maria Souza", "2" })
    aAdd(aSubs[1], { "Implementar tratamento de erros", "Carlos Lima", "1" })

    // Subtarefas da Tarefa 2
    aAdd(aSubs, {})
    aAdd(aSubs[2], { "Criar layout principal", "Ana Paula", "2" })
    aAdd(aSubs[2], { "Integrar com API", "Ricardo Alves", "1" })
    aAdd(aSubs[2], { "Implementar validações no formulário", "Eduardo Reis", "1" })

    // Subtarefas da Tarefa 3
    aAdd(aSubs, {})
    aAdd(aSubs[3], { "Documentar estrutura das tabelas ZZG/ZZH", "Mariana Costa", "1" })
    aAdd(aSubs[3], { "Escrever manual do usuário", "Pedro Santos", "1" })

    // Inclusão das tarefas e subtarefas
    DbSelectArea("ZZG")
    ZZG->(DbSetOrder(1)) // ZZG_FILIAL+ZZG_CODIGO

    DbSelectArea("ZZH")
    ZZH->(DbSetOrder(1)) // ZZH_FILIAL+ZZH_CODTAR+ZZH_CODIGO

    For nI := 1 To Len(aTarefas)

        // Próximo código da tarefa
        cCodTar := fNextZZG(cFilZZG)

        // Inclui registro em ZZG
        DbSelectArea("ZZG")
        RecLock("ZZG", .T.)
            ZZG->ZZG_FILIAL := cFilZZG
            ZZG->ZZG_CODIGO := cCodTar
            ZZG->ZZG_TITULO := aTarefas[nI][1]
            ZZG->ZZG_DESCRI := aTarefas[nI][2]
            ZZG->ZZG_SITUAC := aTarefas[nI][3]
            ZZG->ZZG_USUINC := 'teste'
            ZZG->ZZG_DTINC  := Date()
            // ZZG_DTCONC fica em branco por padrão (não concluída)
        ZZG->(MsUnlock())

        // Inclui subtarefas relacionadas na ZZH
        If nI <= Len(aSubs) .And. Len(aSubs[nI]) > 0
            For nJ := 1 To Len(aSubs[nI])
                fInsSub(cFilZZH, cCodTar, ;
                                 aSubs[nI][nJ][1], ; // Descrição
                                 aSubs[nI][nJ][2], ; // Responsável
                                 aSubs[nI][nJ][3])   // Status
            Next nJ
        EndIf

    Next nI

    RestArea(aArea)

Return

/*---------------------------------------------------------------------*
 | fNextZZG                                                            |
 | Gera próximo código texto (10) da ZZG para a filial                 |
 *---------------------------------------------------------------------*/
Static Function fNextZZG(cFil)
    Local aArea := GetArea()
    Local cCode := ""
    Local cKey  := ""
    Local nUlt  := 0

    DbSelectArea("ZZG")
    ZZG->(DbSetOrder(1)) // ZZG_FILIAL+ZZG_CODIGO

    cKey := cFil

    If ZZG->(DbSeek(cKey))
        ZZG->(DbGoBottom())
        If ZZG->ZZG_FILIAL == cFil
            nUlt := Val(AllTrim(ZZG->ZZG_CODIGO))
        EndIf
    EndIf

    cCode := StrZero(nUlt + 1, 10)

    RestArea(aArea)

Return cCode

/*---------------------------------------------------------------------*
 | fNextZZH                                                            |
 | Gera próximo código de subtarefa (10) por Tarefa+Filial             |
 *---------------------------------------------------------------------*/
Static Function fNextZZH(cFil, cCodTar)
    Local aArea := GetArea()
    Local cCode := ""
    Local cKey  := ""
    Local nUlt  := 0

    DbSelectArea("ZZH")
    ZZH->(DbSetOrder(1)) // ZZH_FILIAL+ZZH_CODTAR+ZZH_CODIGO

    cKey := cFil + cCodTar

    If ZZH->(DbSeek(cKey))
        // Vai para o último registro dessa tarefa/filial
        While !ZZH->(EoF()) .And. ;
              ZZH->ZZH_FILIAL == cFil .And. ;
              ZZH->ZZH_CODTAR == cCodTar
            nUlt := Val(AllTrim(ZZH->ZZH_CODIGO))
            ZZH->(DbSkip())
        EndDo
    EndIf

    cCode := StrZero(nUlt + 1, 10)

    RestArea(aArea)

Return cCode

/*---------------------------------------------------------------------*
 | fInsSub                                                             |
 *---------------------------------------------------------------------*/
Static Function fInsSub(cFil, cCodTar, cDescri, cRespon, cStatus)
    Local aArea := GetArea()
    Local cCodSub := ""

    DbSelectArea("ZZH")
    ZZH->(DbSetOrder(1))

    cCodSub := fNextZZH(cFil, cCodTar)

    RecLock("ZZH", .T.)
        ZZH->ZZH_FILIAL := cFil
        ZZH->ZZH_CODTAR := cCodTar
        ZZH->ZZH_CODIGO := cCodSub
        ZZH->ZZH_DESCRI := cDescri
        ZZH->ZZH_RESPON := cRespon
        ZZH->ZZH_STATUS := cStatus
        // ZZH_DTCONC si³ sera preenchido quando conclui­da na rotina normal
    ZZH->(MsUnlock())

    RestArea(aArea)

Return
