#include 'totvs.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} U_ZZTAR
    Gerenciador de Tarefas - ADVPL MVC
    Master : ZZG - Tarefas
    Detail : ZZH - Subtarefas
    @type  Function
    @autor Dario Leandro
/*/
Function U_ZZTAR

   
    Private aRotina := menudef()
    Private oBrowse := fwMBrowse():new()

    oBrowse:setAlias('ZZG')
    oBrowse:setDescription('Gerenciador de Tarefas')
    oBrowse:setExecuteDef(4)

    // Legenda por situacao 
    oBrowse:addLegend("ZZG_SITUAC == '1'", 'AMARELO',   'Pendente',  '1')
    oBrowse:addLegend("ZZG_SITUAC == '2'", 'BR_LARANJA','Andamento', '1')
    oBrowse:addLegend("ZZG_SITUAC == '3'", 'VERDE',     'Concluida', '1')
    oBrowse:addLegend("ZZG_SITUAC == '4'", 'VERMELHO',  'Cancelada', '1')

    oBrowse:activate()

Return

//-------------------------------------------------------------------
Static Function menudef

    Local aRotina := array(0)

    ADD OPTION aRotina TITLE 'Pesquisar'  ACTION 'axPesqui'      OPERATION 1 ACCESS 0
    ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.ZZTAR' OPERATION 2 ACCESS 0
    ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.ZZTAR' OPERATION 3 ACCESS 0
    ADD OPTION aRotina TITLE 'Alterar'    ACTION 'VIEWDEF.ZZTAR' OPERATION 4 ACCESS 0
    ADD OPTION aRotina TITLE 'Excluir'    ACTION 'VIEWDEF.ZZTAR' OPERATION 5 ACCESS 0

Return aRotina

//-------------------------------------------------------------------
/*/{Protheus.doc} viewdef
    Construcao da interface grafica
    - fwFormStruct tipo 2 (view)
    - ZZH_CODTAR filtrado da view (FK auto-preenchida pelo setRelation)
    - MVC_VIEW_CANCHANGE para campos somente leitura
    - fwLoadModel + fwFormView
    - addField, addGrid, addIncrementView
    - createHorizontalBox + setOwnerView
/*/
Static Function viewdef

    Local oView
    Local oModel
    Local oStructZZG
    Local oStructZZH

    // Tipo 2 = estrutura de exibicao (view)
    // ZZH_CODTAR excluido da view (FK gerenciada pelo setRelation)
    oStructZZG := fwFormStruct(2, 'ZZG')
    oStructZZH := fwFormStruct(2, 'ZZH', {|cCampo| .not. AllTrim(cCampo) $ 'ZZH_CODTAR'})

    oModel := fwLoadModel('ZZTAR')
    oView  := fwFormView():new()

    // Campos somente leitura na tela (preenchidos automaticamente)
    oStructZZG:setProperty('ZZG_USUINC', MVC_VIEW_CANCHANGE, .F.)
    oStructZZG:setProperty('ZZG_DTINC',  MVC_VIEW_CANCHANGE, .F.)

    oView:setModel(oModel)
    oView:addField('ZZGMAS', oStructZZG, 'ZZGMAS')
    oView:addGrid('ZZHDET',  oStructZZH, 'ZZHDET')
    oView:addIncrementView('ZZHDET', 'ZZH_CODIGO')
    oView:createHorizontalBox('BOXZZG', 40)
    oView:createHorizontalBox('BOXZZH', 60)
    oView:setOwnerView('ZZGMAS', 'BOXZZG')
    oView:setOwnerView('ZZHDET', 'BOXZZH')

Return oView

//-------------------------------------------------------------------
/*/{Protheus.doc} modeldef
    Construcao da regra de negocio:
    - bModelPre, bModelPos, bCommit, bCancel
    - bLinePre, bGridPre, bLinePos, bGridPos, bGridLoad (callbacks grid)
    - fwFormStruct tipo 1 (model)
    - MODEL_FIELD_INIT: auto-numeracao ZZG_CODIGO (= getSxeNum Z51_NUMERO)
    - MODEL_FIELD_WHEN: campos so editaveis na inclusao
    - MODEL_FIELD_VALID: validacao por campo via vValid()
    - mpFormModel():new com todos os 5 parametros
    - addFields, setPrimaryKey
    - addGrid com todos os callbacks 
    - setUniqueLine, setOptional, setRelation
