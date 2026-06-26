#include 'totvs.ch'

/*/{Protheus.doc} U_ZZTOOL
    @descr  Criacao e configuracao do dicionario de dados para
            o Gerenciador de Tarefas (ZZG/ZZH).
            Processa SX2, SX3 e SIX de cada tabela em sequencia.
    @type   User Function
    @author Dario 
    @version 1.1
/*/
Function U_ZZTOOL

    ZZTOOL('ZZG', .F.)
    ZZTOOL('ZZH', .F.)

    fwAlertInfo('Dicionario do Gerenciador de Tarefas atualizado.')

Return

/*/{Protheus.doc} ZZTOOL
    @descr  Orquestra a criacao de SX2, SX3 e SIX para a tabela informada
    @param  cTab  Alias da tabela (ZZG ou ZZH)
    @param  lMsg  Exibir mensagens de log durante o processo
/*/
Static Function ZZTOOL(cTab, lMsg)

    // oTools Private: acessivel pelas funcoes filhas fnSX2Z, fnSX3Z, fnSIXZ
    Private oTools := class_sxs():new()

    Default cTab := ''
    Default lMsg := .F.

    If Empty(cTab)
        Return
    EndIf

    fwMsgRun(, {|| fnSX2Z(cTab, lMsg)}, OemToAnsi('SX2 - ' + cTab), 'Aguarde...')
    fwMsgRun(, {|| fnSX3Z(cTab, lMsg)}, OemToAnsi('SX3 - ' + cTab), 'Aguarde...')
    fwMsgRun(, {|| fnSIXZ(cTab, lMsg)}, OemToAnsi('SIX - ' + cTab), 'Aguarde...')

Return

//--------------------------------------------------------------------
/*/{Protheus.doc} fnSX2Z
    @descr  Registra a tabela no SX2 (catalogo de tabelas)
            ZZG - Tarefas    | X2_UNICO: ZZG_FILIAL + ZZG_CODIGO
            ZZH - Subtarefas | X2_UNICO: ZZH_FILIAL + ZZH_CODIGO
/*/
Static Function fnSX2Z(cTab, lMsg)

    Local oSX2 := class_sx2():new()

    // Evita duplicidade: se ja existe no SX2, nao recria
    If SX2->(dbSetOrder(1), dbSeek(cTab))
        Return
    EndIf

    oSX2:x2_chave   := cTab
    oSX2:x2_arquivo := cTab + cEmpAnt + '0'
    oSX2:x2_path    := ''

    Do Case
        Case cTab == 'ZZG'
            oSX2:x2_descri := 'Tarefas'
            oSX2:x2_unico  := 'ZZG_FILIAL+ZZG_CODIGO'
        Case cTab == 'ZZH'
            oSX2:x2_descri := 'Subtarefas'
            oSX2:x2_unico  := 'ZZH_FILIAL+ZZH_CODIGO'
    End Case

    oTools:arq_sx2 := oSX2
    If oTools:put_sx2(lMsg)
        oTools:arq_sx2 := class_sx2():new()
    EndIf

Return

