function fnc_cl_descuento_x_vgncia_prdo(p_cdgo_clnte          			in number,
                                            p_id_impsto           			in number,
                                            p_id_impsto_sbmpsto       		in number,
                                            p_vgncia                    	in number,
                                            p_id_prdo                     	in number,
                                            p_id_cncpto           			in number,
                                            p_id_orgen                    	in number   default null,
                                            p_id_sjto_impsto              	in number   default null,
                                            p_fcha_pryccion         		in date,
                                            p_vlor                        	in number,
                                            p_cdna_vgncia_prdo_pgo        	in varchar2 default null,
                                            p_cdna_vgncia_prdo_ps     		in varchar2 default null,
                                            p_fcha_incio_cnvnio           	in date   default null,
                                            p_id_cncpto_base              	in number   default null,
                                            p_cdgo_mvmnto_orgn            	in varchar2 default null,
                                            p_vlor_cptal                  	in number   default null,
                                            p_indcdor_clclo               	in varchar2 default null,
                                            p_id_rnta                     	in varchar2 default null,
                                            p_indcdor_aplca_dscnto_cnvnio   in varchar2 default null,
                                            p_indcdor_aplca_dscnto_ci       varchar2  default null,
                                            p_id_cnvnio                     in number   default null,
                                            p_indcdor_cnvnio                in varchar2 default 'N',
                                            p_cta_incial_prcntje_vgncia     in number   default null, -- Porcentaje cuota inicial convenios
                                            p_nmro_ctas_cnvnio              in number   default null,
                                            p_cdna_vgncia_prdo_cnvnio       in varchar2 default null,
                                            p_vlor_cta_incial_cnvnio        in number   default 0,
                                            p_id_cnvnio_tpo                 in number   default null,
                                            p_cdgo_orgen                    in varchar2 default 'DNO', --Se agrega el parametro p_cdgo_orgen para definifir si el calculo del concepto proviene de DOCUMENTOS  Ejemplo: DNO = DOCUMENTO ; DCL= DECLARACIONES
                                            p_cdgo_dcmnto_tpo               varchar2    default 'DNO',
                                            p_id_dscnto_rgla                in number default null
                                            ) 
        return g_dtos_dscntos pipelined is

        -- !! --------------------------------------------------------------------- !! --
        -- !! Funcion para calcular los descuentos. Retorna el porcentaje           !! --
        -- !! del decuento y el id la regla de decuento que corresponde             !! --
        -- !! --------------------------------------------------------------------- !! --

        v_nl                    number;
        v_prdo                  df_i_periodos.prdo%type;
        v_dtos_dscntos          t_dtos_dscntos;
        v_cntdad_cndcion        number := 0;
        v_json                  clob;
        v_indcdor_cmplio        varchar2(1);
        v_rspstas               pkg_gn_generalidades.g_rspstas;
        v_encntro_vgncia_prdo   number  := 0;
        v_encntro_sldo          number  := 0;
        v_indcdor_otrga_dscnto  varchar2(1) := 'N';
        v_indcdor_cmple_cndcion varchar2(1) := 'N';
        v_vlor_sldo             number      := p_vlor;
        v_vlor_cnvnio           number      := p_vlor;
        v_exprsion              varchar2(50);
        v_nmro_dcmles           number := -1; /*to_number( pkg_gn_generalidades.fnc_cl_defniciones_cliente( p_cdgo_clnte          => p_cdgo_clnte,
                                                                                                      p_cdgo_dfncion_clnte_ctgria => 'GFN',
                                                                                                      p_cdgo_dfncion_clnte      => 'RVD'));*/
        v_fcha_dsde             date; --Captura le fecha desde para consultar el valor del indicador economico actual
        v_fcha_hsta             date; --Captura le fecha hasta para consultar el valor del indicador economico actual

        v_vlor_indcdor          number := 0; --Captura el valor unitario del indicador economico seleccionado.
        v_vlor_cuantia_mnma     number  :=0; --Captura el valor de la cuantia minina si tiene parametrizado usa valor cuantia minina
        v_vlor_cptal_mnos_dscnto number :=0; --Variable para guardar el valor del capital menos el valor del descuento otorgado.


        v_cdgo_rspsta           number;
        v_mnsje_rspsta          varchar(4000);

        --acumulador de descuento
        v_vlor_acmldor_dscnto   number := 0;
        v_vlor_sldo_cnvnio      number := 0;
        v_exste_dscnto_cnvnio   number;

    begin
    
        -- Determinamos el nivel del Log de la UPv
        v_nl := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo');
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, 'Entrando ' || systimestamp, 1);
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, 'datos ' || p_id_impsto||' '||p_id_impsto_sbmpsto ||' '|| p_vgncia||' '|| p_id_prdo||' '||p_id_cncpto ||' '||p_id_orgen||' '||p_id_sjto_impsto||' '||p_fcha_pryccion||' '||p_vlor||' '||p_cdna_vgncia_prdo_pgo||' '||p_cdna_vgncia_prdo_ps, 1);
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, 'p_cdgo_dcmnto_tpo ' || p_cdgo_dcmnto_tpo, 1);

        -- Si el convenio tiene parametrizado que no se le den descuentos
        if p_indcdor_aplca_dscnto_cnvnio = 'N' or p_indcdor_aplca_dscnto_ci = 'N' then
          return;
        end if;

        begin
            select vlor
              into v_exprsion
              from df_i_definiciones_impuesto
             where cdgo_clnte           = p_cdgo_clnte
               and id_impsto            = p_id_impsto
               and cdgo_dfncn_impsto    = 'RVD';
        exception
            when others then
                v_exprsion := 'round(:valor,'|| nvl(v_nmro_dcmles,-1) ||')';
        end;

        begin
            select prdo
              into v_prdo
              from df_i_periodos
             where cdgo_clnte   = p_cdgo_clnte
               and id_impsto    = p_id_impsto
               and id_prdo      = p_id_prdo;
        exception
            when others then
                v_prdo := 1;
        end;
        v_mnsje_rspsta  := '******* p_cdgo_clnte => '   || p_cdgo_clnte         ||
                           ' p_id_impsto => '           || p_id_impsto          ||
                           ' p_id_impsto_sbmpsto => '   || p_id_impsto_sbmpsto  ||
                           ' p_vgncia => '              || p_vgncia             ||
                           ' p_vlor => '                || p_vlor               ||
                           ' v_prdo => '                || v_prdo               ||
                           ' p_id_cncpto => '           || p_id_cncpto          ||
                           ' p_fcha_pryccion => '       || p_fcha_pryccion      ||
                           ' p_id_prdo => '             || p_id_prdo            ||
                           ' p_id_orgen => '            || p_id_orgen           ||
                           ' p_fcha_incio_cnvnio => '   || p_fcha_incio_cnvnio  ||
                           ' p_id_cncpto_base => '      || p_id_cncpto_base     ||
                           ' p_cdgo_mvmnto_orgn => '    || p_cdgo_mvmnto_orgn   ||
                           ' p_vlor_cptal => '          || p_vlor_cptal         ||
                           ' p_indcdor_clclo => '       || p_indcdor_clclo      ||
                           ' p_indcdor_cnvnio => '      || p_indcdor_cnvnio     ||
                           ' p_id_cnvnio => '           || p_id_cnvnio          ||
                           ' p_nmro_ctas_cnvnio => '    || p_nmro_ctas_cnvnio   ||
                           ' p_cdna_vgncia_prdo_cnvnio => '    || p_cdna_vgncia_prdo_cnvnio   ||
                           ' p_vlor_cta_incial_cnvnio => '    || p_vlor_cta_incial_cnvnio   ||
                           ' p_id_rnta  => '            || p_id_rnta  ||
                            ' p_cdgo_dcmnto_tpo  => '            || p_cdgo_dcmnto_tpo  ||
                           ' p_cdgo_orgen  => '         || p_cdgo_orgen  ;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

        for c_rglas in (select *
                          from v_re_g_descuentos_regla a
                         where cdgo_clnte                   = p_cdgo_clnte
                           and id_impsto                    = p_id_impsto
                           and id_impsto_sbmpsto            = p_id_impsto_sbmpsto
                           and (p_vgncia * 100 ) + v_prdo   between (vgncia_dsde * 100 ) + prdo_dsde
                                                                and (vgncia_hsta * 100 ) + prdo_hsta
                           and id_cncpto                    = p_id_cncpto

                           --and p_fcha_pryccion              between fcha_dsde and fcha_hsta
                           -- si el tipo del descuento extiende el tiempo. SOLO APLICA PARA CONVENIOS
                           -- Req. 0026293. Se adiciona  'and p_id_dscnto_rgla is null'
                           and (case when p_fcha_incio_cnvnio is null and  indcdor_aplccion = 'D' and p_id_dscnto_rgla is null then --- NO ES UN CONVENIO

                                    --Req0025803
                                    --trunc(p_fcha_pryccion)
                                    (case when p_cdgo_dcmnto_tpo in ('DNO','DAB') and indcdor_dcmnto_tpo = 'A' then   -- Cuando aplica para ambos --Req0025803
                                           trunc(p_fcha_pryccion)
                                        when p_cdgo_dcmnto_tpo = 'DNO' and indcdor_dcmnto_tpo = 'N' then  --Aplica para DNO
                                           trunc(p_fcha_pryccion)
                                        when p_cdgo_dcmnto_tpo = 'DAB' and indcdor_dcmnto_tpo = 'B' then  --Aplica para DAB
                                           trunc(p_fcha_pryccion)
                                     else
                                        add_months( sysdate , 60)
                                     end)
                                     --Req0025803 fin

                                when p_fcha_incio_cnvnio is not null and  indcdor_aplccion = 'C' and p_id_dscnto_rgla is null then ---  ES UN CONVENIO

                                    --- 1. Aplica para convenio?
                                    --- 2. Extiende el tiempo ?
                                    (case when ind_extnde_tmpo = 'N' and indcdor_aplccion = 'C' then   -- Solo aplica para las cuotas que esten entre fecha desde hasta
                                           trunc(p_fcha_pryccion)
                                        when ind_extnde_tmpo = 'S' and indcdor_aplccion = 'C' then -- aplica para todas las cuotas siempre y cuando la fecha de la solicitud del acuerdo este entre fecha desde hasta
                                           trunc(p_fcha_incio_cnvnio)
                                     else
                                        add_months( sysdate , 60)
                                     end)

                                when indcdor_aplccion = 'A' and p_id_dscnto_rgla is null then ---  PARA AMBOS
                                    case when p_fcha_incio_cnvnio is null then --- NO ES UN CONVENIO

                                        --Req0025803
                                        --trunc(p_fcha_pryccion)
                                        (case when p_cdgo_dcmnto_tpo in ('DNO','DAB') and indcdor_dcmnto_tpo = 'A' then   -- Cuando aplica para ambos --Req0025803
                                               trunc(p_fcha_pryccion)
                                            when p_cdgo_dcmnto_tpo = 'DNO' and indcdor_dcmnto_tpo = 'N' then  --Aplica para DNO
                                               trunc(p_fcha_pryccion)
                                            when p_cdgo_dcmnto_tpo = 'DAB' and indcdor_dcmnto_tpo = 'B' then  --Aplica para DAB
                                               trunc(p_fcha_pryccion)
                                         else
                                            add_months( sysdate , 60)
                                         end)
                                         --Req0025803 fin

                                    else --p_fcha_incio_cnvnio is not null then ---  ES UN CONVENIO
                                        (case when ind_extnde_tmpo = 'N' and indcdor_aplccion = 'A' then
                                                   trunc(p_fcha_pryccion)
                                                when ind_extnde_tmpo = 'S' and indcdor_aplccion = 'A' then
                                                   trunc(p_fcha_incio_cnvnio)
                                             else
                                                add_months( sysdate , 60)
                                           end)
                                    end          
                                when p_cdgo_dcmnto_tpo = 'DNO' and p_id_dscnto_rgla is not null then -- Req. 26293
                                    fcha_dsde 

                                end ) between fcha_dsde and fcha_hsta
                           -----------------------------------------------------------------------------
                           --and actvo                        = 'S'
                           -- Req. 0026293
                           and actvo = ( case when p_id_dscnto_rgla is not null then actvo
                                         else 'S' end )
                           and a.id_dscnto_rgla = ( case when p_id_dscnto_rgla is not null then to_number(p_id_dscnto_rgla) else  a.id_dscnto_rgla end )  

                      order by prcntje_dscnto asc) loop
                      
                       v_mnsje_rspsta := '------------------ loop  => ' || c_rglas.id_dscnto_rgla ||
                                  ' dscrpcion => ' || c_rglas.dscrpcion ||  ' tipo interes => ' || c_rglas.tpo_intres_bncrio;
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                 
                 
                 
                -- Si es un acuerdo de pago
                -- Se busca si la regla de descuento esta parametrizada para el tipo de acuerdo de pago
                if p_indcdor_cnvnio = 'S' and c_rglas.indcdor_aplccion in ('C','A') then
                    begin
                        select 1
                        into v_exste_dscnto_cnvnio
                        from gf_d_convenios_tpo_dscnto
                        where id_cnvnio_tpo     = p_id_cnvnio_tpo
                            and id_dscnto_rgla  = c_rglas.id_dscnto_rgla;

                            v_mnsje_rspsta  := '---> --->   ---> v_exste_dscnto_cnvnio => ' || v_exste_dscnto_cnvnio  ;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                    exception
                        when no_data_found then
                            v_mnsje_rspsta  := '---> --->   ---> no_data_found '  ;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                            continue;
                        when others then
                             continue;
                        end;
                end if;

                 v_mnsje_rspsta := '------------------ id_dscnto_rgla => ' || c_rglas.id_dscnto_rgla ||
                                  ' dscrpcion => ' || c_rglas.dscrpcion ||  ' tipo interes => ' || c_rglas.tpo_intres_bncrio;
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                begin
                    select count(1)
                      into v_cntdad_cndcion
                      from re_g_descuentos_condicion
                     where id_dscnto_rgla = c_rglas.id_dscnto_rgla
                       and actvo = 'S';
                exception
                    when others then
                        v_cntdad_cndcion := 0;
                end;
                v_mnsje_rspsta  := 'v_cntdad_cndcion => ' || v_cntdad_cndcion;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);



                if v_cntdad_cndcion > 0 then
                    for c_dscnto_cndcion in (select *
                                                from re_g_descuentos_condicion
                                               where id_dscnto_rgla = c_rglas.id_dscnto_rgla
                                                 and actvo          = 'S' ) loop

                        v_mnsje_rspsta  := 'id_dscnto_cndcion => '          || c_dscnto_cndcion.id_dscnto_cndcion ||
                                            ' cdgo_dscnto_cndcion_tpo => '  || c_dscnto_cndcion.cdgo_dscnto_cndcion_tpo;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                        if c_dscnto_cndcion.cdgo_dscnto_cndcion_tpo = 'FNC' then
                            for c_dscntos_fncion in (select *
                                                       from re_g_descuentos_funcion
                                                      where id_dscnto_rgla      = c_rglas.id_dscnto_rgla
                                                        and id_dscnto_cndcion   = c_dscnto_cndcion.id_dscnto_cndcion
                                                        and actvo               = 'S') loop

                                /*
                                 v_json := '{"P_CDGO_CLNTE" : "'       || p_cdgo_clnte             || '"' ||
                                            ',"P_ID_IMPSTO" : "'       || p_id_impsto              || '"' ||
                                            ',"P_ID_IMPSTO_SBMPSTO" :"'    || p_id_impsto_sbmpsto      || '"' ||
                                            ',"P_ID_SJTO_IMPSTO" :"'     || p_id_sjto_impsto         || '"' ||
                                            ',"P_VGNCIA" :"'           || p_vgncia                 || '"' ||
                                            ',"P_FCHA_PRYCCION" :"'        || p_fcha_pryccion          || '"' ||
                                            ',"P_CDNA_VGNCIA_PRDO_PGO" :"' || p_cdna_vgncia_prdo_pgo   || '"' ||
                                            ',"VGNCIA_DSDE" :"'            || c_rglas.vgncia_dsde      || '"' ||
                                            ',"P_ID_ORGEN" :"'             || p_id_orgen               || '"' ||
                                            ',"VGNCIA_HSTA" :"'            || c_rglas.vgncia_hsta      || '"' ||
                                            ',"P_ID_PRDO" :"'        || p_id_prdo                || '"' ||
                                            ',"P_CDGO_MVMNTO_ORGN" :"'     || p_cdgo_mvmnto_orgn       || '"' ||
                                            ',"P_ID_RNTA" :"'            || p_id_rnta                || '"' ||
                      ',"P_FCHA_INCIO_CNVNIO" :"'    || p_fcha_incio_cnvnio      || '"' ||
                      ',"P_INDCDOR_CNVNIO" :"'     || p_indcdor_cnvnio         || '"' ||
                      ',"P_ID_CNVNIO" :"'            || p_id_cnvnio              || '"' ||
                                            ',"P_ID_CNVNIO_TPO" :"'        || p_id_cnvnio_tpo          || '"' ||
                      ',"P_NMRO_CTAS_CNVNIO" :"'     || p_nmro_ctas_cnvnio       || '"' ||
                                            ',"P_CTA_INCIAL_PRCNTJE_VGNCIA" :"'    || p_cta_incial_prcntje_vgncia       || '"' ||
                                            ',"P_CDNA_VGNCIA_PRDO_CNVNIO" :"'    || p_cdna_vgncia_prdo_cnvnio       || '"' ||
                                            ',"P_VLOR_CTA_INCIAL_CNVNIO" :"'     || p_vlor_cta_incial_cnvnio       || '"' ||
                                            ',"P_ID_CNCPTO_BASE" :"'   || p_id_cncpto_base         ||'"}';

                                */


                                 v_json := '{"P_CDGO_CLNTE" : "'       || p_cdgo_clnte             || '"' ||
                                            ',"P_ID_IMPSTO" : "'       || p_id_impsto              || '"' ||
                                            ',"P_ID_IMPSTO_SBMPSTO" :"'    || p_id_impsto_sbmpsto      || '"' ||
                                            ',"P_ID_SJTO_IMPSTO" :"'     || p_id_sjto_impsto         || '"' ||
                                            ',"P_VGNCIA" :"'           || p_vgncia                 || '"' ||
                                            ',"P_FCHA_PRYCCION" :"'        || p_fcha_pryccion          || '"' ||
                                            ',"P_CDNA_VGNCIA_PRDO_PGO" :'  || p_cdna_vgncia_prdo_pgo   || '' ||
                                            ',"VGNCIA_DSDE" :"'            || c_rglas.vgncia_dsde      || '"' ||
                                            ',"P_ID_ORGEN" :"'             || p_id_orgen               || '"' ||
                                            ',"VGNCIA_HSTA" :"'            || c_rglas.vgncia_hsta      || '"' ||
                                            ',"P_ID_PRDO" :"'        || p_id_prdo                || '"' ||
                                            ',"P_CDGO_MVMNTO_ORGN" :"'     || p_cdgo_mvmnto_orgn       || '"' ||
                                            ',"P_ID_RNTA" :"'            || p_id_rnta                || '"' ||
                      ',"P_FCHA_INCIO_CNVNIO" :"'    || p_fcha_incio_cnvnio      || '"' ||
                      ',"P_INDCDOR_CNVNIO" :"'     || p_indcdor_cnvnio         || '"' ||
                      ',"P_ID_CNVNIO" :"'            || p_id_cnvnio              || '"' ||
                                            ',"P_ID_CNVNIO_TPO" :"'        || p_id_cnvnio_tpo          || '"' ||
                      ',"P_NMRO_CTAS_CNVNIO" :"'     || p_nmro_ctas_cnvnio       || '"' ||
                                            ',"P_CTA_INCIAL_PRCNTJE_VGNCIA" :"'    || p_cta_incial_prcntje_vgncia       || '"' ||
                                            ',"P_CDNA_VGNCIA_PRDO_CNVNIO" :"'    || p_cdna_vgncia_prdo_cnvnio       || '"' ||
                                            ',"P_VLOR_CTA_INCIAL_CNVNIO" :"'     || p_vlor_cta_incial_cnvnio       || '"' ||
                                            ',"P_CDGO_ORGEN" :"'         || p_cdgo_orgen             || '"'  ||
                                            ',"P_ID_CNCPTO_BASE" :"'     || p_id_cncpto_base         ||'"}';

                                v_mnsje_rspsta  := 'id_dscnto_fncion => '               || c_dscntos_fncion.id_dscnto_fncion ||
                                                   ' id_rgla_ngcio_clnte_fncion => '    || c_dscntos_fncion.dscrpcion ||
                                                   ' dscrpcion => '                     || c_dscntos_fncion.dscrpcion ||
                                                   ' v_json => '                        || v_json;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                begin
                                    v_mnsje_rspsta := 'Entro al begin de pkg_gn_generalidades.prc_vl_reglas_negocio ' ;
                                    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                                          null,
                                                          'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                                          v_nl,
                                                          v_mnsje_rspsta,
                                                          1);
                                    pkg_gn_generalidades.prc_vl_reglas_negocio(p_id_rgla_ngcio_clnte_fncion =>  to_char(c_dscntos_fncion.id_rgla_ngcio_clnte_fncion)
                                                                              ,p_xml            =>  v_json
                                                                              ,o_indcdor_vldccion     =>  v_indcdor_cmplio
                                                                              ,o_rspstas          =>  v_rspstas);
                                    v_mnsje_rspsta  := 'v_rspstas.count => '      || v_rspstas.count ||
                                                       ' v_indcdor_cmplio => '    ||v_indcdor_cmplio;
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                exception
                                    when others then
                                        v_indcdor_cmple_cndcion := 'N';
                                        v_cdgo_rspsta := 1;
                                        v_mnsje_rspsta  := 'v_cdgo_rspsta: '|| v_cdgo_rspsta||
                                                        ' Problemas al ejecutar las reglas de negocio del sujeto no. v_json => '|| v_json || '. ' || sqlcode || ' -- ' || sqlerrm;
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                                        exit;
                                end;

                                if v_rspstas.count = 0 then
                                    v_indcdor_cmple_cndcion := 'N';
                                    --exit;
                                    v_cdgo_rspsta := 2;
                                    v_mnsje_rspsta  := 'v_cdgo_rspsta: '|| v_cdgo_rspsta||
                                                    ' Las validaciones por regla de negocio no arrojan resultados para v_json => '|| v_json ;
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                                end if;

                                if v_indcdor_cmplio = 'S' then
                                    v_indcdor_cmple_cndcion := 'S';
                                    v_indcdor_otrga_dscnto  := 'S';
                                elsif v_indcdor_cmplio = 'N' then
                                    v_indcdor_cmple_cndcion := 'N';
                                    v_indcdor_otrga_dscnto  := 'N';
                                    exit;
                                end if;
                                v_mnsje_rspsta  := '########## v_indcdor_cmplio: '|| v_indcdor_cmplio  ||
                                                    ' v_indcdor_cmple_cndcion=> '|| v_indcdor_cmple_cndcion||
                                                    ' v_indcdor_otrga_dscnto=> '|| v_indcdor_otrga_dscnto ||
                                                    ' id_dscnto_cndcion => '|| c_dscntos_fncion.id_dscnto_cndcion;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                            end loop;  --for c_dscntos_fncion

                            v_mnsje_rspsta  := '########## v_indcdor_cmple_cndcion despues del loop FNC: '|| v_indcdor_cmple_cndcion ;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                            if v_indcdor_cmple_cndcion = 'N' then
                                exit;
                            else
                                continue;
                            end if;

                        elsif c_dscnto_cndcion.cdgo_dscnto_cndcion_tpo = 'DCM' then
                            for c_vgncia_prdo_rgla in (select *
                                                         from df_i_periodos
                                                        where cdgo_clnte            = p_cdgo_clnte
                                                         and id_impsto              = p_id_impsto
                                                         and id_impsto_sbmpsto      = p_id_impsto_sbmpsto
                                                         and (vgncia * 100 ) + prdo between (c_rglas.vgncia_dsde * 100 ) + c_rglas.prdo_dsde
                                                                                        and (c_rglas.vgncia_hsta * 100 ) + c_rglas.prdo_hsta
                                                       ) loop

                                v_mnsje_rspsta  := 'vgncia => '  || c_vgncia_prdo_rgla.vgncia   ||
                                                   ' id_prdo => '|| c_vgncia_prdo_rgla.id_prdo  ||
                                                   ' prdo => '   || c_vgncia_prdo_rgla.prdo;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                begin
                                    select 1
                                      into v_encntro_vgncia_prdo
                                      from dual,
                                      json_table(p_cdna_vgncia_prdo_pgo, '$.VGNCIA_PRDO[*]'
                                                  columns (vgncia   number path '$.vgncia',
                                                           prdo   number path '$.prdo',
                                                           id_orgen number path '$.id_orgen')) as vgncia_prdo
                                     where vgncia_prdo.vgncia   = c_vgncia_prdo_rgla.vgncia
                                       and vgncia_prdo.prdo     = c_vgncia_prdo_rgla.prdo;

                                    v_mnsje_rspsta  := 'v_encntro_vgncia_prdo => '  || v_encntro_vgncia_prdo ;
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                    v_indcdor_otrga_dscnto := 'S';
                                exception
                                    when no_data_found then
                                        v_mnsje_rspsta  := 'No encontro la vigencia ni en periodo en el json' ;
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                        -- Se valida si el sujeto impuesto tiene saldo
                                        begin
                                            select 1
                                              into v_encntro_sldo
                                              from v_gf_g_cartera_x_vigencia
                                            where id_sjto_impsto    = p_id_sjto_impsto
                                              and vgncia            = c_vgncia_prdo_rgla.vgncia
                                              and id_prdo           = c_vgncia_prdo_rgla.prdo
                                              and id_orgen          = p_id_orgen
                                              and vlor_sldo_cptal > 0;
                                        exception
                                            when others then
                                                v_encntro_sldo := 0;
                                                v_mnsje_rspsta  := 'v_encntro_sldo => ' || v_encntro_sldo || '. ' || sqlcode || ' - ' || sqlerrm;
                                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                        end;
                                        v_mnsje_rspsta  := 'v_encntro_sldo => ' || v_encntro_sldo;
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                                        if v_encntro_sldo > 1 then
                                            v_indcdor_otrga_dscnto := 'N';
                                            exit;
                                        else
                                            v_indcdor_otrga_dscnto := 'S';
                                        end if;
                                    when others then
                                        v_indcdor_otrga_dscnto := 'N';
                                        exit;
                                end;
                            end loop;

                            v_mnsje_rspsta  := 'v_indcdor_otrga_dscnto => ' || v_indcdor_otrga_dscnto;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

                            if v_indcdor_otrga_dscnto = 'S' then
                                v_indcdor_otrga_dscnto := 'S';
                            else
                               v_indcdor_otrga_dscnto := 'N';
                               exit;
                            end if;
                        end if;

                    end loop;  --for c_dscnto_cndcion

                    v_mnsje_rspsta  := '##########v_indcdor_otrga_dscnto => ' || v_indcdor_otrga_dscnto || ' c_rglas.tpo_intres_bncrio : '||c_rglas.tpo_intres_bncrio;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);


                    if v_indcdor_otrga_dscnto = 'S' then
                        -- 03/11/2021. Se calcula el interes bancario
                        if ( c_rglas.tpo_intres_bncrio = 'S' ) then
                            v_dtos_dscntos.vlor_intres_bancario := pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
                                                                                                                    p_id_impsto         => p_id_impsto,
                                                                                                                    p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
                                                                                                                    p_vgncia            => p_vgncia,
                                                                                                                    p_id_prdo           => p_id_prdo,
                                                                                                                    p_id_cncpto         => p_id_cncpto_base,
                                                                                                                    p_cdgo_mvmnto_orgn  => p_cdgo_mvmnto_orgn,
                                                                                                                    p_id_orgen          => p_id_orgen,
                                                                                                                    p_vlor_cptal        => p_vlor_cptal,
                                                                                                                    p_indcdor_clclo     => 'CLD',
                                                                                                                    p_fcha_pryccion     => p_fcha_pryccion,
                                                                                                                    p_tpo_intres        => 'B');
                            v_vlor_sldo := v_dtos_dscntos.vlor_intres_bancario;
                            v_mnsje_rspsta := 'v_vlor_intres_bancario ' || v_dtos_dscntos.vlor_intres_bancario;
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, v_mnsje_rspsta, 6);
                            -----------------------------
                        else
                            -- Se coloca en comentario para calcular descuento sobre descuento 16/01/2023
              --v_vlor_sldo := p_vlor;

                            pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '???? v_vlor_sldo  : '||v_vlor_sldo, 6);
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '???? p_vlor  : '||p_vlor, 6);
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '???? v_vlor_acmldor_dscnto '||v_vlor_acmldor_dscnto, 6);

                            v_vlor_sldo := p_vlor - v_vlor_acmldor_dscnto;


                        end if;

                        v_dtos_dscntos.id_dscnto_rgla           := c_rglas.id_dscnto_rgla;
                        v_dtos_dscntos.prcntje_dscnto           := c_rglas.prcntje_dscnto;
                        --v_dtos_dscntos.vlor_dscnto              := trunc(c_rglas.prcntje_dscnto * v_vlor_sldo);
                        v_dtos_dscntos.vlor_dscnto              := pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion );  -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
                        v_dtos_dscntos.id_cncpto_dscnto         := c_rglas.id_cncpto_dscnto;
                        v_dtos_dscntos.id_cncpto_dscnto_grpo    := c_rglas.id_cncpto_dscnto_grpo;
                        --v_vlor_sldo                             := v_vlor_sldo - pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion );  --round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );

                        --acumulador de descuento 16/01/2023
                        v_vlor_acmldor_dscnto := v_vlor_acmldor_dscnto + v_dtos_dscntos.vlor_dscnto ;

                    else  --if v_indcdor_otrga_dscnto = 'S'
                        v_dtos_dscntos.id_dscnto_rgla           := null;
                        v_dtos_dscntos.prcntje_dscnto           := null;
                        v_dtos_dscntos.vlor_dscnto              := 0;
                        v_dtos_dscntos.id_cncpto_dscnto         := null;
                        v_dtos_dscntos.id_cncpto_dscnto_grpo    := null;
                   end if;

                else  --if v_cntdad_cndcion > 0 then
                    -- 03/11/2021. Se calcula el interes bancario
                    if ( c_rglas.tpo_intres_bncrio = 'S' ) then
                        v_dtos_dscntos.vlor_intres_bancario := pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
                                                                                                                p_id_impsto         => p_id_impsto,
                                                                                                                p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
                                                                                                                p_vgncia            => p_vgncia,
                                                                                                                p_id_prdo           => p_id_prdo,
                                                                                                                p_id_cncpto         => p_id_cncpto_base,
                                                                                                                p_cdgo_mvmnto_orgn  => p_cdgo_mvmnto_orgn,
                                                                                                                p_id_orgen          => p_id_orgen,
                                                                                                                p_vlor_cptal        => p_vlor_cptal,
                                                                                                                p_indcdor_clclo     => 'CLD',
                                                                                                                p_fcha_pryccion     => p_fcha_pryccion,
                                                                                                                p_tpo_intres        => 'B');
                        v_vlor_sldo := v_dtos_dscntos.vlor_intres_bancario;
                        v_mnsje_rspsta := 'v_vlor_intres_bancario ' || v_dtos_dscntos.vlor_intres_bancario;
                        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_gn_documento', v_nl, v_mnsje_rspsta, 6);
                        -----------------------------
                    else
                        v_vlor_sldo := p_vlor - v_vlor_acmldor_dscnto;

                        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_gn_documento', v_nl, '$$$ $$$ v_vlor_sldo : '||v_vlor_sldo, 6);
                        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_gn_documento', v_nl, '$$$ $$$ p_vlor : '||p_vlor, 6);
                        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_gn_documento', v_nl, '$$$ $$$ v_vlor_acmldor_dscnto : '||v_vlor_acmldor_dscnto, 6);

                    end if;
                    v_dtos_dscntos.id_dscnto_rgla           := c_rglas.id_dscnto_rgla;
                    v_dtos_dscntos.prcntje_dscnto           := c_rglas.prcntje_dscnto;
                    --v_dtos_dscntos.vlor_dscnto              := trunc(c_rglas.prcntje_dscnto * v_vlor_sldo); -- pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion ); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
                    v_dtos_dscntos.vlor_dscnto              := pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion ); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
                    v_dtos_dscntos.id_cncpto_dscnto         := c_rglas.id_cncpto_dscnto;
                    v_dtos_dscntos.id_cncpto_dscnto_grpo    := c_rglas.id_cncpto_dscnto_grpo;
                    --v_vlor_sldo                             := v_vlor_sldo - pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion ); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '$$$ v_dtos_dscntos.vlor_dscnto : '||v_dtos_dscntos.vlor_dscnto, 6);
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '$$$ v_exprsion : '||v_exprsion, 6);
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '$$$ c_rglas.prcntje_dscnto : '||c_rglas.prcntje_dscnto, 6);
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '$$$ v_vlor_sldo : '||v_vlor_sldo, 6);

                    --acumulador de descuento 16/01/2023
                    v_vlor_acmldor_dscnto := v_vlor_acmldor_dscnto + v_dtos_dscntos.vlor_dscnto ;
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '$$$ v_vlor_acmldor_dscnto : '||v_vlor_acmldor_dscnto, 6);

                end if;  --if v_cntdad_cndcion > 0 then

                --ojoo
                v_vlor_sldo_cnvnio := p_vlor - v_vlor_acmldor_dscnto;
                v_dtos_dscntos.vlor_sldo_cnvnio := v_vlor_sldo_cnvnio;
                -- fin ojo
                pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, '##########v_vlor_sldo : '||v_vlor_sldo, 6);

                  v_dtos_dscntos.vlor_sldo       := v_vlor_sldo;            -- Ley 2155. Saldo del interes sobre el que se calcula el descuento - Convenios
                  v_dtos_dscntos.ind_extnde_tmpo := c_rglas.ind_extnde_tmpo;-- Ley 2155. Fecha fin de la vigencia del descuento - Convenios
                  v_dtos_dscntos.fcha_fin_dscnto := c_rglas.fcha_hsta;      -- Ley 2155. Si el descuento extiende el tiempo de vignecia para las cuotas fuera de la vigencia inicial - Convenios
                  /*
                  -- 3/11/2021 - SI EL DESCUENTO ES DE LA LEY 2155, SE RECALCULA
                  if ( c_rglas.tpo_intres_bncrio = 'S' and v_dtos_dscntos.vlor_dscnto > 0 ) then
                        v_dtos_dscntos.vlor_dscnto := p_vlor - ( v_dtos_dscntos.vlor_intres_bancario - v_dtos_dscntos.vlor_dscnto );
                        v_mnsje_rspsta  := 'v_dtos_dscntos.vlor_dscnto tpo_intres_bncrio => ' || v_dtos_dscntos.vlor_dscnto;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                  end if;
                  */
          /*
                Se consulta la fecha desde y hasta segun el sysdate para consultar el valor de Indicador economico actual.
            */
            begin

                select trunc(to_date('01/01/'|| to_char(sysdate,'yyyy'))) as fcha_dsde,
                       trunc(to_date('31/12/'|| to_char(sysdate,'yyyy'))) as fcha_hsta
                into v_fcha_dsde,
                     v_fcha_hsta
                from dual ;
           exception
                when others then
                    v_mnsje_rspsta  := 'Error al consultar la vigencia actual ' || sqlcode || ' - ' || sqlerrm;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);

           end;

             /*
                Si c_rglas.indcdor_usa_cuantia_mnna = 'S' se procede a calcular
                el valor unitario del indicador economico parametrizado en la regla de descuento.
             */

             if (c_rglas.indcdor_usa_cuantia_mnna = 'S') then
                    /*
                         Se consulta el valor del indicador economico  actual  si c_rglas.indcdor_ecnmco_actual = 'S'
                         Se consulta el valor del indicador economico  de la vigencia seleccionada  si c_rglas.indcdor_ecnmco_actual = 'N'
                    */
                    begin
                        select a.vlor
                        into   v_vlor_indcdor
                        from df_s_indicadores_economico a
                        where a.CDGO_INDCDOR_TPO  = c_rglas.cdgo_indcdor_tpo
                        and
                        0 =  case
                                when c_rglas.indcdor_ecnmco_actual = 'N' and  trunc(a.fcha_dsde) between to_char('01/01/'||p_vgncia) and to_char('31/12/'||p_vgncia) then 0
                                when c_rglas.indcdor_ecnmco_actual = 'S' and trunc(a.fcha_dsde) between v_fcha_dsde and v_fcha_hsta then 0
                                else 1
                             end ;
                    exception
                        when others then
                        if c_rglas.indcdor_ecnmco_actual = 'S' then
                            v_mnsje_rspsta  := 'Error al consultar el valor de la cuantia minina, validar si existe indicador economico '||c_rglas.cdgo_indcdor_tpo||' para la vigencia ' || to_char(v_fcha_dsde,'yyyy') ||' '|| sqlcode || ' - ' || sqlerrm;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                        else
                            v_mnsje_rspsta  := 'Error al consultar el valor de la cuantia minina, validar si existe indicador economico '||c_rglas.cdgo_indcdor_tpo||' para la vigencia ' || p_vgncia ||' '|| sqlcode || ' - ' || sqlerrm;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
                        end if;
                    end;
             end if;

             if (c_rglas.indcdor_usa_cuantia_mnna = 'S') then

                        v_vlor_cuantia_mnma := v_vlor_indcdor * c_rglas.cuantia_minina;


                        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, 'Entro en IF c_reglas.indcdor_usa_cuantia_mnna = S '||v_vlor_sldo, 6);
                        v_vlor_cptal_mnos_dscnto := v_vlor_sldo - v_dtos_dscntos.vlor_dscnto;

            pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, 'v_vlor_cptal_mnos_dscnto ==> '||v_vlor_cptal_mnos_dscnto, 6);

                        if( v_vlor_cptal_mnos_dscnto < v_vlor_cuantia_mnma) then
                            v_dtos_dscntos.vlor_dscnto := v_vlor_sldo - v_vlor_cuantia_mnma;


                            v_dtos_dscntos.cdgo_indcdor_tpo          := c_rglas.cdgo_indcdor_tpo;
                            v_dtos_dscntos.cuantia_minina            := c_rglas.cuantia_minina ;
                            v_dtos_dscntos.vlor_indcdor              := v_vlor_indcdor ;
                            v_dtos_dscntos.vlor_calculo_indcdor      := v_vlor_cuantia_mnma ;


                            pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo', v_nl, 'v_dtos_dscntos.vlor_dscnto ==> '||v_dtos_dscntos.vlor_dscnto, 6);

                        end if;

            end if;



                  v_dtos_dscntos.cuantia_minina   :=  c_rglas.cuantia_minina;
                  v_dtos_dscntos.cdgo_indcdor_tpo :=  c_rglas.cdgo_indcdor_tpo;
                  v_dtos_dscntos.vlor_indcdor     :=  v_vlor_indcdor;
                  -------------------------------------------------------------------------
                  v_mnsje_rspsta := ' id_dscnto_rgla => ' || v_dtos_dscntos.id_dscnto_rgla ||
                                    ' prcntje_dscnto => ' ||  v_dtos_dscntos.prcntje_dscnto ||
                                    ' vlor_dscnto => ' || v_dtos_dscntos.vlor_dscnto ||
                                    ' id_cncpto_dscnto => ' || v_dtos_dscntos.id_cncpto_dscnto ||
                                    ' id_cncpto_dscnto_grpo => ' ||v_dtos_dscntos.id_cncpto_dscnto_grpo ||
                                    ' v_vlor_sldo => ' || v_vlor_sldo ||
                                    ' cdgo_indcdor_tpo => ' || v_dtos_dscntos.cdgo_indcdor_tpo  ||
                                    ' indcdor_usa_cuantia_mnna => ' || c_rglas.indcdor_usa_cuantia_mnna ||
                                    ' v_vlor_indcdor => ' || v_dtos_dscntos.vlor_indcdor ||
                                    ' v_vlor_cuantia_mnma => ' || v_vlor_cuantia_mnma ||
                                    ' v_vlor_cptal_mnos_dscnto => ' || v_vlor_cptal_mnos_dscnto ||
                                    ' v_vlor_indcdor => ' || v_dtos_dscntos.vlor_indcdor;

                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                        null,
                                        'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                        v_nl,
                                        v_mnsje_rspsta,
                                        1);



            --preguntar 13/04/2023
   if p_indcdor_cnvnio = 'S' and v_dtos_dscntos.vlor_dscnto > 0 then
                 pipe row(v_dtos_dscntos);
             elsif (p_indcdor_cnvnio != 'S' or p_indcdor_cnvnio is null) and v_dtos_dscntos.vlor_dscnto >= 0 then
                pipe row(v_dtos_dscntos);
             end if;

        end loop;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, 'Saliendo ' || systimestamp, 1);

    end fnc_cl_descuento_x_vgncia_prdo;