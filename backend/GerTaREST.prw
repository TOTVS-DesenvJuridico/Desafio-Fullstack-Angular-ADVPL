#INCLUDE "TOTVS.CH"
#INCLUDE "FWMVCDEF.CH"
#INCLUDE "FILTEREX.CH"

// Função  necessária para o pré-compilador localizar o fonte
User Function GerTaRESTModel()
Return

//-------------------------------------------------------------------
/*/{Protheus.doc} GerTaRESTModel
Classe REST do Gerenciador de Tarefas (ZZG/ZZH), baseada em FwRestModel.
Expõe CRUD de Tarefas (ZZG) e SubTarefas (ZZH) para a interface Web Angular.

Métodos públicos:
  GetData()   — Lista tarefas (GET /tarefas) ou detalha uma (GET /tarefas?codigo=xxx)
  SaveData()  — Inclui (POST) ou altera (PUT) uma tarefa
  DelData()   — Remove uma tarefa (DELETE)

@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Class GerTaRESTModel FROM FwRestModel
    Method New()
    Method Activate()
    Method GetTarefas()
    Method GetTarefa()
    Method GetSubtarefas()
    Method GetData()
    Method SaveData()
    Method DelData()
EndClass

//-------------------------------------------------------------------
/*/{Protheus.doc} New
Construtor da classe. Define o alias principal (ZZG) e o formato de
retorno como JSON.
@return Self
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method New() Class GerTaRESTModel
    ::SetAlias("ZZG")
    ::SetAsJson()
Return Self

//-------------------------------------------------------------------
/*/{Protheus.doc} Activate
Ativa a classe, posiciona na tabela ZZG pelo índice 1 e garante o
formato JSON (sobrescreve o lXml := .T. do método pai).
@return lActivate  Indica se a classe foi ativada.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method Activate() Class GerTaRESTModel
    Default ::lDebug := .F.
    DbSelectArea("ZZG")
    ZZG->(DbSetOrder(1))
    ::lXml := .F.   // Mantém modo JSON
Return ::lActivate := .T.

//-------------------------------------------------------------------
/*/{Protheus.doc} GetTarefas
Retorna array com todas as tarefas ativas de ZZG.
Aceita filtros opcionais via QueryString: "titulo" e "descricao".
@return aTarefas  Array de arrays com os campos de cada tarefa.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method GetTarefas() Class GerTaRESTModel
    Local aTarefas := {}
    Local cTitulo  := ""
    Local cDescri  := ""
    Local cWhere   := ""
    Local cQuery   := ""
    Local cAlias   := GetNextAlias()

    cTitulo := ::GetQSValue("titulo")
    cDescri := ::GetQSValue("descricao")

    cWhere := " ZZG_FILIAL = '" + xFilial("ZZG") + "' AND D_E_L_E_T_ = ' ' "

    If !Empty(cTitulo)
        cWhere += " AND ZZG_TITULO LIKE '%" + NoChar(cTitulo) + "%' "
    EndIf
    If !Empty(cDescri)
        cWhere += " AND ZZG_DESCRI LIKE '%" + NoChar(cDescri) + "%' "
    EndIf

    cQuery := " SELECT ZZG_CODIGO, ZZG_TITULO, ZZG_DESCRI, ZZG_SITUAC, ZZG_USUINC, ZZG_DTCONC, ZZG_DTINC " + ;
              " FROM " + RetSqlName("ZZG") + " ZZG " + ;
              " WHERE " + cWhere + " ORDER BY ZZG_CODIGO "

    DbQuery(cQuery, cAlias)
    (cAlias)->(DbGoTop())
    While !(cAlias)->(Eof())
        aAdd(aTarefas, {;
            "ZZG_CODIGO", (cAlias)->ZZG_CODIGO,;
            "ZZG_TITULO", (cAlias)->ZZG_TITULO,;
            "ZZG_DESCRI", (cAlias)->ZZG_DESCRI,;
            "ZZG_SITUAC", (cAlias)->ZZG_SITUAC,;
            "ZZG_USUINC", (cAlias)->ZZG_USUINC,;
            "ZZG_DTCONC", IIf(Empty((cAlias)->ZZG_DTCONC), "", DtoC((cAlias)->ZZG_DTCONC)),;
            "ZZG_DTINC" , IIf(Empty((cAlias)->ZZG_DTINC),  "", DtoC((cAlias)->ZZG_DTINC))})
        (cAlias)->(DbSkip())
    EndDo
    (cAlias)->(DbCloseArea())