//--------------------------------------------------------------------
/*/{Protheus.doc} fnSX3Z
    @descr  Cria campos no SX3 para a tabela informada.


            Estrutura do aCampos (14 posicoes):
            [1]  campo       [2]  referencia  [3]  tipo    [4]  tamanho
            [5]  decimal     [6]  titulo      [7]  picture [8]  vlduser
            [9]  when        [10] obrigatorio [11] f3
            [12] cbox        [13] relacao     [14] defval
/*/
Static Function fnSX3Z(cTab, lMsg)

    Local oSX3    := Nil
    Local aCampos := array(0)
    Local x, lSX3

    // Opcoes do CBOX: usadas em ZZG_SITUAC e ZZH_STATUS
    Local cCbox   := '1=Pendente;2=Andamento;3=Concluida;4=Cancelada'
    // Valida que somente os codigos 1,2,3,4 sejam aceitos no CBOX
    Local cVldCbx := 'Pertence("1234")'
    // Valida codigo unico da Tarefa (SX8)
    Local cVldZzg := 'vazio() .or. ExistCHAV("ZZG")'
    // Valida codigo unico da Subtarefa (SX8)
    Local cVldZzh := 'vazio() .or. ExistCHAV("ZZH")'

    //--- ZZG - Tarefas (Master) ----------------------------------------
    // [1]campo     [2]ref      [3]  [4] [5]  [6]          [7]  [8]      [9]       [10] [11] [12]   [13] [14]
    If cTab == 'ZZG'

        aadd(aCampos,{'ZZG_FILIAL','C5_FILIAL',/**/,/**/, /**/, /**/        ,/**/ ,/**/    ,/**/    , .F.,/**/ ,''    ,''  ,''                              })
        aadd(aCampos,{'ZZG_CODIGO',''         ,'C' ,06  , 0   ,'Codigo'     ,'@!' ,cVldZzg ,'INCLUI', .T., ''  ,''    ,''  ,'GetSxNum("ZZG","ZZG_CODIGO",1)'})
        aadd(aCampos,{'ZZG_TITULO',''         ,'C' ,50  , 0   ,'Titulo'     ,'@!' ,''       ,''      , .T., ''  ,''    ,''  ,''                              })
        aadd(aCampos,{'ZZG_DESCRI',''         ,'M' ,10  , 0   ,'Descricao'  ,''   ,''       ,''      , .T., ''  ,''    ,''  ,''                              })
        aadd(aCampos,{'ZZG_SITUAC',''         ,'C' ,01  , 0   ,'Situacao'   ,'!'  ,cVldCbx  ,''      , .T., ''  ,cCbox ,''  ,''                              })
        aadd(aCampos,{'ZZG_USUINC',''         ,'C' ,06  , 0   ,'Usr.Inc.'   ,'@!' ,''       ,'INCLUI', .T., ''  ,''    ,''  ,'__cUserId'                     })
        aadd(aCampos,{'ZZG_DTINC' ,''         ,'D' ,08  , 0   ,'Dt.Incl.'   ,''   ,''       ,''      , .T., ''  ,''    ,''  ,'dDataBase'                     })
        aadd(aCampos,{'ZZG_DTCONC',''         ,'D' ,08  , 0   ,'Dt.Concl.'  ,''   ,''       ,''      , .F., ''  ,''    ,''  ,''                              })

    //--- ZZH - Subtarefas (Detail) ----------------------------------------
    ElseIf cTab == 'ZZH'

        aadd(aCampos,{'ZZH_FILIAL','C5_FILIAL',/**/,/**/, /**/, /**/        ,/**/ ,/**/    ,/**/    , .F.,/**/ ,''    ,''   ,''                              })
        // X3_RELACAO='' para ZZH_CODTAR. FK gerenciada pelo setRelation do MVC.
        // 'ZZG' causava "variable does not exist ZZG" no FWFORMGRIDMODEL.
        aadd(aCampos,{'ZZH_CODTAR',''         ,'C' ,06  , 0   ,'Cod.Tarefa' ,'@!' ,''       ,'INCLUI', .T., ''  ,''    ,''   ,''                             })
        aadd(aCampos,{'ZZH_CODIGO',''         ,'C' ,06  , 0   ,'Codigo'     ,'@!' ,cVldZzh  ,'INCLUI', .T., ''  ,''    ,''   ,'GetSxNum("ZZH","ZZH_CODIGO",1)'})
        aadd(aCampos,{'ZZH_DESCRI',''         ,'C' ,50  , 0   ,'Descricao'  ,'@!' ,''       ,''      , .T., ''  ,''    ,''   ,''                             })
        aadd(aCampos,{'ZZH_RESPON',''         ,'C' ,50  , 0   ,'Responsavel','@!' ,''       ,''      , .T., ''  ,''    ,''   ,''                             })
        aadd(aCampos,{'ZZH_STATUS',''         ,'C' ,01  , 0   ,'Status'     ,'!'  ,cVldCbx  ,''      , .T., ''  ,cCbox ,''   ,''                             })
        aadd(aCampos,{'ZZH_DTCONC',''         ,'D' ,08  , 0   ,'Dt.Concl.'  ,''   ,''       ,''      , .F., ''  ,''    ,''   ,''                             })

    EndIf

    If Len(aCampos) == 0
        Return
    EndIf

    oTools:arq_sx3 := array(0)

    For x := 1 To Len(aCampos)

        // Campo ja existe no SX3: pula criacao (nao sobrescreve via class)
        If SX3->(dbSetOrder(2), dbSeek(aCampos[x, 1]))
            Loop
        EndIf

        // Tenta herdar metadados do campo de referencia
        lSX3 := .F.
        If !Empty(aCampos[x, 2])
            lSX3 := SX3->(dbSetOrder(2), dbSeek(aCampos[x, 2]))
        EndIf

        oSX3 := class_sx3():new()

        // --- Propriedades SUPORTADAS por class_sx3 nesse build ---
        oSX3:x3_arquivo := cTab
        oSX3:x3_ordem   := StrZero(x, 02)
        oSX3:x3_campo   := aCampos[x, 1]
        oSX3:x3_tipo    := iif(lSX3, SX3->X3_TIPO,    aCampos[x, 3])
        oSX3:x3_tamanho := iif(lSX3, SX3->X3_TAMANHO, aCampos[x, 4])
        oSX3:x3_decimal := iif(lSX3, SX3->X3_DECIMAL, aCampos[x, 5])
        oSX3:x3_picture := iif(lSX3, SX3->X3_PICTURE, aCampos[x, 7])
        oSX3:x3_vlduser := aCampos[x, 8]
        oSX3:x3_when    := aCampos[x, 9]
        oSX3:x3_f3      := aCampos[x, 11]

        // Opcional: .F. no array esvazia x3_obrigat
        If !aCampos[x, 10]
            oSX3:x3_obrigat := ''
        EndIf

        // Heranca completa de campos FILIAL (nivel, browse, valid, when)
        If lSX3
            If '_FILIAL' $ aCampos[x, 1]
                oSX3:x3_usado  := SX3->X3_USADO
                oSX3:x3_nivel  := SX3->X3_NIVEL
                oSX3:x3_browse := SX3->X3_BROWSE
                oSX3:x3_valid  := SX3->X3_VALID
                oSX3:x3_when   := SX3->X3_WHEN
            EndIf
            oSX3:x3_grpsxg  := SX3->X3_GRPSXG
            oSX3:x3_titulo  := SX3->X3_TITULO
            oSX3:x3_descric := SX3->X3_DESCRIC
        EndIf

        // Titulo do array tem prioridade sobre o da referencia
        If !Empty(aCampos[x, 6])
            oSX3:x3_titulo  := aCampos[x, 6]
            oSX3:x3_descric := aCampos[x, 6]
        EndIf

        // x3_browse e suportado: define visibilidade no browse principal
        // NOTA: x3_cbox, x3_relacao e x3_defval NAO sao setados aqui
        //       pois class_sx3 nao os suporta. Sao aplicados em UpdDicZ.
        Do Case
            Case aCampos[x, 1] == 'ZZG_CODIGO' ; oSX3:x3_browse := 'S'
            Case aCampos[x, 1] == 'ZZG_TITULO'  ; oSX3:x3_browse := 'S'
            Case aCampos[x, 1] == 'ZZG_SITUAC'  ; oSX3:x3_browse := 'S'
            Case aCampos[x, 1] == 'ZZG_USUINC'  ; oSX3:x3_browse := 'N'
            Case aCampos[x, 1] == 'ZZG_DTINC'   ; oSX3:x3_browse := 'S'
            Case aCampos[x, 1] == 'ZZH_CODTAR'  ; oSX3:x3_browse := 'N'
        End Case

        aadd(oTools:arq_sx3, oSX3)

    Next

    // Passo 1: cria os campos com as propriedades suportadas
    oTools:put_sx3(lMsg)
    oTools:arq_sx3 := array(1, class_sx3():new())

    // Passo 2: aplica X3_CBOX, X3_RELACAO e X3_DEFVAL via RecLock
    // Executado sobre TODOS os campos (novos e existentes)
    UpdDicZ(aCampos)