/*/
Static Function modeldef

    Local oModel
    Local oStructZZG
    Local oStructZZH
    Local bModelPre  := {|oModel| .T.}
    Local bModelPos  := {|oModel| VldPos(oModel)}
    Local bCommit    := {|oModel| fCommit(oModel)}
    Local bCancel    := {|oModel| fCancel(oModel)}
    Local bLinePre   := {|oGridModel,nLine,cAction,cField,xValue,xCurrentValue| vGridPre(oGridModel,nLine,cAction,cField,xValue,xCurrentValue,1)}
    Local bGridPre   := {|oGridModel,nLine,cAction,cField,xValue,xCurrentValue| vGridPre(oGridModel,nLine,cAction,cField,xValue,xCurrentValue,2)}
    Local bLinePos   := {|oGridModel,nLine| vGridPos(oGridModel,nLine,1)}
    Local bGridPos   := {|oGridModel,nLine| vGridPos(oGridModel,nLine,2)}
    Local bGridLoad  := {|oGridModel,lCopy| vGridLoad(oGridModel,lCopy)}

    // Tipo 1 = estrutura do model (regras e persistencia)
    oStructZZG := fwFormStruct(1, 'ZZG')
    oStructZZH := fwFormStruct(1, 'ZZH')

    // Blocos sem Local = Private 
    bWhenInc := {|| oModel:getOperation() == 3}
    bValid   := {|| vValid()}

    // ZZG_CODIGO: numeracao automatica 
    oStructZZG:setProperty('ZZG_CODIGO', MODEL_FIELD_INIT, {|| getSxeNum("ZZG","ZZG_CODIGO")})
    oStructZZG:setProperty('ZZG_USUINC', MODEL_FIELD_INIT, {|| __cUserId})
    oStructZZG:setProperty('ZZG_DTINC',  MODEL_FIELD_INIT, {|| dDataBase})

    // Campos editaveis somente na inclusao (op=3)
    oStructZZG:setProperty('ZZG_CODIGO', MODEL_FIELD_WHEN, bWhenInc)
    oStructZZG:setProperty('ZZG_USUINC', MODEL_FIELD_WHEN, bWhenInc)
    oStructZZG:setProperty('ZZG_DTINC',  MODEL_FIELD_WHEN, bWhenInc)

    // Validacao por campo em todos os campos 
    oStructZZG:setProperty('*', MODEL_FIELD_VALID, bValid)
    oStructZZH:setProperty('*', MODEL_FIELD_VALID, bValid)

    oModel := mpFormModel():new('MODEL_ZZTAR', bModelPre, bModelPos, bCommit, bCancel)
    oModel:setDescription('Gerenciador de Tarefas')

    // Master ZZG
    oModel:addFields('ZZGMAS',, oStructZZG)
    oModel:setPrimaryKey({'ZZG_FILIAL', 'ZZG_CODIGO'})

    // Detail ZZH com todos os callbacks 
    oModel:addGrid('ZZHDET', 'ZZGMAS', oStructZZH, bLinePre, bLinePos, bGridPre, bGridPos, bGridLoad)
    oModel:getModel('ZZHDET'):setUniqueLine({'ZZH_CODIGO'})
    oModel:setOptional('ZZHDET', .T.)

    // Relacao master-detail via string da chave do indice 2 de ZZH
    // (ZZH pode nao estar aberto em modeldef - usamos string em vez de ZZH->(indexKey(2)))
    oModel:setRelation('ZZHDET', {;
        {'ZZH_FILIAL', 'xFilial("ZZH")'},;
        {'ZZH_CODTAR', 'ZZG_CODIGO'}},;
        'ZZH_FILIAL+ZZH_CODTAR+ZZH_CODIGO')

Return oModel

//-------------------------------------------------------------------
/*/{Protheus.doc} vValid
    Validacao imediata por campo (MODEL_FIELD_VALID).
    Da feedback ao usuario enquanto edita, mas a GARANTIA final
    das regras esta no VldPos (bModelPos), que sempre roda ao salvar.
    readvar() retorna o campo que disparou 

    REGRA 3 (datas): validada aqui na hora que o usuario digita a data.
/*/
Static Function vValid

    Local lValid := .T.
    Local cCampo := StrTran(ReadVar(), "M->", "")
    Local oModel := fwModelActive()
    Local oMas   := oModel:getModel('ZZGMAS')
    Local dInc   := CtoD('')
    Local dConc  := CtoD('')

    // REGRA 3: feedback imediato ao digitar a data de conclusao
    If cCampo == 'ZZG_DTCONC'
        dInc  := oMas:getValue('ZZG_DTINC')
        dConc := oMas:getValue('ZZG_DTCONC')
        If !Empty(dConc) .And. !Empty(dInc) .And. dConc < dInc
            lValid := .F.
            Help('', 1, 'VldDt', '', ;
                'Data de Conclusao nao pode ser anterior a Data de Inclusao.', 1, 0)
        EndIf
    EndIf

Return lValid

//-------------------------------------------------------------------
/*/{Protheus.doc} VldPos
    Pos-validacao do MODELO (bModelPos). SEMPRE roda ao salvar,
    independente de quais campos o usuario tocou. E aqui que as
    regras de negocio do teste sao garantidas.

    Ordem importa:
    REGRA 1 (auto-conclusao) roda PRIMEIRO - pode mudar a situacao.
    REGRA 2 (bloqueio com pendente) roda DEPOIS - valida o resultado.
    REGRA 3 (datas) roda por ultimo.

    @param  oModel Modelo ativo
    @return .T. permite gravar / .F. bloqueia
