#Include "Totvs.ch"
#Include "PROTHEUS.ch"
#Include "FWMVCDef.ch"

/*/{Protheus.doc} Gerenciador de Tarefas - Tela (MVC)
Rotina de tela do Gerenciador de Tarefas no Protheus.
MenuDef, ViewDef e ModelDef para browse/form de Tarefas e SubTarefas.
Tabelas: ZZG (Tarefas), ZZH (SubTarefas).
@since 08/03/2025
@version 1.0
*/

//-------------------------------------------------------------------
// Ponto de entrada - Rotina no menu Protheus
//-------------------------------------------------------------------
User Function GerTarefas()
	Local aArea     := GetArea()
    Local oBrowse   := Nil
	
    oBrowse := FWMBrowse():New()
	oBrowse:SetAlias("ZZG")
	oBrowse:SetDescription("Gerenciador de Tarefas")
	oBrowse:Activate()
	
    RestArea(aArea)
Return

//-------------------------------------------------------------------
// MenuDef - Define o menu da rotina no Protheus
//-------------------------------------------------------------------
Static Function MenuDef()
	Local aRotina := {}
	
	ADD OPTION aRotina TITLE "Visualizar" ACTION "VIEWDEF.GerTarefas" OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE "Incluir"    ACTION "VIEWDEF.GerTarefas" OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE "Alterar"    ACTION "VIEWDEF.GerTarefas" OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE "Excluir"    ACTION "VIEWDEF.GerTarefas" OPERATION 5 ACCESS 0
	
Return aRotina

//-------------------------------------------------------------------
// ModelDef - Regras de negócio e estrutura do modelo
//-------------------------------------------------------------------
Static Function ModelDef()
	Local oModel     := Nil
	Local oStructZZG := FWFormStruct(1,"ZZG")
	Local oStructZZH := FWFormStruct(1,"ZZH")
	
	// Cria o modelo de dados
	oModel := MPFormModel():New("GerTarefas", /*bPreValid*/, {|oModel| ValidaZZG(oModel)}, /*bCommit*/, /*bCancel*/)
	
	// Adiciona o componente de Tarefas (Mestre)
	oModel:AddFields("ZZGMASTER", /*cOwner*/, oStructZZG,/*bPreValid*/, /*bPosValid*/)
	oModel:AddGrid("ZZHDETAIL", "ZZGMASTER", oStructZZH, /*bLinePre*/, /*bLinePos*/, /*bPre*/, /*bPos*/, /*bLoad*/)
	oStructZZG:SetProperty("ZZG_CODIGO", MODEL_FIELD_WHEN, {|| INCLUI})

	
	// Adiciona o componente de SubTarefas (Detalhe)
	oModel:SetRelation("ZZGMASTER", {{"ZZH_FILIAL", "xFilial('ZZH')"}, {"ZZH_CODTAR", "ZZG_CODIGO"}}, ZZH->(IndexKey(1)))
	oModel:GetModel("ZZGMASTER"):SetDescription("Tarefas")
	oModel:GetModel("ZZHDETAIL"):SetDescription({"SubTarefas"})
	
	
Return oModel

//-------------------------------------------------------------------
// ViewDef - Define a interface (browse/form) no Protheus
//-------------------------------------------------------------------
Static Function ViewDef()
	Local oModel     := Nil
	Local oView      := Nil
	Local oStructZZG := FWFormStruct(2, "ZZG")
	Local oStructZZH := FWFormStruct(2, "ZZH")
	
	// Remove o campo ZZH_CODTAR da estrutura da view (já vem da relação)
	//oStructZZH:RemoveField("ZZH_CODTAR")
	oModel := FWLoadModel("GerTarefas")
	// Cria a view
	oView := FWFormView():New()
    
	oView:SetModel(oModel)
	
	// Adiciona os campos de Tarefas (Mestre)
	oView:AddField("VIEW_ZZG", oStructZZG, "ZZGMASTER")
	oView:CreateHorizontalBox("SUPERIOR", 50)
	oView:SetOwnerView("VIEW_ZZG", "SUPERIOR")
	
	// Adiciona a grid de SubTarefas (Detalhe)
	oView:AddGrid("VIEW_ZZH", oStructZZH, "ZZHDETAIL")
	oView:CreateHorizontalBox("INFERIOR", 50)
	oView:SetOwnerView("VIEW_ZZH", "INFERIOR")
	
	// Títulos
	oView:EnableTitleView("VIEW_ZZG", "Tarefas")
	oView:EnableTitleView("VIEW_ZZH", "SubTarefas")
	
	// Permite incrementar o código da subtarefa
	oView:AddIncrementField("VIEW_ZZH", "ZZH_CODIGO")
	
Return oView

//-------------------------------------------------------------------
// ValidaZZG - Validações da Tarefa (ZZG)
// - Situação apenas 1,2,3,4
// - Data Conclusão >= Data Inclusão
// - Concluir tarefa só se todas as subtarefas estiverem concluídas
//-------------------------------------------------------------------
Static Function ValidaZZG(oModel)
	Local lRet       := .T.
	Local oModelZZG  := oModel:GetModel("ZZGMASTER")
	Local oModelZZH  := oModel:GetModel("ZZHDETAIL")
	Local cSituac    := oModelZZG:GetValue("ZZG_SITUAC")
	Local dDtInc     := oModelZZG:GetValue("ZZG_DTINC")   // Data Inclusão
	Local dDtConc    := oModelZZG:GetValue("ZZG_DTCONC")  // Data Conclusão
	Local nI         := 0
	
	// 1. Situação deve ser 1, 2, 3 ou 4
	If !cSituac $ "1234"
		Help(,, "ValidaZZG",, "Situação inválida. Use: 1=Pendente, 2=Andamento, 3=Concluída, 4=Cancelada.", 1, 0)
		Return .F.
	EndIf
	
	// 2. Data de Conclusão não pode ser menor que Data de Inclusão
	If !Empty(dDtConc) .And. !Empty(dDtInc) .And. dDtConc < dDtInc
		Help(,, "ValidaZZG",, "Data de Conclusão não pode ser menor que a Data de Inclusão.", 1, 0)
		Return .F.
	EndIf
	
	// 3. Se está concluindo a tarefa (Situação = 3), validar subtarefas
	If cSituac == "3"
		If oModelZZH != Nil .And. oModelZZH:Length() > 0
			For nI := 1 To oModelZZH:Length()
				oModelZZH:GoLine(nI)
				If !oModelZZH:IsDeleted() .And. oModelZZH:GetValue("ZZH_STATUS") == "1"  // Pendente
					Help(,, "ValidaZZG",, "Não é possível concluir a tarefa: existe SubTarefa Pendente. Conclua ou cancele todas as SubTarefas.", 1, 0)
					Return .F.
				EndIf
			Next nI
		EndIf
	EndIf
	
Return lRet