Return

//--------------------------------------------------------------------
/*/{Protheus.doc} UpdDicZ
    @descr  Atualiza X3_CBOX e X3_RELACAO diretamente no SX3 via RecLock.

    @param  aCampos - Array de campos com 14 posicoes ([12]=cbox [13]=relacao)
/*/
Static Function UpdDicZ(aCampos)

    Local x    := 0
    

    For x := 1 To Len(aCampos)

        // Pula campos FILIAL (herdados de C5_FILIAL, sem CBOX/RELACAO propria)
        If '_FILIAL' $ aCampos[x, 1]
            Loop
        EndIf

        // Atualiza X3_CBOX e X3_RELACAO no SX3 para todos os campos (exceto FILIAL)
        // X3_RELACAO e SEMPRE atualizado, mesmo quando vazio ('')
        // Isso garante limpeza de valores incorretos (ex: ZZH_CODTAR que tinha 'ZZG')
        If SX3->(dbSetOrder(2), dbSeek(aCampos[x, 1]))
            RecLock('SX3', .F.)
            SX3->X3_CBOX    := aCampos[x, 12]   // Seta ou limpa CBOX
            SX3->X3_RELACAO := aCampos[x, 13]   // Seta ou limpa RELACAO
            MsUnLock()
        EndIf

    Next