Return aTarefas

//-------------------------------------------------------------------
/*/{Protheus.doc} GetTarefa
Localiza e retorna um JsonObject com os dados de uma tarefa e suas
subtarefas (chave "subtarefas").
@param  cId      Código da tarefa (ZZG_CODIGO).
@return oTarefa  JsonObject com os campos da tarefa e subtarefas.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method GetTarefa(cId) Class GerTaRESTModel
    Local oTarefa := JsonObject():New()

    DbSelectArea("ZZG")
    ZZG->(DbSetOrder(1))
    If ZZG->(DbSeek(xFilial("ZZG") + AllTrim(cId)))
        oTarefa["ZZG_CODIGO"] := ZZG->ZZG_CODIGO
        oTarefa["ZZG_TITULO"] := ZZG->ZZG_TITULO
        oTarefa["ZZG_DESCRI"] := ZZG->ZZG_DESCRI
        oTarefa["ZZG_SITUAC"] := ZZG->ZZG_SITUAC
        oTarefa["ZZG_USUINC"] := ZZG->ZZG_USUINC
        oTarefa["ZZG_DTCONC"] := IIf(Empty(ZZG->ZZG_DTCONC), "", DtoC(ZZG->ZZG_DTCONC))
        oTarefa["ZZG_DTINC"]  := IIf(Empty(ZZG->ZZG_DTINC),  "", DtoC(ZZG->ZZG_DTINC))
        oTarefa["subtarefas"] := Self:GetSubtarefas(cId)
    EndIf

Return oTarefa

//-------------------------------------------------------------------
/*/{Protheus.doc} GetSubtarefas
Retorna array de JsonObjects com as subtarefas vinculadas a uma tarefa.
@param  cCodTar  Código da tarefa pai (ZZH_CODTAR).
@return aSub     Array de JsonObjects com os campos de cada subtarefa.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method GetSubtarefas(cCodTar) Class GerTaRESTModel
    Local aSub   := {}
    Local oSub   := Nil
    Local cQuery := ""
    Local cAlias := GetNextAlias()

    cQuery := " SELECT ZZH_CODIGO, ZZH_DESCRI, ZZH_RESPON, ZZH_STATUS, ZZH_DTCONC " + ;
              " FROM " + RetSqlName("ZZH") + " ZZH " + ;
              " WHERE ZZH_FILIAL = '" + xFilial("ZZH") + "'" + ;
              "   AND ZZH_CODTAR = '" + cCodTar + "'" + ;
              "   AND D_E_L_E_T_ = ' ' ORDER BY ZZH_CODIGO "

    DbQuery(cQuery, cAlias)
    (cAlias)->(DbGoTop())
    While !(cAlias)->(Eof())
        oSub := JsonObject():New()
        oSub["ZZH_CODIGO"] := (cAlias)->ZZH_CODIGO
        oSub["ZZH_DESCRI"] := (cAlias)->ZZH_DESCRI
        oSub["ZZH_RESPON"] := (cAlias)->ZZH_RESPON
        oSub["ZZH_STATUS"] := (cAlias)->ZZH_STATUS
        oSub["ZZH_DTCONC"] := IIf(Empty((cAlias)->ZZH_DTCONC), "", DtoC((cAlias)->ZZH_DTCONC))
        aAdd(aSub, oSub)
        (cAlias)->(DbSkip())
    EndDo
    (cAlias)->(DbCloseArea())

Return aSub