/*/
Static Function VldPos(oModel)

    Local oMas   := oModel:getModel('ZZGMAS')
    Local oGrd   := oModel:getModel('ZZHDET')
    Local nOper  := oModel:getOperation()
    Local cSit   := ''
    Local dInc   := CtoD('')
    Local dConc  := CtoD('')
    Local nRows  := 0
    Local nConc  := 0   // Subtarefas Concluidas (status '3')
    Local nPend  := 0   // Subtarefas Pendentes  (status '1')
    Local nI     := 0
    Local lOk    := .T.

    // Visualizacao (2) e Exclusao (5): sem validacao de negocio
    If nOper == 2 .Or. nOper == 5
        Return .T.
    EndIf

    nRows := oGrd:length()

    // Conta subtarefas por status
    For nI := 1 To nRows
        oGrd:goLine(nI)
        Do Case
            Case oGrd:getValue('ZZH_STATUS') == '3' ; nConc++
            Case oGrd:getValue('ZZH_STATUS') == '1' ; nPend++
        End Case
    Next nI

    cSit := oMas:getValue('ZZG_SITUAC')

    // REGRA 1: se TODAS as subtarefas concluidas -> conclui a tarefa
    If nRows > 0 .And. nConc == nRows
        oMas:setValue('ZZG_SITUAC', '3')
        cSit := '3'
    EndIf

    // REGRA 2: nao permite tarefa Concluida com subtarefa Pendente
    // Vale para mudanca manual OU quando ja estava concluida e tem pendente
    If cSit == '3' .And. nPend > 0
        lOk := .F.
        Help('', 1, 'VldSit', '', ;
            'Existem subtarefas pendentes. Conclua-as antes de concluir a tarefa.', 1, 0)
        Return lOk
    EndIf

    // REGRA 3: data de conclusao nao pode ser anterior a data de inclusao
    dInc  := oMas:getValue('ZZG_DTINC')
    dConc := oMas:getValue('ZZG_DTCONC')
    If !Empty(dConc) .And. !Empty(dInc) .And. dConc < dInc
        lOk := .F.
        Help('', 1, 'VldDt', '', ;
            'Data de Conclusao nao pode ser anterior a Data de Inclusao.', 1, 0)
    EndIf

Return lOk

//-------------------------------------------------------------------
/*/{Protheus.doc} fCommit
    Gravacao efetiva 
    Regras de negocio ficam no VldPos (bModelPos), que ja rodou aqui.
    Este fCommit so persiste e confirma a numeracao SX8.
/*/
Static Function fCommit(oModel)

    Local lCommit := .F.

    // fwFormCommit: gravacao efetiva no banco obrigatorio 
    lCommit := fwFormCommit(oModel)

    // ConfirmSX8: confirma a numeracao automatica reservada pelo getSxeNum.
    // SEM isso, o contador SX8 nao avanca e o proximo registro tenta o
    // mesmo codigo, gerando "duplicar valor da chave viola unicidade".
    If lCommit .And. __lSX8
        ConfirmSX8()
    EndIf

Return lCommit

//-------------------------------------------------------------------
/*/{Protheus.doc} fCancel
    Cancelamento da operacao + rollback SX8 
/*/
Static Function fCancel(oModel)

    Local lCancel := fwFormCancel(oModel)

    If lCancel
        If __lSX8
            rollbackSX8()
        EndIf
    EndIf

Return lCancel

//-------------------------------------------------------------------
// Callbacks do grid - stubs necessarios para addGrid 
Static Function vGridPre(oGridModel, nLine, cAction, cField, xValue, xCurrentValue, nOpc)
    Local lValid := .T.
Return lValid

Static Function vGridPos(oGridModel, nLine, nOpc)
    Local lValid := .T.
Return lValid

/*/{Protheus.doc} vGridLoad
    Carregamento do grid - formLoadGrid e obrigatorio 
/*/
Static Function vGridLoad(oGridModel, lCopy)
    Local aRetorno := formLoadGrid(oGridModel, lCopy)
Return aRetorno
