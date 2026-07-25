	/*
    * Función que retorna los conceptos pagados de la declaracion inicial
    * Creación      : 7/02/2024
    * Modificación  : 7/02/2024
    * Brayan Villegas
    */                           
    function fnc_co_cncptos_antriores(p_id_dclrcion in gi_g_declaraciones.id_dclrcion%type) return varchar2;  
							   
							   
	/*
    * Función que retorna los conceptos pagados de la declaracion inicial
    * Creación      : 7/02/2024
    * Modificación  : 7/02/2024
    * Brayan Villegas
    */    

    function fnc_co_cncptos_antriores(p_id_dclrcion in gi_g_declaraciones.id_dclrcion%type) return varchar2 as
        v_json_cncptos varchar2 (4000);
      begin
            select json_object('CONCEPTOS' value 
                                json_arrayagg(json_object(b.name value 
                                                          c.vlor-- c.vlor_dsplay
                                                         )
                                             )
                              )as_json
            into v_json_cncptos
            from gi_d_formulario_hmlg_dtlle a 
            join apex_190100.wwv_flow_step_items b on a.id_frmlrio_rgion_atrbto_pgna = b.id
            join gi_g_declaraciones_detalle c on c.id_frmlrio_rgion = a.id_frmlrio_rgion_orgn
                                              and c.id_frmlrio_rgion_atrbto = a.id_frmlrio_rgion_atrbto_orgn
            where c.id_dclrcion = p_id_dclrcion
            and b.source in ('CNCPTO_INDSTRIA_CMRCIO',--'VLOR_PGO_INDSTRIA_CMRCIO',  --CÁLCULO CONCEPTO ANTERIOR IMPUESTO INDUSTRIA Y COMERCIO 
                             'CNCPTO_AVSOS_TBLROS',--'VLR_PGO_AVSOS_TBLROS',--CÁLCULO CONCEPTO ANTERIOR IMPUESTO DE AVISOS Y TABLEROS 
                             'CNCPTO_SBRTSA_BMBRIL',--'CLCLO_VLR_PGO_SBRTSA_BMBRIL',--CÁLCULO CONCEPTO ANTERIOR SOBRETASA BOMBERIL 
                             'ANTCPO_ANIO_SGNTE',--CÁLCULO CONCEPTO ANTERIOR ANTICIPO DEL AÑO SIGUIENTE DE SEGURIDAD
                             'CNCPTO_SBRTSA_SGRDAD',--CÁLCULO CONCEPTO ANTERIOR SOBRETASA DE SEGURIDAD
                             'CLCLO_DSCNTO_INDSTRIA_CMRCIO',
                             'CLCLO_DSCNTO_AVSOS_TBLROS',
                             'CLCLO_DSCNTO_SBRTSA_BMBRIL',
                             'CLCLO_DSCNTO_INTRES_IND_CMRCIO',
                             'CLCLO_DSCNTO_INTRES_AVSOS_TBLR',
                             'CLCLO_DSCNTO_INTRES_SBR_BMBRIL',
                             'INTRSES_MRA',
                             'TTL_PGAR',
                             'VLR_CNCPTO_SNCION',
                             'CLCLO_DSCNTO_SNCION',
                             'VLR_CNCPTO_ANTCPO',
                             'TTL_SLDO_FVOR',
                             'TTL_SLDO_CRGO');
                             
        return v_json_cncptos;
      end fnc_co_cncptos_antriores;