//-------------------------------------------------------------------
/*/{Protheus.doc} GetData
Override de FwRestModel:GetData().
Sem código (QS "codigo" vazio)  ? retorna lista JSON de todas as tarefas.
Com código (QS "codigo"=xxx)    ? retorna JSON da tarefa + subtarefas.
@param  lFieldDetail   (não utilizado — mantido por compatibilidade)
@param  lFieldVirtual  (não utilizado — mantido por compatibilidade)
@param  lFieldEmpty    (não utilizado — mantido por compatibilidade)
@param  lFirstLevel    (não utilizado — mantido por compatibilidade)
@param  lInternalID    (não utilizado — mantido por compatibilidade)
@return cRet  String JSON da resposta.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method GetData(lFieldDetail, lFieldVirtual, lFieldEmpty, lFirstLevel, lInternalID) Class GerTaRESTModel
    Local cId  := ::GetQSValue("codigo")
    Local cRet := ""

    If !Empty(cId)
        cRet := ::GetTarefa(cId):ToJson()
    Else
        cRet := FWJsonSerialize(::GetTarefas(), .F.)
    EndIf

Return cRet

//-------------------------------------------------------------------
/*/{Protheus.doc} SaveData
Override de FwRestModel:SaveData().
cPK vazio (POST) ? Inclusão de nova tarefa em ZZG.
cPK informado (PUT) ? Alteração da tarefa cPK em ZZG.
O corpo cData deve ser um JSON com os campos da ZZG.
@param  cPK    Código da tarefa para alteração; vazio para inclusão.
@param  cData  Corpo JSON da requisição.
@param  cError Retorna mensagem de erro em caso de falha.
@return lRet   .T. se a operação foi concluída com sucesso.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method SaveData(cPK, cData, cError) Class GerTaRESTModel
    Local oJson   := JsonObject():New()
    Local cCodigo := ""
    Local lRet    := .F.

    Default cData := ""

    If Empty(cData)
        cError := "Corpo da requisição não informado."
        Return lRet
    EndIf

    oJson:FromJson(cData)

    If Empty(cPK)
        // POST — Inclusão de nova tarefa
        cCodigo := GetSXENum("ZZG", "ZZG_CODIGO")
        RecLock("ZZG", .T.)
        ZZG->ZZG_FILIAL := xFilial("ZZG")
        ZZG->ZZG_CODIGO := cCodigo
        ZZG->ZZG_TITULO := SubStr(oJson["ZZG_TITULO"], 1, 50)
        ZZG->ZZG_DESCRI := oJson["ZZG_DESCRI"]
        ZZG->ZZG_SITUAC := IIf(Empty(oJson["ZZG_SITUAC"]), "1", SubStr(oJson["ZZG_SITUAC"], 1, 1))
        ZZG->ZZG_USUINC := __cUserId
        ZZG->ZZG_DTINC  := dDataBase
        ZZG->ZZG_DTCONC := CtoD("")
        ZZG->(MsUnlock())
        lRet := .T.
    Else
        // PUT — Alteração de tarefa existente
        DbSelectArea("ZZG")
        ZZG->(DbSetOrder(1))
        If ZZG->(DbSeek(xFilial("ZZG") + AllTrim(cPK)))
            RecLock("ZZG", .F.)
            ZZG->ZZG_TITULO := SubStr(oJson["ZZG_TITULO"], 1, 50)
            ZZG->ZZG_DESCRI := oJson["ZZG_DESCRI"]
            ZZG->ZZG_SITUAC := SubStr(oJson["ZZG_SITUAC"], 1, 1)
            If oJson:HasProperty("ZZG_DTCONC")
                ZZG->ZZG_DTCONC := CtoD(oJson["ZZG_DTCONC"])
            EndIf
            ZZG->(MsUnlock())
            lRet := .T.
        Else
            cError := i18n("Tarefa não encontrada: '#1' na tabela ZZG", {cPK})
        EndIf
    EndIf

Return lRet

//-------------------------------------------------------------------
/*/{Protheus.doc} DelData
Override de FwRestModel:DelData().
Marca o registro da tarefa cPK como deletado em ZZG (DbDelete).
@param  cPK    Código da tarefa a ser removida.
@param  cError Retorna mensagem de erro em caso de falha.
@return lRet   .T. se a tarefa foi removida com sucesso.
@author Desafio Fullstack - ECJ
@since 07/03/2026
@version 1.0
/*/
//-------------------------------------------------------------------
Method DelData(cPK, cError) Class GerTaRESTModel
    Local lRet := .F.

    If Empty(cPK)
        cError := "Código da tarefa não informado."
        Return lRet
    EndIf

    DbSelectArea("ZZG")
    ZZG->(DbSetOrder(1))
    If ZZG->(DbSeek(xFilial("ZZG") + AllTrim(cPK)))
        ZZG->(RecLock("ZZG", .F.))
        ZZG->(DbDelete())
        ZZG->(MsUnlock())
        lRet := .T.
    Else
        cError := i18n("Tarefa não encontrada: '#1' na tabela ZZG", {cPK})
    EndIf

Return lRet
