 /*
    * Procedimiento que homologa los formulario: Realiza la homologación 
    * del formulario v2 y crea el registro en las tablas de declaraciones v1.
    * creación      : 17/01/2024
    * modificación  : 17/01/2024
    * Luis Ariza
    */
    procedure prc_hg_formulario(p_cdgo_clnte                 in number,
                                p_id_sjto_impsto              in number,
                               p_id_dclrcion_v2              in number,
                               p_id_cnddto_vgncia            in number default null,
                               p_id_dclrcion_vgncia_frmlrio  in number,
							   p_id_pagina		             in number,
                               p_id_usrio                    in number,
                               p_id_orgen_tpo                in number default 1,
                               p_json_actvdds                in clob default null,
							   o_id_dclrcion                 out number,
							   o_cdgo_rspsta                 out number, 
							   o_mnsje_rspsta                out varchar2);

     /*
    * Procedimiento que homologa los formulario: Realiza la homologación 
    * del formulario v2 y crea el registro en las tablas de declaraciones v1.
    * creación      : 17/01/2024
    * modificación  : 17/02/2024 Mejora req 25989
    * Luis Ariza
    */
	procedure prc_hg_formulario(p_cdgo_clnte                  in number,
                                 p_id_sjto_impsto              in number,
                                 p_id_dclrcion_v2              in number,
                                 p_id_cnddto_vgncia            in number default null,
                                 p_id_dclrcion_vgncia_frmlrio  in number,
							     p_id_pagina		           in number,
                                 p_id_usrio                    in number,
                                 p_id_orgen_tpo                in number default 1,
                                 p_json_actvdds                in clob default null,
                                 o_id_dclrcion                 out number,
                                 o_cdgo_rspsta                 out number, 
							     o_mnsje_rspsta                out varchar2) as
    v_nl         number;
    v_prcdmnto   varchar2(200) := 'pkg_gi_declaraciones_utlddes.prc_hg_formulario';
    v_cdgo_prcso varchar2(100) := 'DCL10';
    v_id_dclrcion_vgncia_frmlrio    number;
    v_json_length                 number;
    v_id_impsto                   number ;
    v_id_impsto_sbmpsto           number;
    v_vgncia                      number;
    v_id_prdo                     number;
    v_id_frmlrio                  number;
    v_cdgo_cnsctvo                varchar2(3);
    v_nmro_cnsctvo                number;
    v_cdgo_dclrcion_estdo         varchar2(3);
    v_idntfccion                  varchar2(100);
    v_cdgo_dclrcion_uso           varchar2(3);
    v_fcha_prsntcion_pryctda      varchar2(100);
    v_id_dclrcion_uso             varchar2(100);
    v_id_sjto_impsto              number := p_id_sjto_impsto;
    v_id_dclrcion_crrcion         number;
    v_cdgo_dclrcion_crrcion_estdo varchar2(3);
    v_bse_grvble                  varchar2(30);
    v_vlor_ttal                   varchar2(30);
    v_vlor_pgo                    varchar2(30);
    v_exste_incial                number := 0; -- REQ. DIAN
    
    v_id_frmlrio_hmlgcion       number;
    v_json                      clob;
    v_resultado                 varchar2(500);
    v_id_dclrcion               number;
    
    v_id_page                   number;
    v_columna varchar2(100) ;
    v_valor varchar2(100) ;
    v_gi_d_formulario_hmlg_dtlle      gi_d_formulario_hmlg_dtlle%rowtype;
    v_id_frmlrio_rgion_atrbto_orgn  number;
    v_id_frmlrio_rgion_orgn         number;
    v_display_value              varchar2(1000);
  begin
    --Determinamos el nivel del Log de la UPv
    v_nl := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte, null, v_prcdmnto);
    pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, 'Proceso iniciado', 1);
    o_cdgo_rspsta := 0;
   
    /*
    Consultar si existe homologación del formulario presentado 
    */
    
    if p_id_dclrcion_v2 is null then
        o_cdgo_rspsta  := 1;
        o_mnsje_rspsta := '|' || v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                          ' El parametro p_id_dclrcion_v2,' ||
                          ' está vacio' ||   o_mnsje_rspsta;
        return;
    end if;
    
      begin
        select  a.id_frmlrio_hmlgcion, 
                a.id_frmlrio, 
                a.id_page
        into    v_id_frmlrio_hmlgcion,
                v_id_frmlrio,
                v_id_page
        from gi_d_formulario_hmlgcion       a
        join gi_d_dclrcnes_vgncias_frmlr    b   on  a.id_frmlrio    =   b.id_frmlrio
        where b.id_dclrcion_vgncia_frmlrio = p_id_dclrcion_vgncia_frmlrio ;
     exception
      when others then
        o_cdgo_rspsta  := 1;
        o_mnsje_rspsta := '|' || v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                          ' Problemas al consultar la homologación y el formulario de la declaración,' ||
                          ' por favor, solicitar apoyo tecnico con este mensaje.' ||
                          o_mnsje_rspsta;
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, o_mnsje_rspsta, 2);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, sqlerrm, 2);
        return;
    end;
    
        --Extraemos las acticades del json para regsitrarla en la tabla gi_g_declaraciones_actvdad.
    if p_json_actvdds is not null and p_json_actvdds != '{}'then
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Entro en actividades', 6);

            for c_actvdds in(select id_dclrcns_esqma_trfa,
                                    dscrpcion,
                                    trfa,
                                    vlor_igrsos_grvdos,
                                    ingrss_actvdad,
                                    ingrss_grvble,
                                    vlor_ipsto,
                                    fcha_incio,
                                    fcha_fnal,
                                    idntfccion_cntrtta,
                                    nmbre_cntrtta,
                                    fla
                               from json_table(p_json_actvdds,'$[*]' 
                                       columns(id_dclrcns_esqma_trfa    varchar2 path '$.ID_DCLRCNS_ESQMA_TRFA',
                                               dscrpcion                varchar2 path '$.DSCRPCION',        
                                               trfa                     varchar2 path '$.TRFA',
                                               vlor_igrsos_grvdos       varchar2 path '$.VLOR_IGRSOS_GRVDOS',
                                               ingrss_actvdad           varchar2 path '$.INGRSS_ACTVDAD',
                                               ingrss_grvble            varchar2 path '$.INGRSS_GRVBLE',
                                               vlor_ipsto               varchar2 path '$.VLOR_IPSTO',
                                               fcha_incio               varchar2 path '$.FCHA_INCIO',
                                               fcha_fnal                varchar2 path '$.FCHA_FNAL',
                                               idntfccion_cntrtta       varchar2 path '$.IDNTFCCION_CNTRTTA',
                                               nmbre_cntrtta            varchar2 path '$.NMBRE_CNTRTTA',                                           
                                               fla                      varchar2 path '$.FLA'
                                               )))loop
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Entro hacer insert actividades c_actvdds.fcha_incio '||c_actvdds.fcha_incio, 6);

                insert into gi_g_declaraciones_actvdad (id_dclrcion, id_dclrcns_esqma_trfa, trfa, 
                                                    vlor_igrsos_grvdos, vlor_ipsto, fcha_incio, fcha_fnal, idntfccion_cntrtta, nmbre_cntrtta, fla, dscrpcion,ingrss_actvdad,ingrss_grvble)
                                            values (p_id_dclrcion_v2, c_actvdds.id_dclrcns_esqma_trfa, c_actvdds.trfa,
                                                    c_actvdds.vlor_igrsos_grvdos , c_actvdds.vlor_ipsto, c_actvdds.fcha_incio, c_actvdds.fcha_fnal,
                                                    c_actvdds.idntfccion_cntrtta, c_actvdds.nmbre_cntrtta, c_actvdds.fla, c_actvdds.dscrpcion,c_actvdds.ingrss_actvdad,c_actvdds.ingrss_grvble);
            end loop;    
        
        --Creamos el json actividades economica con la estructura requerida de declaraciones.
               --  pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Antes de loop actividades', 6);

            for c_gmlcion_dtlle in (select  columna , 
                                            valor ,
                                            dscrpcion,
                                            fla
                                    -- into  v_columna , v_valor , v_fla
                                    from (select    TO_CHAR(ID_DCLRCNS_ESQMA_TRFA                       ) as ID_DCLRCNS_ESQMA_TRFA,
                                                    TO_CHAR(DSCRPCION                                   ) as DSCRPCION,                                                    
                                                    TO_CHAR(TRFA                                        ) as TRFA,
                                                    TO_CHAR(VLOR_IGRSOS_GRVDOS                          ) as VLOR_IGRSOS_GRVDOS,
                                                    TO_CHAR(INGRSS_ACTVDAD                              ) as INGRSS_ACTVDAD,
                                                    TO_CHAR(INGRSS_GRVBLE                               ) as INGRSS_GRVBLE,
                                                    TO_CHAR(VLOR_IPSTO                                  ) as VLOR_IPSTO,
                                                    TO_CHAR(FCHA_INCIO                                  ) as FCHA_INCIO,
                                                    TO_CHAR(FCHA_FNAL                                   ) as FCHA_FNAL,
                                                    TO_CHAR(IDNTFCCION_CNTRTTA                          ) as IDNTFCCION_CNTRTTA,
                                                    TO_CHAR(NMBRE_CNTRTTA                               ) as NMBRE_CNTRTTA,
                                                    TO_CHAR(FLA                                         ) as FLA
                                          from gi_g_declaraciones_actvdad a where  a.id_dclrcion = p_id_dclrcion_v2) itermedia
                                            unpivot ( valor for  columna in (id_dclrcns_esqma_trfa,
                                                                             TRFA,
                                                                             vlor_igrsos_grvdos,
                                                                             ingrss_actvdad,
                                                                             Ingrss_Grvble,
                                                                             vlor_ipsto,
                                                                             fcha_incio,
                                                                             fcha_fnal,
                                                                             idntfccion_cntrtta,
                                                                             nmbre_cntrtta)) x 
                                                                             order by fla asc) loop
                                                                             
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Antes de la select c_gmlcion_dtlle.columna  '||c_gmlcion_dtlle.columna, 6);                

                select 
                    case 
                        when c_gmlcion_dtlle.columna = 'ID_DCLRCNS_ESQMA_TRFA' then                             
                            to_char(c_gmlcion_dtlle.dscrpcion)
                        when c_gmlcion_dtlle.columna = 'FCHA_INCIO' then                             
                            to_char(c_gmlcion_dtlle.valor)
                        when c_gmlcion_dtlle.columna = 'FCHA_FNAL' then 
                             to_char(c_gmlcion_dtlle.valor)
                        when c_gmlcion_dtlle.columna = 'IDNTFCCION_CNTRTTA' then 
                              to_char(c_gmlcion_dtlle.valor)
                        when c_gmlcion_dtlle.columna = 'NMBRE_CNTRTTA' then 
                              to_char(c_gmlcion_dtlle.valor)
                         when c_gmlcion_dtlle.columna = 'TRFA' then 
                              to_char(c_gmlcion_dtlle.valor)
                        else 
                            to_char(to_number(c_gmlcion_dtlle.valor),'FM999G999G999G999G999')
                    end 
                into v_display_value
                from dual;
                
              -- pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'v_display_value => '||v_display_value, 6);                
                               
                begin
                select  a.id_frmlrio_rgion_orgn,
                        a.id_frmlrio_rgion_atrbto_orgn
                into    v_id_frmlrio_rgion_orgn,
                        v_id_frmlrio_rgion_atrbto_orgn
                from gi_d_formulario_hmlg_dtlle a 
                join apex_190100.wwv_flow_step_items b on a.id_frmlrio_rgion_atrbto_pgna = b.id
                where a.id_frmlrio_hmlgcion = v_id_frmlrio_hmlgcion
                and a.id_frmlrio_rgion_atrbto_pgna is not null
                and b.source is not null
                and b.source = c_gmlcion_dtlle.columna;
                                
                                         
                select  JSON_OBJECT('ID'            VALUE 'RGN'||v_id_frmlrio_rgion_orgn||'ATR'||v_id_frmlrio_rgion_atrbto_orgn||'FLA'||c_gmlcion_dtlle.fla,
                        'ID_FRMLRIO_RGION'  VALUE TO_CHAR(v_id_frmlrio_rgion_orgn),
                        'ID_FRMLRIO_RGION_ATRBTO' VALUE TO_CHAR(v_id_frmlrio_rgion_atrbto_orgn),
                        'FLA'               VALUE c_gmlcion_dtlle.fla,
                        'VLOR'              VALUE TO_CHAR(c_gmlcion_dtlle.valor),
                        'DISPLAY'           VALUE TO_CHAR(v_display_value),
                        'ACCION'            VALUE 'I',
                        'ORDEN'             VALUE '1'                                                
                           )
                INTO    v_json
                FROM    DUAL ; 
    
    
                insert into gi_g_dclrcnes_crga_trza (id
                                                     ,id_frmlrio_rgion, 
                                                     id_frmlrio_rgion_atrbto,fla,
                                                     new_valor,
                                                     display,
                                                     accion,
                                                     orden )
                        values('RGN'||v_id_frmlrio_rgion_orgn||'ATR'||v_id_frmlrio_rgion_atrbto_orgn||'FLA'||c_gmlcion_dtlle.fla,
                                TO_CHAR(v_id_frmlrio_rgion_orgn), 
                                TO_CHAR(v_id_frmlrio_rgion_atrbto_orgn),
                                TO_CHAR(c_gmlcion_dtlle.fla),
                                TO_CHAR(c_gmlcion_dtlle.valor),
                                TO_CHAR(v_display_value),
                                'I',
                                '1');
                       -- pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Creando actividades economicas: '||c_gmlcion_dtlle.columna ||'-'||c_gmlcion_dtlle.valor, 6);

                exception 
                    when no_data_found then

                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'No se encontro parametrizado la columna : '||c_gmlcion_dtlle.columna, 6);

                        null;
                     when too_many_rows then
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Se encontro más de un registro para la columna :  '||c_gmlcion_dtlle.columna, 6);                
            end;         
                                
        end loop;
    
    else
        null;
    end if; 
    
     begin
                         pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Antes de loop items', 6);

            for c_hmlgcion in (  select a.id_frmlrio_rgion_orgn,
                                        a.id_frmlrio_rgion_atrbto_orgn,
                                        b.flow_step_id,
                                        b.id,
                                        b.name,
                                        b.source        
                                from gi_d_formulario_hmlg_dtlle a 
                                join apex_190100.wwv_flow_step_items b on a.id_frmlrio_rgion_atrbto_pgna = b.id
                                where a.id_frmlrio_hmlgcion = v_id_frmlrio_hmlgcion
                                and a.id_frmlrio_rgion_atrbto_pgna is not null
                                 and b.source is not null
                               -- and a.id_frmlrio_rgion_orgn  = 1012
                                ) loop
                        
                
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Iniciando homologación: '||c_hmlgcion.name, 6);

                v_resultado:= nvl(c_hmlgcion.source,'N');
                
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'ANTES DE ENTRAR c_hmlgcion: '||v_resultado, 6);
               
                if (v_resultado is not null and v_resultado <> 'N') then
              --  v_resultado:=nvl(c_hmlgcion.source,'N');
                    begin
                        select columna , valor 
                                into  v_columna , v_valor
                                from (select 
                                TO_CHAR(ID_CLASIFICACION                ) as ID_CLASIFICACION                ,
                                TO_CHAR(CDGO_OPCION_DE_USO              ) as CDGO_OPCION_DE_USO              ,
                                TO_CHAR(FCHA_MXMA_PRSNTCION,'dd/mm/yyyy') as FCHA_MXMA_PRSNTCION             ,
                                TO_CHAR(CLCLO_DCLRCION_CRRCCION         ) as CLCLO_DCLRCION_CRRCCION         ,
                                TO_CHAR(NMRO_DCLRCION_ANTRIOR           ) as NMRO_DCLRCION_ANTRIOR           ,
                                TO_CHAR(NMBRES_RZN_SCIAL                ) as NMBRES_RZN_SCIAL                ,
                                TO_CHAR(CDGO_IDNTFCCION_TPO             ) as CDGO_IDNTFCCION_TPO             ,
                                TO_CHAR(IDNTFCCION                      ) as IDNTFCCION                      ,
                                TO_CHAR(DGTO_VRFCCION_DCLRNTE           ) as DGTO_VRFCCION_DCLRNTE           ,
                                TO_CHAR(DRCCION_NTFCCION                ) as DRCCION_NTFCCION                ,
                                TO_CHAR(ID_DPRTMNTO                     ) as ID_DPRTMNTO                     ,
                                TO_CHAR(ID_MNCPIO                       ) as ID_MNCPIO                       ,
                                TO_CHAR(TLFNO                           ) as TLFNO                           ,
                                TO_CHAR(CRREO_ELCTRNCO                  ) as CRREO_ELCTRNCO                  ,
                                TO_CHAR(NMRO_ESTBLCMNTOS				) as NMRO_ESTBLCMNTOS                ,
                                TO_CHAR(AVSS_TBLRS                      ) as AVSS_TBLRS                      ,
                                TO_CHAR(CNSRCIO_UNION_TMPRAL            ) as CNSRCIO_UNION_TMPRAL            ,
                                TO_CHAR(RLZA_ACTDS_PNIO_AUTNMO          ) as RLZA_ACTDS_PNIO_AUTNMO          ,
                                TO_CHAR(CNCLCION_ESTBLCMIENTO           ) as CNCLCION_ESTBLCMIENTO           ,
                                TO_CHAR(ES_AGNTE_AUTRTNDOR              ) as ES_AGNTE_AUTRTNDOR              ,
                                TO_CHAR(TTL_INGRS_ORIOS_EXTRS_PAIS      ) as TTL_INGRS_ORIOS_EXTRS_PAIS      ,
                                TO_CHAR(MNS_INGRSS_FUERA_MNCPIO         ) as MNS_INGRSS_FUERA_MNCPIO         ,
                                TO_CHAR(TTL_INGRS_ORIOS_EXTRS_MNCPIO    ) as TTL_INGRS_ORIOS_EXTRS_MNCPIO    ,
                                TO_CHAR(MNS_INGRSOS_DVLCION_RBJA_DSNTO  ) as MNS_INGRSOS_DVLCION_RBJA_DSNTO  ,
                                TO_CHAR(MNS_INGRSOS_EXPRTCIONS          ) as MNS_INGRSOS_EXPRTCIONS          ,
                                TO_CHAR(MNS_INGRSOS_VNTA_ACTVOS_FJOS    ) as MNS_INGRSOS_VNTA_ACTVOS_FJOS    ,
                                TO_CHAR(MNS_INGRSOS_ACTVDDES_EXCLDAS    ) as MNS_INGRSOS_ACTVDDES_EXCLDAS    ,
                                TO_CHAR(MNS_INGRSOS_ACTVDDES_EXNTAS     ) as MNS_INGRSOS_ACTVDDES_EXNTAS     ,
                                TO_CHAR(MNS_RTNCNES_PRCTCRON_PRDO       ) as MNS_RTNCNES_PRCTCRON_PRDO       ,
                                
                                TO_CHAR(AUTORRETNCNES_AVSOS_TBLROS      ) as AUTORRETNCNES_AVSOS_TBLROS      ,
                                TO_CHAR(AUTO_RRTNCNES_SBRTSA_BMBROS     ) as AUTO_RRTNCNES_SBRTSA_BMBROS     ,
                                TO_CHAR(TOTAL_AUTORRETENCIONES          ) as TOTAL_AUTORRETENCIONES          ,
                                TO_CHAR(TTAL_PGOS_ABNOS_CUENTA_ICA      ) as TTAL_PGOS_ABNOS_CUENTA_ICA      , 
                                
                                TO_CHAR(TTAL_INGRESOS_GRVBLES           ) as TTAL_INGRESOS_GRVBLES           ,
                                TO_CHAR(TTAL_INGRSOS_GRVDAS             ) as TTAL_INGRSOS_GRVDAS             ,
                                TO_CHAR(TTAL_IMPSTO                     ) as TTAL_IMPSTO                     ,
                                TO_CHAR(GNRCION_ENRGIA                  ) as GNRCION_ENRGIA                  ,
                                TO_CHAR(IMPSTO_LEY                      ) as IMPSTO_LEY                      ,
                                TO_CHAR(TTAL_IMPSTO_INDSTRIA_CMRCIO     ) as TTAL_IMPSTO_INDSTRIA_CMRCIO     ,
                                TO_CHAR(CLCLO_CNCPTO_INDSTRIA_CMRCIO    ) as CLCLO_CNCPTO_INDSTRIA_CMRCIO    ,
                                TO_CHAR(CNCPTO_INDSTRIA_CMRCIO          ) as CNCPTO_INDSTRIA_CMRCIO          ,
                                TO_CHAR(SLDO_FVOR_CNCPTO_INDSTRI_CMRCI  ) as SLDO_FVOR_CNCPTO_INDSTRI_CMRCI  ,
                                TO_CHAR(CLCLO_CNCPTO_ANTRIOR_INDS_CCIO  ) as CLCLO_CNCPTO_ANTRIOR_INDS_CCIO  ,
                                TO_CHAR(CLCLO_DFRNCIA_PGO_INDST_CMRCIO  ) as CLCLO_DFRNCIA_PGO_INDST_CMRCIO  ,
                                TO_CHAR(VLOR_PGO_INDSTRIA_CMRCIO        ) as VLOR_PGO_INDSTRIA_CMRCIO        ,
                                TO_CHAR(CLCLO_DSCNTO_INDSTRIA_CMRCIO    ) as CLCLO_DSCNTO_INDSTRIA_CMRCIO    ,
                                TO_CHAR(CLCLO_INTRES_INDSTRIA_CMRCIO    ) as CLCLO_INTRES_INDSTRIA_CMRCIO    ,
                                TO_CHAR(CLCLO_DSCNTO_INTRES_IND_CMRCIO  ) as CLCLO_DSCNTO_INTRES_IND_CMRCIO  ,
                                TO_CHAR(CLCLO_SLDO_FVOR_PGO_INDS_CMRCI  ) as CLCLO_SLDO_FVOR_PGO_INDS_CMRCI  ,
                                TO_CHAR(ID_IMPSTO_AVSOS_TBLROS          ) as ID_IMPSTO_AVSOS_TBLROS          ,
                                TO_CHAR(SLDO_FVOR_AVSOS_TBLROS          ) as SLDO_FVOR_AVSOS_TBLROS          ,
                                TO_CHAR(CNCPTO_AVSOS_TBLROS             ) as CNCPTO_AVSOS_TBLROS             ,
                                TO_CHAR(CLCLO_DFRNCIA_AVSOS_TBLROS      ) as CLCLO_DFRNCIA_AVSOS_TBLROS      ,
                                TO_CHAR(CLCLO_ANTRIOR_AVSOS_TBLRS       ) as CLCLO_ANTRIOR_AVSOS_TBLRS       ,
                                TO_CHAR(CLCLO_DFRNCIA_PGO_AVSOS_TBLROS  ) as CLCLO_DFRNCIA_PGO_AVSOS_TBLROS  ,
                                TO_CHAR(VLR_PGO_AVSOS_TBLROS            ) as VLR_PGO_AVSOS_TBLROS            ,
                                TO_CHAR(CLCLO_DSCNTO_AVSOS_TBLROS       ) as CLCLO_DSCNTO_AVSOS_TBLROS       ,
                                TO_CHAR(CLCLO_INTRES_AVSOS_TBLROS       ) as CLCLO_INTRES_AVSOS_TBLROS       ,
                                TO_CHAR(CLCLO_DSCNTO_INTRES_AVSOS_TBLR  ) as CLCLO_DSCNTO_INTRES_AVSOS_TBLR  ,
                                TO_CHAR(CLCLO_SLDO_FVOR_PGO_AVSOS_TBLR  ) as CLCLO_SLDO_FVOR_PGO_AVSOS_TBLR  ,
                                TO_CHAR(PGO_UNDDS_CMRCLES               ) as PGO_UNDDS_CMRCLES               ,
                                TO_CHAR(ID_SBRTSA_BMBRIL                ) as ID_SBRTSA_BMBRIL                ,
                                TO_CHAR(SLDO_FVOR_CNPTO_SBRTSA_BMBRIL   ) as SLDO_FVOR_CNPTO_SBRTSA_BMBRIL   ,
                                TO_CHAR(DFRNCIA_CNCPTO_SBRTSA_BMBRIL    ) as DFRNCIA_CNCPTO_SBRTSA_BMBRIL    ,
                                TO_CHAR(CNCPTO_SBRTSA_BMBRIL            ) as CNCPTO_SBRTSA_BMBRIL            ,
                                TO_CHAR(CLCLO_CNCPTO_ANTRIOR_SBR_BMBRL  ) as CLCLO_CNCPTO_ANTRIOR_SBR_BMBRL  ,
                                TO_CHAR(CLCLO_DFRNCIA_PGO_SBRTS_BMBRIL  ) as CLCLO_DFRNCIA_PGO_SBRTS_BMBRIL  ,
                                TO_CHAR(CLCLO_VLR_PGO_SBRTSA_BMBRIL     ) as CLCLO_VLR_PGO_SBRTSA_BMBRIL     ,
                                TO_CHAR(CLCLO_DSCNTO_SBRTSA_BMBRIL      ) as CLCLO_DSCNTO_SBRTSA_BMBRIL      ,
                                TO_CHAR(CLCLO_INTRSES_SBRTSA_BMBRIL     ) as CLCLO_INTRSES_SBRTSA_BMBRIL     ,
                                TO_CHAR(CLCLO_DSCNTO_INTRES_SBR_BMBRIL  ) as CLCLO_DSCNTO_INTRES_SBR_BMBRIL  ,
                                TO_CHAR(CLCLO_SLDO_FVR_PGO_SBRT_BMBRIL  ) as CLCLO_SLDO_FVR_PGO_SBRT_BMBRIL  ,
                                TO_CHAR(ID_SBRTSA_SGRDAD                ) as ID_SBRTSA_SGRDAD                ,
                                TO_CHAR(CNCPTO_SBRTSA_SGRDAD            ) as CNCPTO_SBRTSA_SGRDAD            ,
                                TO_CHAR(CLCLO_DFRNCIA_CNCPTO_SB_SGRDAD  ) as CLCLO_DFRNCIA_CNCPTO_SB_SGRDAD  ,
                                TO_CHAR(SLDO_FVR_CNCPTO_SBRTSA_SGRDAD   ) as SLDO_FVR_CNCPTO_SBRTSA_SGRDAD   ,
                                TO_CHAR(CLCLO_CNCPTO_ANTRIOR_SB_SGRDAD  ) as CLCLO_CNCPTO_ANTRIOR_SB_SGRDAD  ,
                                TO_CHAR(CLCLO_DFRNCIA_PGO_SBRTS_SGRDAD  ) as CLCLO_DFRNCIA_PGO_SBRTS_SGRDAD  ,
                                TO_CHAR(CLCLO_PGO_SBRTSA_SGRDAD         ) as CLCLO_PGO_SBRTSA_SGRDAD         ,
                                TO_CHAR(CLCLO_DSCNTO_SBRTSA_SGRDAD      ) as CLCLO_DSCNTO_SBRTSA_SGRDAD      ,
                                TO_CHAR(CLCLO_INTRES_SBRTSA_SGRDAD      ) as CLCLO_INTRES_SBRTSA_SGRDAD      ,
                                TO_CHAR(CLCLO_DSCNTO_INTRES_SBR_SGRDAD  ) as CLCLO_DSCNTO_INTRES_SBR_SGRDAD  ,
                                TO_CHAR(CLCLO_SLDO_FVR_PGO_SBRT_SGRDAD  ) as CLCLO_SLDO_FVR_PGO_SBRT_SGRDAD  ,
                                TO_CHAR(TTL_IMPSTO_CRGO                 ) as TTL_IMPSTO_CRGO                 ,
                                TO_CHAR(MENS_VLR_EXNCION_EXNRCI_IMPSTO  ) as MENS_VLR_EXNCION_EXNRCI_IMPSTO  ,
                                TO_CHAR(MNS_RTNCNES                     ) as MNS_RTNCNES                     ,
                                TO_CHAR(MNS_AUTRRTNCNES                 ) as MNS_AUTRRTNCNES                 ,
                                TO_CHAR(MNS_ANTCPO_LIQDDO_ANIO_ANTRIOR  ) as MNS_ANTCPO_LIQDDO_ANIO_ANTRIOR  ,
                                
                                TO_CHAR(ANTCPO_ANIO_SGNTE               ) as ANTCPO_ANIO_SGNTE               ,
                                TO_CHAR(SLDO_FVR_CNCPTO_ANTCPO          ) as SLDO_FVR_CNCPTO_ANTCPO          ,
                                TO_CHAR(DFRNCIA_CNCPTO_ANTCPO           ) as DFRNCIA_CNCPTO_ANTCPO           ,
                                TO_CHAR(VLR_CNCPTO_ANTCPO               ) as VLR_CNCPTO_ANTCPO               ,
                                TO_CHAR(CLCLO_INTRS_ANTCPO              ) as CLCLO_INTRS_ANTCPO              ,
                                TO_CHAR(CLCLO_PGO_CNCPTO_ANTCPO         ) as CLCLO_PGO_CNCPTO_ANTCPO         ,
                                TO_CHAR(CLCLO_DFRNCIA_PGO_CNCPTO_ANTCPO ) as CLCLO_DFRNCIA_PGO_CNCPTO_ANTCPO ,
                                TO_CHAR(CLCLO_DSCNTO_INTRES_CNCPTO_ANTCPO ) as CLCLO_DSCNTO_INTRES_CNCPTO_ANTCPO,
                                TO_CHAR(CLCLO_CNCPTO_ANTRIOR_ANTCPO     ) as CLCLO_CNCPTO_ANTRIOR_ANTCPO     ,
                                TO_CHAR(CLCLO_SLDO_FVR_PGO_ANTCPO       ) as CLCLO_SLDO_FVR_PGO_ANTCPO       ,
                                
                                TO_CHAR(TPO_SNCION                      ) as TPO_SNCION                      ,
                                TO_CHAR(TPO_CLCLO_SNCION                ) as TPO_CLCLO_SNCION                ,
                                TO_CHAR(SNCION_MNUAL                    ) as SNCION_MNUAL                    ,
                                TO_CHAR(SNCION_SGRDA                    ) as SNCION_SGRDA                    ,
                                TO_CHAR(CLCLO_IMPSTO_CRGO_SNCION        ) as CLCLO_IMPSTO_CRGO_SNCION        ,
                                TO_CHAR(CLCLO_NTO_SNCION                ) as CLCLO_NTO_SNCION                ,
                                TO_CHAR(SNCION_SLCCNDA                  ) as SNCION_SLCCNDA                  ,
                                TO_CHAR(DFRNCIA_CNCPTO_SNCION           ) as DFRNCIA_CNCPTO_SNCION           ,
                                TO_CHAR(CLCLO_DFRNCIA_PGO_SNCION        ) as CLCLO_DFRNCIA_PGO_SNCION        ,
                                TO_CHAR(VLR_CNCPTO_SNCION               ) as VLR_CNCPTO_SNCION               ,
                                TO_CHAR(CLCLO_DSCNTO_SNCION             ) as CLCLO_DSCNTO_SNCION             ,
                                TO_CHAR(CLCLO_SLDO_FVR_PGO_SNCION       ) as CLCLO_SLDO_FVR_PGO_SNCION       ,
                                TO_CHAR(MNS_SLDO_FVR_PRDO_ANTRIOR       ) as MNS_SLDO_FVR_PRDO_ANTRIOR       ,
                                TO_CHAR(CLCLO_TTL_SLDO_CRGO             ) as CLCLO_TTL_SLDO_CRGO             ,
                                TO_CHAR(TTL_SLDO_CRGO                   ) as TTL_SLDO_CRGO                   ,
                                TO_CHAR(TTL_SLDO_FVOR                   ) as TTL_SLDO_FVOR                   ,
                                TO_CHAR(VLR_PGR                         ) as VLR_PGR                         ,
                                TO_CHAR(DSCNTO_PRNTO_PGO                ) as DSCNTO_PRNTO_PGO                ,
                                TO_CHAR(INTRSES_MRA                     ) as INTRSES_MRA                     ,
                                TO_CHAR(TTL_PGAR                        ) as TTL_PGAR                        ,
                                TO_CHAR(APRTE_VLNTRIO                   ) as APRTE_VLNTRIO                   ,
                                TO_CHAR(VLR_PGO_VLNTRIO                 ) as VLR_PGO_VLNTRIO                 ,
                                TO_CHAR(DSTNO_APRTE_VLNTRIO             ) as DSTNO_APRTE_VLNTRIO             ,
                                TO_CHAR(TTL_PGAR_PGO_VLNTRIO            )as TTL_PGAR_PGO_VLNTRIO            ,
                                TO_CHAR(VLR_PGAR_BNCOS                  )as VLR_PGAR_BNCOS                  ,
                                TO_CHAR(CLCLO_VLR_PGAR_BNCOS            )as CLCLO_VLR_PGAR_BNCOS            ,
                                TO_CHAR(ID_SJTO_RSPNSBLE_FRMA           ) as ID_SJTO_RSPNSBLE_FRMA           ,
                                TO_CHAR(CDGO_IDNTFCCION_TPO_RSPNS_FRMA  ) as CDGO_IDNTFCCION_TPO_RSPNS_FRMA  ,
                                TO_CHAR(IDNTFCCION_RSPNS_FRMA           ) as IDNTFCCION_RSPNS_FRMA           ,
                                TO_CHAR(ID_SJTO_RSPNSBLE_FR_RVS_CNTDOR  ) as ID_SJTO_RSPNSBLE_FR_RVS_CNTDOR  ,
                                TO_CHAR(CDGO_IDNTFCCION_TPO_RSP_FRMA_R  ) as CDGO_IDNTFCCION_TPO_RSP_FRMA_R  ,
                                TO_CHAR(IDNTFCCION_RSPNS_FR_RVS_CNTDOR  ) as IDNTFCCION_RSPNS_FR_RVS_CNTDOR  ,
                                TO_CHAR(ITEM_CERO                       ) as ITEM_CERO                       ,
                                TO_CHAR(ETQUETA_FRMA_PRNCPAL            ) as ETQUETA_FRMA_PRNCPAL            ,
                                TO_CHAR(ETQUETA_FRMA_SCNDRIA            ) as ETQUETA_FRMA_SCNDRIA            ,
                                TO_CHAR(MNS_VLR_EXNCION_SBRE_IMPSTO     ) as MNS_VLR_EXNCION_SBRE_IMPSTO     ,
                                TO_CHAR(MENS_VLR_EXNCN_SBRE_IMPSTO      ) as MENS_VLR_EXNCN_SBRE_IMPSTO      ,
                                TO_CHAR(MENS_RTNCINES_PRCTRON_PRDO      ) as MENS_RTNCINES_PRCTRON_PRDO      ,
                                TO_CHAR(REVISADO                        ) as REVISADO                        ,
                                TO_CHAR(TARJETA_PROFESIONAL             ) as TARJETA_PROFESIONAL             ,
                                TO_CHAR(NMBRE_RSPNS_FRMA				)    NMBRE_RSPNS_FRMA		
                                from gi_g_declaraciones_v2 a where 
                            a.id_dclrcion = p_id_dclrcion_v2) itermedia 
                            unpivot ( valor for  columna in (ID_CLASIFICACION,
                                                            CDGO_OPCION_DE_USO,
                                                            FCHA_MXMA_PRSNTCION,
                                                            CLCLO_DCLRCION_CRRCCION,
                                                            NMRO_DCLRCION_ANTRIOR,
                                                            NMBRES_RZN_SCIAL,
                                                            CDGO_IDNTFCCION_TPO,
                                                            IDNTFCCION,
                                                            DGTO_VRFCCION_DCLRNTE,
                                                            DRCCION_NTFCCION,
                                                            ID_DPRTMNTO,
                                                            ID_MNCPIO,
                                                            TLFNO,
                                                            CRREO_ELCTRNCO,
                                                            NMRO_ESTBLCMNTOS,
                                                            AVSS_TBLRS,
                                                            CNSRCIO_UNION_TMPRAL,
                                                            RLZA_ACTDS_PNIO_AUTNMO,
                                                            CNCLCION_ESTBLCMIENTO,
                                                            ES_AGNTE_AUTRTNDOR,
                                                            TTL_INGRS_ORIOS_EXTRS_PAIS,
                                                            MNS_INGRSS_FUERA_MNCPIO,
                                                            TTL_INGRS_ORIOS_EXTRS_MNCPIO,
                                                            MNS_INGRSOS_DVLCION_RBJA_DSNTO,
                                                            MNS_INGRSOS_EXPRTCIONS,
                                                            MNS_INGRSOS_VNTA_ACTVOS_FJOS,
                                                            MNS_INGRSOS_ACTVDDES_EXCLDAS,
                                                            MNS_INGRSOS_ACTVDDES_EXNTAS ,
                                                            MNS_RTNCNES_PRCTCRON_PRDO,
                                                            AUTORRETNCNES_AVSOS_TBLROS,
                                                            AUTO_RRTNCNES_SBRTSA_BMBROS,
                                                            TOTAL_AUTORRETENCIONES,
                                                            TTAL_PGOS_ABNOS_CUENTA_ICA,
                                                            TTAL_INGRESOS_GRVBLES,
                                                            TTAL_INGRSOS_GRVDAS ,
                                                            TTAL_IMPSTO,
                                                            GNRCION_ENRGIA,
                                                            IMPSTO_LEY,
                                                            TTAL_IMPSTO_INDSTRIA_CMRCIO,
                                                            CLCLO_CNCPTO_INDSTRIA_CMRCIO,
                                                            CNCPTO_INDSTRIA_CMRCIO,
                                                            SLDO_FVOR_CNCPTO_INDSTRI_CMRCI,
                                                            CLCLO_CNCPTO_ANTRIOR_INDS_CCIO,
                                                            CLCLO_DFRNCIA_PGO_INDST_CMRCIO,
                                                            VLOR_PGO_INDSTRIA_CMRCIO      ,
                                                            CLCLO_DSCNTO_INDSTRIA_CMRCIO  ,
                                                            CLCLO_INTRES_INDSTRIA_CMRCIO  ,
                                                            CLCLO_DSCNTO_INTRES_IND_CMRCIO,
                                                            CLCLO_SLDO_FVOR_PGO_INDS_CMRCI,
                                                            ID_IMPSTO_AVSOS_TBLROS,
                                                            SLDO_FVOR_AVSOS_TBLROS,
                                                            CNCPTO_AVSOS_TBLROS   ,
                                                            CLCLO_DFRNCIA_AVSOS_TBLROS,
                                                            CLCLO_ANTRIOR_AVSOS_TBLRS ,
                                                            CLCLO_DFRNCIA_PGO_AVSOS_TBLROS,
                                                            VLR_PGO_AVSOS_TBLROS,
                                                            CLCLO_DSCNTO_AVSOS_TBLROS       ,
                                                            CLCLO_INTRES_AVSOS_TBLROS       ,
                                                            CLCLO_DSCNTO_INTRES_AVSOS_TBLR  ,
                                                            CLCLO_SLDO_FVOR_PGO_AVSOS_TBLR  ,
                                                            PGO_UNDDS_CMRCLES               ,
                                                            ID_SBRTSA_BMBRIL                ,
                                                            SLDO_FVOR_CNPTO_SBRTSA_BMBRIL   ,
                                                            DFRNCIA_CNCPTO_SBRTSA_BMBRIL    ,
                                                            CNCPTO_SBRTSA_BMBRIL            ,
                                                            CLCLO_CNCPTO_ANTRIOR_SBR_BMBRL  ,
                                                            CLCLO_DFRNCIA_PGO_SBRTS_BMBRIL  ,
                                                            CLCLO_VLR_PGO_SBRTSA_BMBRIL     ,
                                                            CLCLO_DSCNTO_SBRTSA_BMBRIL      ,
                                                            CLCLO_INTRSES_SBRTSA_BMBRIL     ,
                                                            CLCLO_DSCNTO_INTRES_SBR_BMBRIL  ,
                                                            CLCLO_SLDO_FVR_PGO_SBRT_BMBRIL  ,
                                                            ID_SBRTSA_SGRDAD                ,
                                                            CNCPTO_SBRTSA_SGRDAD            ,
                                                            CLCLO_DFRNCIA_CNCPTO_SB_SGRDAD  ,
                                                            SLDO_FVR_CNCPTO_SBRTSA_SGRDAD   ,
                                                            CLCLO_CNCPTO_ANTRIOR_SB_SGRDAD  ,
                                                            CLCLO_DFRNCIA_PGO_SBRTS_SGRDAD  ,
                                                            CLCLO_PGO_SBRTSA_SGRDAD         ,
                                                            CLCLO_DSCNTO_SBRTSA_SGRDAD      ,
                                                            CLCLO_INTRES_SBRTSA_SGRDAD      ,
                                                            CLCLO_DSCNTO_INTRES_SBR_SGRDAD  ,
                                                            CLCLO_SLDO_FVR_PGO_SBRT_SGRDAD  ,
                                                            TTL_IMPSTO_CRGO                 ,
                                                            MENS_VLR_EXNCION_EXNRCI_IMPSTO  ,
                                                            MNS_RTNCNES                     ,
                                                            MNS_AUTRRTNCNES                 ,
                                                            MNS_ANTCPO_LIQDDO_ANIO_ANTRIOR  ,
                                                            ANTCPO_ANIO_SGNTE     ,
                                                            SLDO_FVR_CNCPTO_ANTCPO,
                                                            DFRNCIA_CNCPTO_ANTCPO ,
                                                            VLR_CNCPTO_ANTCPO     ,
                                                            CLCLO_INTRS_ANTCPO    ,
                                                            CLCLO_PGO_CNCPTO_ANTCPO          ,
                                                            CLCLO_DFRNCIA_PGO_CNCPTO_ANTCPO  ,
                                                            CLCLO_DSCNTO_INTRES_CNCPTO_ANTCPO ,
                                                            CLCLO_CNCPTO_ANTRIOR_ANTCPO      ,
                                                            CLCLO_SLDO_FVR_PGO_ANTCPO        ,
                                                            TPO_SNCION      ,
                                                            TPO_CLCLO_SNCION,
                                                            SNCION_MNUAL    ,
                                                            SNCION_SGRDA    ,
                                                            CLCLO_IMPSTO_CRGO_SNCION ,
                                                            CLCLO_NTO_SNCION,
                                                            SNCION_SLCCNDA,
                                                            DFRNCIA_CNCPTO_SNCION,
                                                            CLCLO_DFRNCIA_PGO_SNCION ,
                                                            VLR_CNCPTO_SNCION  ,
                                                            CLCLO_DSCNTO_SNCION,
                                                            CLCLO_SLDO_FVR_PGO_SNCION,
                                                            MNS_SLDO_FVR_PRDO_ANTRIOR,
                                                            CLCLO_TTL_SLDO_CRGO,
                                                            TTL_SLDO_CRGO,
                                                            TTL_SLDO_FVOR,
                                                            VLR_PGR      ,
                                                            DSCNTO_PRNTO_PGO   ,
                                                            INTRSES_MRA,
                                                            TTL_PGAR,
                                                            APRTE_VLNTRIO,
                                                            VLR_PGO_VLNTRIO,
                                                            DSTNO_APRTE_VLNTRIO,
                                                            TTL_PGAR_PGO_VLNTRIO,
                                                            VLR_PGAR_BNCOS ,
                                                            CLCLO_VLR_PGAR_BNCOS,
                                                            ID_SJTO_RSPNSBLE_FRMA,
                                                            CDGO_IDNTFCCION_TPO_RSPNS_FRMA  ,
                                                            IDNTFCCION_RSPNS_FRMA ,
                                                            ID_SJTO_RSPNSBLE_FR_RVS_CNTDOR  ,
                                                            CDGO_IDNTFCCION_TPO_RSP_FRMA_R  ,
                                                            IDNTFCCION_RSPNS_FR_RVS_CNTDOR  ,
                                                            ITEM_CERO                       ,
                                                            ETQUETA_FRMA_PRNCPAL            ,
                                                            ETQUETA_FRMA_SCNDRIA            ,
                                                            MNS_VLR_EXNCION_SBRE_IMPSTO     ,
                                                            MENS_VLR_EXNCN_SBRE_IMPSTO      ,
                                                            MENS_RTNCINES_PRCTRON_PRDO      ,
                                                            REVISADO                        ,
                                                            TARJETA_PROFESIONAL             ,
                                                            NMBRE_RSPNS_FRMA				)) x
                                                            where x.columna = v_resultado ;
                                                                
         pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'IF  c_vlor.columna => '||v_columna ||' =  v_resultado => '||v_resultado, 6);
         
        --pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'ID ATRIBUTO  => '||'RGN'||c_hmlgcion.id_frmlrio_rgion_orgn||'ATR'||c_hmlgcion.id_frmlrio_rgion_atrbto_orgn||'FLA'||1, 6);
             case 
                when v_columna = 'ID_DPRTMNTO' then 
                    select  a.nmbre_dprtmnto  
                    into    v_display_value
                    from    df_s_departamentos  a
                    where a.id_dprtmnto    =  to_char(v_valor);
                when v_columna = 'ID_MNCPIO' then 
                    select  a.nmbre_mncpio  as text
                    into    v_display_value
                    from    df_s_municipios a
                    where a.id_mncpio     = to_char(v_valor);                   
                when v_columna = 'ID_CLASIFICACION' then  
                    select  a.nmbre_sjto_tpo
                    into    v_display_value
                    from    df_i_sujetos_tipo   a
                    where a.id_sjto_tpo  = to_char(v_valor);
                when v_columna = 'CDGO_OPCION_DE_USO' then  
                     v_display_value := to_char(v_valor) ; 
                when v_columna = 'NMBRES_RZN_SCIAL' then  
                     v_display_value := to_char(v_valor) ;                      
                when v_columna = 'FCHA_MXMA_PRSNTCION' then  
                     v_display_value := to_char(v_valor) ;   
                when v_columna = 'CLCLO_DCLRCION_CRRCCION' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'CDGO_IDNTFCCION_TPO' then  
                    select  dscrpcion_idntfccion_tpo  
                    into    v_display_value
                    from    df_s_identificaciones_tipo
                    where   cdgo_idntfccion_tpo =to_char(v_valor);				 
                when v_columna = 'IDNTFCCION' then  
                    v_display_value := to_char(v_valor) ; 					 					 
                when v_columna = 'DGTO_VRFCCION_DCLRNTE' then  
                    v_display_value := to_char(v_valor) ; 					 					 
                when v_columna = 'DRCCION_NTFCCION' then  
                    v_display_value := to_char(v_valor) ; 					 					 
                when v_columna = 'TLFNO' then  
                    v_display_value := to_char(v_valor) ; 					 					 
                when v_columna = 'CRREO_ELCTRNCO' then  
                    v_display_value := to_char(v_valor) ; 					 					 
                when v_columna = 'AVSS_TBLRS' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'CNSRCIO_UNION_TMPRAL' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'RLZA_ACTDS_PNIO_AUTNMO' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'CNCLCION_ESTBLCMIENTO' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'ES_AGNTE_AUTRTNDOR' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'TPO_SNCION' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'TPO_CLCLO_SNCION' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'APRTE_VLNTRIO' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'DSTNO_APRTE_VLNTRIO' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'IDNTFCCION_RSPNS_FRMA' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'IDNTFCCION_RSPNS_FR_RVS_CNTDOR' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'ETQUETA_FRMA_PRNCPAL' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'ETQUETA_FRMA_SCNDRIA' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'REVISADO' then  
                    v_display_value := to_char(v_valor) ; 
                when v_columna = 'TARJETA_PROFESIONAL' then  
                    v_display_value := to_char(v_valor) ;
                when v_columna = 'NMBRE_RSPNS_FRMA' then  
                    v_display_value := to_char(v_valor) ;
                when v_columna = 'ID_SJTO_RSPNSBLE_FRMA' then  
                    select a.prmer_nmbre || ' ' || a.prmer_aplldo || ' ' || a.sgndo_aplldo 
                    into    v_display_value
                    from si_i_sujetos_responsable a
                    where a.id_sjto_rspnsble = to_char(v_valor);
                    
                when v_columna = 'CDGO_IDNTFCCION_TPO_RSPNS_FRMA' then  
                    select  dscrpcion_idntfccion_tpo  
                    into    v_display_value
                    from    df_s_identificaciones_tipo
                    where   cdgo_idntfccion_tpo =to_char(v_valor);
                    
                when v_columna = 'ID_SJTO_RSPNSBLE_FR_RVS_CNTDOR' then           
                    select a.prmer_nmbre || ' ' || a.prmer_aplldo || ' ' || a.sgndo_aplldo 
                    into    v_display_value
                    from si_i_sujetos_responsable a
                    where a.id_sjto_rspnsble = to_char(v_valor);
                    
                when v_columna = 'CDGO_IDNTFCCION_TPO_RSP_FRMA_R' then  
                    select  dscrpcion_idntfccion_tpo  
                    into    v_display_value
                    from    df_s_identificaciones_tipo
                    where   cdgo_idntfccion_tpo =to_char(v_valor);                    
                when v_columna = 'REVISADO' then                            
                    select  a.dscrpcion_rspnsble_tpo
                    into    v_display_value
                    from    df_s_responsables_tipo  a
                    where   a.cdgo_rspnsble_tpo = to_char(v_valor);  
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'REVISADO  => ' ||  v_valor, 6);

                when v_columna = 'TTAL_IMPSTO_INDSTRIA_CMRCIO' then   
                   
                    -- v_display_value:=  to_char(v_valor,'FM999G999G999G999');
                     v_display_value:=  to_char(to_number(v_valor),'FM999G999G999G999G999');
                     
                else 
                    v_display_value:=  to_char(to_number(v_valor),'FM999G999G999G999G999');
                end case;
                
                select  JSON_OBJECT('ID'            VALUE 'RGN'||c_hmlgcion.id_frmlrio_rgion_orgn||'ATR'||c_hmlgcion.id_frmlrio_rgion_atrbto_orgn||'FLA'||1,
                                'ID_FRMLRIO_RGION'  VALUE TO_CHAR(c_hmlgcion.id_frmlrio_rgion_orgn),
                                'ID_FRMLRIO_RGION_ATRBTO' VALUE TO_CHAR(c_hmlgcion.id_frmlrio_rgion_atrbto_orgn),
                                'FLA'               VALUE 1,
                                'NEW'               VALUE TO_CHAR(v_valor),
                                'DISPLAY'           VALUE TO_CHAR(v_display_value),
                                'ACCION'            VALUE 'I',
                                'ORDEN'             VALUE '1'                                                
                                   )
                INTO    v_json
                FROM    DUAL ; 
    
                 -- pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'v_json v_resultado['||v_resultado||']-->'||v_json, 6);
                            -- DBMS_OUTPUT.put_line(v_json);
                            insert into gi_g_dclrcnes_crga_trza (id
                                                                 ,id_frmlrio_rgion, 
                                                                 id_frmlrio_rgion_atrbto,fla,
                                                                 new_valor,
                                                                 display,
                                                                 accion,
                                                                 orden )
                                            values('RGN'||c_hmlgcion.id_frmlrio_rgion_orgn||'ATR'||c_hmlgcion.id_frmlrio_rgion_atrbto_orgn||'FLA'||1,
                                                    TO_CHAR(c_hmlgcion.id_frmlrio_rgion_orgn), 
                                                    TO_CHAR(c_hmlgcion.id_frmlrio_rgion_atrbto_orgn),
                                                    '1',
                                                    TO_CHAR(v_valor),
                                                    TO_CHAR(v_display_value),
                                                    'I',
                                                    '1');
                         exception 
                                    when no_data_found then
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'No se encontro datos para el item : '||c_hmlgcion.name, 6);

                                    null;
                                    when too_many_rows then
                                     pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Se encontro más de un registro para el atributo:  '||v_resultado, 6);

                                end ;
                                
                end if ;
               
        end loop;
               
                select  JSON_ARRAYAGG(JSON_OBJECT(  'ID'                VALUE ID,
                                                    'ID_FRMLRIO_RGION'  VALUE TO_CHAR(ID_FRMLRIO_RGION),
                                                    'ID_FRMLRIO_RGION_ATRBTO' VALUE TO_CHAR(ID_FRMLRIO_RGION_ATRBTO),
                                                    'FLA'               VALUE TO_CHAR(FLA),
                                                    'NEW'               VALUE TO_CHAR(new_valor),
                                                    'DISPLAY'           VALUE TO_CHAR(display),
                                                    'ACCION'            VALUE 'I',
                                                    'ORDEN'             VALUE ORDEN
                                                 )RETURNING CLOB )
                INTO    v_json
                FROM    gi_g_dclrcnes_crga_trza  ; 
   
                insert into muerto (n_001,v_001,c_001, t_001) values(111,'json_resultado',v_json,systimestamp );commit;
                delete gi_g_dclrcnes_crga_trza;commit ;
                
   
        end;
    
     begin  
                   -- p_id_dclrcion := p_id_dclrcion_v2;
                    v_id_dclrcion := null;
                    --VALIDA SI LA DECLARACI?N EXISTE                  
                  
                  pkg_gi_declaraciones.prc_rg_declaracion(  p_cdgo_clnte          => p_cdgo_clnte
                                                            , p_id_dclrcion_vgncia_frmlrio  => p_id_dclrcion_vgncia_frmlrio
                                                            , p_id_cnddto_vgncia    => null
                                                            , p_id_usrio            => p_id_usrio
                                                            , p_json                => v_json
                                                            , p_id_orgen_tpo        => 1                                                        
                                                            , p_id_dclrcion         => v_id_dclrcion
                                                            , p_id_sjto_impsto      => v_id_sjto_impsto                                                       
                                                            , o_cdgo_rspsta         => o_cdgo_rspsta
                                                            , o_mnsje_rspsta        => o_mnsje_rspsta);
                
                                                        
            o_id_dclrcion := v_id_dclrcion;
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'o_cdgo_rspsta: '||o_cdgo_rspsta||' - v_id_dclrcion :'||o_id_dclrcion , 6);

     end;
    
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_gi_declaraciones.prc_rg_declaracion',  v_nl, 'Proceso Terminado con exito', 6);
    --commit;
    end prc_hg_formulario;