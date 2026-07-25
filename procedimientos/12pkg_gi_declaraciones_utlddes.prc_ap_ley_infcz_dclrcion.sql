	/*
        * @Descripción  : Aplicación de Ley Ineficaz a las Declaraciones vencidas sin pagos o pagos parciales
        * @Creación     : 20/02/2025
        * @Modificación : 20/02/2025  - Brayan Villegas
    */ 

    procedure prc_ap_ley_infcz_dclrcion;
/
	/*
        * @Descripción  : Aplicación de Ley Ineficaz a las Declaraciones vencidas sin pagos o pagos parciales
        * @Creación     : 20/02/2025
        * @Modificación : 20/02/2025  - Brayan Villegas
    */ 

    procedure prc_ap_ley_infcz_dclrcion
    as 
        v_nmbre_up              varchar2(100)   :=  'pkg_gi_declaraciones_utlddes.prc_ap_ley_infcz_dclrcion';
        v_nvel                  number;
        v_vlor                  clob;
        v_id_sjto_tpo           number;
        v_idntfccion            number;
        v_fcha_lmte_dclrcion    timestamp;
        v_indcdor_extmprneo     varchar2(1);
        v_vlor_mnmo             number;
        v_undad_drcion_mnmo     varchar2(3);
        v_drcion_mnmo           number;
        v_dia_tpo_mnmo          varchar2(1);
        v_vlor_mxmo             number;
        v_undad_drcion_mxmo     varchar2(3);
        v_drcion_mxmo           number;
        v_dia_tpo_mxmo          varchar2(1);
        v_fcha_fnal_mnmo        timestamp;
        v_fcha_fnal_mxmo        timestamp;
        o_cdgo_rspsta           number;
        o_mnsje_rspsta          clob;
        v_count                 number  :=  1;
    begin
        o_cdgo_rspsta   :=  0;
        o_mnsje_rspsta  :=  'OK';
        --Cursosr que recorre y trae las declaraciones que tienen cartera pendiente por pagar
        for c_crtera_dclrcns in(select a.id_dclrcion, a.cdgo_clnte, a.id_dclrcion_vgncia_frmlrio, a.fcha_prsntcion_pryctda, a.vlor_ttal
                                from gi_g_declaraciones             a
                                join gi_d_dclrcnes_vgncias_frmlr    b   on b.id_dclrcion_vgncia_frmlrio = a.id_dclrcion_vgncia_frmlrio
                                join gi_d_dclrcnes_tpos_vgncias     c   on c.id_dclrcion_tpo_vgncia     = b.id_dclrcion_tpo_vgncia
                                join gi_d_declaraciones_tipo        d   on d.id_dclrcn_tpo              = c.id_dclrcn_tpo
                                                                       and d.actvo_infcaz               = 'S'
                                join v_gf_g_cartera_x_vigencia      e   on e.cdgo_clnte                 = a.cdgo_clnte 
                                                                       and e.id_sjto_impsto             = a.id_sjto_impsto
                                                                       and e.id_orgen                   = a.id_dclrcion
                                                                       and e.cdgo_mvmnto_orgn           = 'DL'
                                                                       and e.cdgo_mvnt_fncro_estdo     != 'CN'
                                                                       and e.vlor_sldo_cptal            > 0
                                where a.cdgo_dclrcion_estdo in ('APL', 'PRS')
                                )loop
            v_nvel := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up );
            
            o_mnsje_rspsta := 'Declaración No. '||c_crtera_dclrcns.id_dclrcion;
            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
            
            --Busca la Homologación del Tipo de Sujeto
            pkg_gi_declaraciones.prc_co_homologacion  ( p_cdgo_clnte    => c_crtera_dclrcns.cdgo_clnte
                                                      , p_cdgo_hmlgcion => 'PRD'
                                                      , p_cdgo_prpdad   => 'TST'
                                                      , p_id_dclrcion   => c_crtera_dclrcns.id_dclrcion
                                                      , o_vlor          => v_vlor
                                                      , o_cdgo_rspsta   => o_cdgo_rspsta
                                                      , o_mnsje_rspsta  => o_mnsje_rspsta ); 
            v_id_sjto_tpo   :=  to_number(v_vlor);
            --Verifica si Hubo Error
            if( o_cdgo_rspsta <> 0 ) then 
                o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible encontrar la homologación del tipo de sujeto.';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
              continue;
            end if;
        
            --Busca la Homologación de Identificación
            pkg_gi_declaraciones.prc_co_homologacion  ( p_cdgo_clnte    => c_crtera_dclrcns.cdgo_clnte
                                                      , p_cdgo_hmlgcion => 'PRD'
                                                      , p_cdgo_prpdad   => 'IDT'
                                                      , p_id_dclrcion   => c_crtera_dclrcns.id_dclrcion
                                                      , o_vlor          => v_vlor
                                                      , o_cdgo_rspsta   => o_cdgo_rspsta
                                                      , o_mnsje_rspsta  => o_mnsje_rspsta ); 
            v_idntfccion   :=  to_number(v_vlor);
            
            --Verifica si Hubo Error
            if( o_cdgo_rspsta <> 0 ) then 
                o_cdgo_rspsta  := 2;
                o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible encontrar la homologación de la identificación.';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
              continue;
            end if;
            
            o_mnsje_rspsta := 'id_dclrcion_vgncia_frmlrio: '||c_crtera_dclrcns.id_dclrcion_vgncia_frmlrio||' , v_idntfccion: '||v_idntfccion||' , v_id_sjto_tpo: '||v_id_sjto_tpo||' , fcha_prsntcion_pryctda: '||c_crtera_dclrcns.fcha_prsntcion_pryctda;
            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
             
            --Fecha limite de presentación de la declaración.
            begin
                select pkg_gi_declaraciones.fnc_co_fcha_lmte_dclrcion(  p_id_dclrcion_vgncia_frmlrio  => c_crtera_dclrcns.id_dclrcion_vgncia_frmlrio,
                                                                        p_idntfccion	              => v_idntfccion,
                                                                        p_id_sjto_tpo	              => v_id_sjto_tpo
                                                                      ) as fcha_lmte_dclrcion
                into v_fcha_lmte_dclrcion
                from dual;
                o_mnsje_rspsta := 'v_fcha_lmte_dclrcion: '||v_fcha_lmte_dclrcion;
                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
               
            exception
                when others then
                    o_cdgo_rspsta  := 3;
                    o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible encontrar la fecha limite de presentación.';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    continue;
            end;
            
            --Indicador que valida si la declaración se presento de manera extemporanea o no.
            begin
                select pkg_gi_declaraciones_funciones.fnc_vl_fecha_limite(  p_cdgo_clnte                  => c_crtera_dclrcns.cdgo_clnte,
                                                                            p_id_dclrcion_vgncia_frmlrio  => c_crtera_dclrcns.id_dclrcion_vgncia_frmlrio,
                                                                            p_idntfccion	              => v_idntfccion,
                                                                            p_fcha_prsntcion              => to_char(c_crtera_dclrcns.fcha_prsntcion_pryctda, 'dd/mm/yyyy'),
                                                                            p_id_sjto_tpo	              => v_id_sjto_tpo
                                                                         ) as indcdor_extmprneo
                into v_indcdor_extmprneo
                from dual;
                o_mnsje_rspsta := 'v_indcdor_extmprneo: '||v_indcdor_extmprneo;
                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
               
            exception
                when others then
                    o_cdgo_rspsta  := 4;
                    o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible identificar si fue extemporaneo.';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    continue;
            end;            
            
            --Parametrica de Ley Ineficaz antes del vencimiento
            begin
                select  (d.vlor * c.vlor_mnmo) vlor_mnmo,
                        c.undad_drcion_mnmo,
                        c.drcion_mnmo,
                        c.dia_tpo_mnmo,
                        (e.vlor * c.vlor_mxmo) vlor_mxmo,
                        c.undad_drcion_mxmo,
                        c.drcion_mxmo,
                        c.dia_tpo_mxmo
                into    v_vlor_mnmo,
                        v_undad_drcion_mnmo,
                        v_drcion_mnmo,
                        v_dia_tpo_mnmo,
                        v_vlor_mxmo,
                        v_undad_drcion_mxmo,
                        v_drcion_mxmo,
                        v_dia_tpo_mxmo
                from gi_d_dclrcnes_vgncias_frmlr    a
                join gi_d_dclrcnes_tpos_vgncias     b   on b.id_dclrcion_tpo_vgncia = a.id_dclrcion_tpo_vgncia
                join gi_d_declaraciones_tipo        c   on c.id_dclrcn_tpo = b.id_dclrcn_tpo
                join df_s_indicadores_economico     d   on d.cdgo_indcdor_tpo = c.cdgo_indcdor_tpo_mnmo
                                                        and systimestamp between d.fcha_dsde and d.fcha_hsta
                join df_s_indicadores_economico     e   on e.cdgo_indcdor_tpo = c.cdgo_indcdor_tpo_mxmo
                                                        and systimestamp between e.fcha_dsde and e.fcha_hsta  
                where a.id_dclrcion_vgncia_frmlrio = c_crtera_dclrcns.id_dclrcion_vgncia_frmlrio;
            exception
                when others then
                    o_cdgo_rspsta  := 5;
                    o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible hallar la parametrización del Tipo de Declaración.';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    continue;
            end;
            
            if v_indcdor_extmprneo = 'S' then
                begin 
                    update gi_g_declaraciones a
                    set a.cdgo_dclrcion_estdo = 'INE'
                    where a.id_dclrcion = c_crtera_dclrcns.id_dclrcion;
                    
                    o_mnsje_rspsta := v_count||'° Declaración actualizada.';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    v_count := v_count+1;        
                    o_mnsje_rspsta := 'update 1 Actualizó el estado de la declaracion  No.[' || c_crtera_dclrcns.id_dclrcion || ']';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
            
                exception
                    when others then
                        o_cdgo_rspsta  := 6;
                        o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible actualizar su estado a Ineficaz.';
                        pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                        continue;
                end;
            elsif v_indcdor_extmprneo = 'N' then
            
                o_mnsje_rspsta := 'Dentro de la fecha vlor_ttal: '||c_crtera_dclrcns.vlor_ttal||' ,  v_vlor_mxmo: '||v_vlor_mxmo||' ,  v_vlor_mnmo: '||v_vlor_mnmo;
                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                
                if c_crtera_dclrcns.vlor_ttal >= v_vlor_mxmo then
                    o_mnsje_rspsta := '1 condicion v_undad_drcion_mxmo: '||v_undad_drcion_mxmo||' ,  v_drcion_mxmo: '||v_drcion_mxmo||' ,  v_dia_tpo_mxmo: '||v_dia_tpo_mxmo;
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    
                    begin
                        select pk_util_calendario.fnc_cl_fecha_final(   p_cdgo_clnte    => c_crtera_dclrcns.cdgo_clnte,
                                                                        p_fecha_inicial => v_fcha_lmte_dclrcion,--'20/12/2024',--
                                                                        p_undad_drcion  => v_undad_drcion_mxmo,
                                                                        p_drcion        => v_drcion_mxmo,
                                                                        p_dia_tpo       => v_dia_tpo_mxmo)
                        into v_fcha_fnal_mxmo
                        from dual;
                    exception
                        when others then
                            o_cdgo_rspsta  := 7;
                            o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible calcular su fecha de vencimiento.';
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                            continue;
                    end;
                    o_mnsje_rspsta := '1 condicion v_fcha_fnal_mxmo: '||v_fcha_fnal_mxmo;
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                                                                                       
                    if v_fcha_fnal_mxmo < systimestamp then
                        begin
                            update gi_g_declaraciones a
                            set a.cdgo_dclrcion_estdo = 'INE'
                            where a.id_dclrcion = c_crtera_dclrcns.id_dclrcion;
                            
                            o_mnsje_rspsta := v_count||'° Declaración actualizada.';
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                            v_count := v_count+1;        
                            o_mnsje_rspsta := 'update 2 Actualizó el estado de la declaracion  No.[' || c_crtera_dclrcns.id_dclrcion || ']';
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    
                        exception
                            when others then
                                o_cdgo_rspsta  := 8;
                                o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible actualizar su estado a Ineficaz.';
                                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                                continue;
                        end;
                        
                    else
                        continue;
                    end if;
                    
                elsif c_crtera_dclrcns.vlor_ttal < v_vlor_mnmo then
                    o_mnsje_rspsta := '2 condicion v_undad_drcion_mnmo: '||v_undad_drcion_mnmo||' ,  v_drcion_mnmo: '||v_drcion_mnmo||' ,  v_dia_tpo_mnmo: '||v_dia_tpo_mnmo;
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    
                    begin
                        select pk_util_calendario.fnc_cl_fecha_final(   p_cdgo_clnte    => c_crtera_dclrcns.cdgo_clnte,
                                                                        p_fecha_inicial => v_fcha_lmte_dclrcion,--'20/02/2024',--
                                                                        p_undad_drcion  => v_undad_drcion_mnmo,
                                                                        p_drcion        => v_drcion_mnmo,
                                                                        p_dia_tpo       => v_dia_tpo_mnmo)
                        into v_fcha_fnal_mnmo
                        from dual;
                    exception
                        when others then
                            o_cdgo_rspsta  := 9;
                            o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible calcular su fecha de vencimiento.';
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                            continue;
                    end;
                    o_mnsje_rspsta := '2 condicion v_fcha_fnal_mnmo: '||v_fcha_fnal_mnmo;
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                                                                                        
                    if v_fcha_fnal_mnmo < systimestamp then
                        begin
                            update gi_g_declaraciones a
                            set a.cdgo_dclrcion_estdo = 'INE'
                            where a.id_dclrcion = c_crtera_dclrcns.id_dclrcion;
                            
                            o_mnsje_rspsta := v_count||'° Declaración actualizada.';
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                            v_count := v_count+1;        
                            o_mnsje_rspsta := 'update 3 Actualizó el estado de la declaracion  No.[' || c_crtera_dclrcns.id_dclrcion || ']';
                            pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                    
                        exception
                            when others then
                                o_cdgo_rspsta  := 10;
                                o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración No.[' || c_crtera_dclrcns.id_dclrcion || '], no fue posible actualizar su estado a Ineficaz.';
                                pkg_sg_log.prc_rg_log(p_cdgo_clnte => c_crtera_dclrcns.cdgo_clnte, p_id_impsto => null, p_nmbre_up => v_nmbre_up, p_nvel_log => v_nvel, p_txto_log => o_mnsje_rspsta, p_nvel_txto => 6);
                                continue;
                        end;
                    else
                        continue;
                    end if;
                else
                    continue;
                end if;
            end if;
        end loop;
    end prc_ap_ley_infcz_dclrcion;
    