Return

//--------------------------------------------------------------------
/*/{Protheus.doc} fnSIXZ
    @descr  Cria indices na SIX para as tabelas informadas.
            ZZG - Indice 1: ZZG_FILIAL + ZZG_CODIGO
            ZZH - Indice 1: ZZH_FILIAL + ZZH_CODIGO
            ZZH - Indice 2: ZZH_FILIAL + ZZH_CODTAR + ZZH_CODIGO
            (Indice 2 de ZZH referenciado como indexKey(2) no ZZTAR.prw)
/*/
Static Function fnSIXZ(cTab, lMsg)

    Local oIdx := Nil

    If cTab == 'ZZG'

        // Indice 1 - chave unica conforme X2_UNICO
        If !SIX->(dbSetOrder(1), dbSeek('ZZG'))
            oIdx              := class_six():new()
            oIdx:ix_indice    := 'ZZG'
            oIdx:ix_ordem     := '1'
            oIdx:ix_chave     := 'ZZG_FILIAL+ZZG_CODIGO'
            oIdx:ix_descricao := 'Codigo'
            oTools:arq_six    := oIdx
            If oTools:put_six(lMsg)
                oTools:arq_six := class_six():new()
            EndIf
        EndIf

    ElseIf cTab == 'ZZH'

        // Indice 1 - chave unica conforme X2_UNICO
        If !SIX->(dbSetOrder(1), dbSeek('ZZH'))
            oIdx              := class_six():new()
            oIdx:ix_indice    := 'ZZH'
            oIdx:ix_ordem     := '1'
            oIdx:ix_chave     := 'ZZH_FILIAL+ZZH_CODIGO'
            oIdx:ix_descricao := 'Codigo'
            oTools:arq_six    := oIdx
            If oTools:put_six(lMsg)
                oTools:arq_six := class_six():new()
            EndIf
        EndIf

        // Indice 2 - relacao master-detail (FILIAL+CODTAR+CODIGO)
        // Referenciado em ZZTAR.prw como ZZH->(indexKey(2)) no modeldef
        oIdx              := class_six():new()
        oIdx:ix_indice    := 'ZZH'
        oIdx:ix_ordem     := '2'
        oIdx:ix_chave     := 'ZZH_FILIAL+ZZH_CODTAR+ZZH_CODIGO'
        oIdx:ix_descricao := 'CodTarefa+Codigo'
        oTools:arq_six    := oIdx
        If oTools:put_six(lMsg)
            oTools:arq_six := class_six():new()
        EndIf

    EndIf

Return
