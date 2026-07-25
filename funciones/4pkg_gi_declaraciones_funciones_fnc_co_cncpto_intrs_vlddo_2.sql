function fnc_co_cncpto_intrs_vlddo_2(   p_cdgo_clnte                   number,
                                            p_id_dclrcion_vgncia_frmlrio	number,
                                            p_id_cncpto				        number,
                                            p_vlor_cncpto                   number,
                                            p_dclrcion_uso                  varchar2 default 'DCO',
                                            p_id_dclrcion			        number default null,
                                            p_id_dclrcion_antrior			number default null,
                                            p_fcha_vncmnto                  varchar2,
                                            p_vlor_ttal						number default null)
    return number;
	
 function fnc_co_cncpto_intrs_vlddo_2(   p_cdgo_clnte                   number,
                                            p_id_dclrcion_vgncia_frmlrio	number,
                                            p_id_cncpto				        number,
                                            p_vlor_cncpto                   number,
                                            p_dclrcion_uso                  varchar2 default 'DCO',
                                            p_id_dclrcion			        number default null,
                                            p_id_dclrcion_antrior			number default null,
                                            p_fcha_vncmnto                  varchar2,
                                            p_vlor_ttal						number default null)
        
          return number as
            
            v_nmbre_up					    varchar2(100)		:= 'pkg_gi_declaraciones_funciones.fnc_co_cncpto_intrs_vlddo_2';
            v_id_frmlrio_rgion_atrbto	    number;
            v_vlr_total_anterior			number := 0;
            v_fla                           number;
            v_id_cncpto                     number;
            v_gnra_intres_mra               varchar2(1);
            v_id_impsto                     number;
            v_id_impsto_sbmpsto             number;
            v_vgncia                        number;
            v_id_prdo                       number;
            v_fcha_fnal                     timestamp;
            v_nl                            number;
            v_vlor_intres                   number := 0;
           
            v_fcha_prsntcion_inicial	    timestamp;
            v_indcdor_dlneacion             varchar2(1);
            v_vlor_ttal_crccion             number := 0; --Nuevo 14/11/2024 Luis ariza
            v_vlor_rcdo                     number := 0;
            v_id_dclrcion_anterior          number := 0;
            v_vlor_ttal_interes_anterior    number := 0;
            v_vlor_interes_anterior         number := 0;
            
            v_id_sjto_tpo                   varchar2(10);
            v_idntfccion                    varchar2(50);
            v_fcha_prsntcion_pryctda        varchar2(100);
            o_cdgo_rspsta                   number;
            o_mnsje_rspsta                  varchar2(4000);
        begin
            v_nl := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte, null, v_nmbre_up);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_id_dclrcion_vgncia_frmlrio' || p_id_dclrcion_vgncia_frmlrio,1);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_id_cncpto' || p_id_cncpto,1);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_vlor_cncpto' || p_vlor_cncpto,1);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_dclrcion_uso' || p_dclrcion_uso,1);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_id_dclrcion_antrior' || p_id_dclrcion_antrior,1);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_fcha_vncmnto' || p_fcha_vncmnto,1);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_vlor_ttal' || p_vlor_ttal,1);
             
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de entrar' || p_vlor_ttal,1);

            if(p_dclrcion_uso is null or p_fcha_vncmnto is null) then
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_dclrcion_uso is null or p_fcha_vncmnto is null',1);
    
                return 0;
            end if;
             
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de consultar IDT' || p_vlor_ttal,1);

             pkg_gi_declaraciones.prc_co_homologacion(p_cdgo_clnte    => p_cdgo_clnte,
                                               p_cdgo_hmlgcion => 'PRD',
                                               p_cdgo_prpdad   => 'IDT',
                                               p_id_dclrcion   => p_id_dclrcion,
                                               o_vlor          => v_idntfccion,
                                               o_cdgo_rspsta   => o_cdgo_rspsta,
                                               o_mnsje_rspsta  => o_mnsje_rspsta);
                                               
            if (o_cdgo_rspsta <> 0) then
                o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := 'Error al consultar la identificación' || o_cdgo_rspsta ;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, o_mnsje_rspsta,1);

                return v_vlor_intres;
            end if;               
            
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de consultar TST' || p_vlor_ttal,1);

            pkg_gi_declaraciones.prc_co_homologacion(p_cdgo_clnte    => p_cdgo_clnte,
                                               p_cdgo_hmlgcion => 'PRD',
                                               p_cdgo_prpdad   => 'TST',
                                               p_id_dclrcion   => p_id_dclrcion,
                                               o_vlor          => v_id_sjto_tpo,
                                               o_cdgo_rspsta   => o_cdgo_rspsta,
                                               o_mnsje_rspsta  => o_mnsje_rspsta);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de consultar TST' || v_id_sjto_tpo,1);

            if (o_cdgo_rspsta <> 0) then
                o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := 'Error al consultar el sujeto tipo ' || o_cdgo_rspsta ;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, o_mnsje_rspsta,1);
                return v_vlor_intres;
            end if;      
            
             pkg_gi_declaraciones.prc_co_homologacion(p_cdgo_clnte    => p_cdgo_clnte,
                                               p_cdgo_hmlgcion => 'PRD',
                                               p_cdgo_prpdad   => 'FPY',
                                               p_id_dclrcion   => p_id_dclrcion,
                                               o_vlor          => v_fcha_prsntcion_pryctda,
                                               o_cdgo_rspsta   => o_cdgo_rspsta,
                                               o_mnsje_rspsta  => o_mnsje_rspsta);
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de consultar FPY' || v_fcha_prsntcion_pryctda,1);

            if (o_cdgo_rspsta <> 0) then
                o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := 'Error al consultar la fecha de presentación ' || o_cdgo_rspsta ;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, o_mnsje_rspsta,1);

                return v_vlor_intres;
            end if;                                 
                
            --Se consultan los datos necesarios para calcular la sancion
            select      c.id_impsto,
                        c.id_impsto_sbmpsto,
                        b.vgncia,
                        b.id_prdo,
                        a.indcdor_dlneacion
            into        v_id_impsto,
                        v_id_impsto_sbmpsto,
                        v_vgncia,
                        v_id_prdo,
                        v_indcdor_dlneacion
            from        gi_d_dclrcnes_vgncias_frmlr a
            inner join  gi_d_dclrcnes_tpos_vgncias  b   on  b.id_dclrcion_tpo_vgncia    =   a.id_dclrcion_tpo_vgncia
            inner join  gi_d_declaraciones_tipo     c   on  c.id_dclrcn_tpo             =   b.id_dclrcn_tpo
            where       a.id_dclrcion_vgncia_frmlrio    =   p_id_dclrcion_vgncia_frmlrio;
    
            
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Consulta tipo de fecha de vencimiento' ,1);
             begin
                  --Se identifica el concepto
                select b.id_cncpto, b.gnra_intres_mra
                into v_id_cncpto, v_gnra_intres_mra
                from df_i_impuestos_acto_concepto b
                where b.id_cncpto = p_id_cncpto
                and b.vgncia = v_vgncia
                and b.id_prdo = v_id_prdo;
            exception
                when too_many_rows then
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Se encontró más de un registro para el concepto id ' || p_id_cncpto,1);
                when   others  then
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Error al consultar concepto id ' || p_id_cncpto,1);
            end;
                
          
    
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de consultar SANCION' || p_vlor_ttal,1);

            if (v_gnra_intres_mra = 'N') then
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_gnra_intres_mra = N' ,1);
                
                return v_vlor_intres;
    
            end if;
            --Se consulta la fecha limite de declaracion
            if (v_indcdor_dlneacion = 'N') then
                    select  TO_CHAR(pkg_gi_declaraciones.fnc_co_fcha_lmte_dclrcion(p_id_dclrcion_vgncia_frmlrio	=>  p_id_dclrcion_vgncia_frmlrio,
                                                                   p_idntfccion					=>  v_idntfccion,
                                                                   p_id_sjto_tpo				=>	to_number(v_id_sjto_tpo) ),'DD/MM/YYYY')
                    into    v_fcha_fnal
                    from    dual;
                
            else       
                 v_fcha_fnal :=   p_fcha_vncmnto;
            end if;
            
    
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_fcha_fnal => '||v_fcha_fnal ,1);
    
            
            if (p_dclrcion_uso = 'DCO') then
            --se calcula el valor total de la declaracion inicial
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_dclrcion_uso = DCO' ,1);
                        
                         --se calcula la fecha de la presentación de la declaracion inicial
                       
                        begin
                            select a.fcha_prsntcion,
                                   a.id_dclrcion
                            into v_fcha_prsntcion_inicial,
                                 v_id_dclrcion_anterior                        
                            from gi_g_declaraciones a
                            where a.id_dclrcion = p_id_dclrcion_antrior;
                        
                        exception
                            when no_data_found then
                                 return v_vlor_intres;
                            when too_many_rows then 
                                return v_vlor_intres;
                        end;
                        
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_id_dclrcion_anterior => '||v_id_dclrcion_anterior,1);
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_id_cncpto => '||v_id_cncpto,1);
    
                    begin
                            for c_pgos in (
                                     WITH Correcciones (id_dclrcion, id_dclrcion_crrccion,id_rcdo,vlor_pago,fcha_vncmnto) AS (
                                        SELECT id_dclrcion,
                                               id_dclrcion_crrccion,
                                               id_rcdo,
                                               vlor_pago,
                                               (case
                                                 when trunc(fcha_prsntcion) >
                                                      trunc(fcha_prsntcion_pryctda) then
                                                  trunc(fcha_prsntcion)
                                                 else
                                                  trunc(fcha_prsntcion_pryctda)
                                                end) fcha_vncmnto
                                        FROM gi_g_declaraciones
                                        WHERE id_dclrcion = v_id_dclrcion_anterior  -- El ID de la declaración que quieres buscar
                                        
                                        UNION ALL
                                        
                                        SELECT d.id_dclrcion, 
                                               d.id_dclrcion_crrccion,   
                                               d.id_rcdo,
                                               d.vlor_pago,
                                               (case
                                                 when trunc(fcha_prsntcion) >
                                                      trunc(fcha_prsntcion_pryctda) then
                                                  trunc(fcha_prsntcion)
                                                 else
                                                  trunc(fcha_prsntcion_pryctda)
                                                end) fcha_vncmnto
                                        FROM gi_g_declaraciones d
                                        INNER JOIN Correcciones c
                                        ON d.id_dclrcion = c.id_dclrcion_crrccion
                                       -- and d.cdgo_dclrcion_estdo in ( 'APL', 'RLA')
                                    )
                                    SELECT * 
                                    FROM Correcciones
                                    order by id_dclrcion
                                ) loop
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro al for de pagos=> ',1);
    
                                select  sum(nvl(vlor_hber,0)),
                                        sum(decode (cdgo_mvmnto_tpo, 'PI',nvl(vlor_hber,0), 0))
                                into    v_vlor_rcdo,
                                        v_vlor_interes_anterior
                                from    v_gf_g_movimientos_detalle  a
                                join    df_i_conceptos              b on a.id_cncpto = b.id_cncpto and b.sncion = 'N'
                                where   id_orgen = c_pgos.id_dclrcion 
                                and     b.id_cncpto = v_id_cncpto
                                and     cdgo_mvmnto_orgn_dtlle = 'RE'
                                and     cdgo_mvmnto_tpo in ('PC'/*,'PI','DI'*/); 
                                
                                v_vlor_ttal_interes_anterior := v_vlor_ttal_interes_anterior + v_vlor_interes_anterior;
                                
                               pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'for de pagos v_vlor_rcdo => '||v_vlor_rcdo,1);
                               pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'for de pagos v_vlor_interes_anterior => '||v_vlor_interes_anterior,1);
                 
                                v_vlr_total_anterior := v_vlr_total_anterior + nvl(v_vlor_rcdo,0) ; 
                                           
                            end loop; -- FIN cursor c_pgos
                    exception
                        when no_data_found then
                            return v_vlor_intres;
                            --null;
                        when too_many_rows then 
                         return v_vlor_intres;
                            --null;
                    end;
                        --
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_vlr_total_anterior => '||v_vlr_total_anterior,1);
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_fcha_prsntcion_pryctda => '||v_fcha_prsntcion_pryctda,1);
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_fcha_fnal => '||v_fcha_fnal,1);
                       
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, '1. Antes de entrar al if p_vlor_ttal <=v_vlr_total_anterior' ,1);
    
                        --Se calcula el valor de los interes en base a las condiciones del cliente		
                        --1.
                        if( (p_vlor_ttal <= v_vlr_total_anterior or p_vlor_ttal >= v_vlr_total_anterior) and v_fcha_prsntcion_pryctda < v_fcha_fnal) then
                            
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en el if que retorna 0',1);
    
                            return v_vlor_intres;
                            
                        end if;
                        
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, '--2.Cuando la declaración inicial' ,1);

                        --2.Cuando la declaración inicial se presenta dentro del plazo y la declaración de corrección se presenta fuera del plazo.
                        if(v_fcha_prsntcion_inicial <= v_fcha_fnal and v_fcha_prsntcion_pryctda > v_fcha_fnal ) then
                            
                         pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en el if que retorna calculo interes',1);
    
                            --¿Qué sucede si el nuevo valor a pagar es mayor?
                            --En este caso, cuando es mayor valor a pagar, 
                            --SI se genera intereses de mora sobre ese mayor valor,
                           if(p_vlor_ttal > v_vlr_total_anterior) then
                            
                           
                                
                                select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => p_cdgo_clnte,
                                                                                   p_id_impsto            => v_id_impsto,
                                                                                   p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                                   p_vgncia               => v_vgncia,
                                                                                   p_id_prdo              => v_id_prdo,
                                                                                   p_id_cncpto            => v_id_cncpto,
                                                                                   p_vlor_cptal           => p_vlor_cncpto,
                                                                                   p_indcdor_clclo        => 'CLD',
                                                                                   p_cdgo_mvmnto_orgn     => 'DL',
                                                                                   --p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                                   p_fcha_pryccion        => to_timestamp(p_fcha_vncmnto, 'dd/mm/yyyy'))
                                                                                   into    v_vlor_intres
                                                                                   from    dual;
                
                                return v_vlor_intres;
                                
                            
                           end if;
                            
                            if(p_vlor_ttal <= v_vlr_total_anterior) then			
                                
                                return v_vlor_intres;
                                
                            end if;
                        
                        end if;
                        
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'SALIO --2.Cuando la declaración inicial' ,1);

                        
    
                        if(v_fcha_prsntcion_inicial > v_fcha_fnal and v_fcha_prsntcion_pryctda > v_fcha_fnal and v_fcha_prsntcion_pryctda = v_fcha_prsntcion_inicial) then
                                 
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 5' ,1);
 
                                 if(p_vlor_ttal = (v_vlr_total_anterior - v_vlor_ttal_interes_anterior)) then
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 6' ,1);

                                        v_vlor_intres := 0;
                                        return v_vlor_intres;                          
                                 end if;
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 7' ,1);

                                 if(p_vlor_ttal > v_vlr_total_anterior) then
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 8' ,1);

                                        select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => p_cdgo_clnte,
                                                                                   p_id_impsto            => v_id_impsto,
                                                                                   p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                                   p_vgncia               => v_vgncia,
                                                                                   p_id_prdo              => v_id_prdo,
                                                                                   p_id_cncpto            => v_id_cncpto,
                                                                                   p_vlor_cptal           => p_vlor_cncpto,
                                                                                   p_indcdor_clclo        => 'PRY',
                                                                                  -- p_cdgo_mvmnto_orgn     => 'DL',
                                                                                   p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                                   p_fcha_pryccion        => to_timestamp(v_fcha_prsntcion_pryctda, 'dd/mm/yyyy'))
                                                                                   into    v_vlor_intres
                                                                                   from    dual;
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 9' ,1);


                                    
                                    
                                        return v_vlor_intres; 
                                        

                                 end if;
                                          pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 10' ,1);
                              
                        end if;
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro 11' ,1);
                        
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de fcha proyección mayor a inicial',1);
    
                        /*if(v_fcha_prsntcion_inicial > v_fcha_fnal and p_fcha_pryccion > v_fcha_fnal and p_fcha_pryccion > v_fcha_prsntcion_inicial) then
                         pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro de fcha proyección mayor a inicial',1);
    
                             /*
                                Recordemos que  p_vlor_ttal y v_vlr_total_anterior 
                                contienen ambas el capital  más la suma del interes                         
                             */
                             /*
                                 if(p_vlor_ttal = (v_vlr_total_anterior - v_vlor_ttal_interes_anterior)) then
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro de fcha proyección mayor a inicial igual valor',1);
    
                                        select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => p_cdgo_clnte,
                                                                                   p_id_impsto            => v_id_impsto,
                                                                                   p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                                   p_vgncia               => v_vgncia,
                                                                                   p_id_prdo              => v_id_prdo,
                                                                                   p_id_cncpto            => v_id_cncpto,
                                                                                   p_vlor_cptal           => p_vlor_ttal,
                                                                                   p_indcdor_clclo        => 'PRY',
                                                                                   p_fcha_incio_vncmnto   => v_fcha_prsntcion_inicial,
                                                                                   p_fcha_pryccion        => to_timestamp(p_fcha_pryccion, 'dd/mm/yyyy'))
                                        into    v_vlor_intres
                                        from    dual;
                                
                                        return v_vlor_intres;                          
                                 end if;
                                
                                 if(p_vlor_ttal = v_vlr_total_anterior) then
                                        v_vlor_intres := 0;
                                        return v_vlor_intres;                          
                                 end if;
                        end if;
                        */
                        --3.Cuando la declaración inicial se presenta fuera del plazo y la declaración de corrección se presenta fuera del plazo.
                        if(v_fcha_prsntcion_inicial > v_fcha_fnal and v_fcha_prsntcion_pryctda > v_fcha_fnal ) then
                            
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Cuando la declaración inicial se presenta fuera del plazo',1);
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_vlr_total_anterior => '||v_vlr_total_anterior,1);
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_vlor_ttal => '||p_vlor_ttal,1);
    
                            if(p_vlor_ttal > v_vlr_total_anterior) then
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en if(p_vlor_ttal > v_vlr_total_anterior) then',1);
    
                             
                                select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => p_cdgo_clnte,
                                                                                   p_id_impsto            => v_id_impsto,
                                                                                   p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                                   p_vgncia               => v_vgncia,
                                                                                   p_id_prdo              => v_id_prdo,
                                                                                   p_id_cncpto            => v_id_cncpto,
                                                                                   p_vlor_cptal           => p_vlor_cncpto,
                                                                                   p_indcdor_clclo        => 'CLD',
                                                                                   p_cdgo_mvmnto_orgn     => 'DL',
                                                                                   --p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                                   p_fcha_pryccion        => to_timestamp(p_fcha_vncmnto, 'dd/mm/yyyy'))
                                                                                   into    v_vlor_intres
                                                                                   from    dual;
                                
                                return v_vlor_intres;
                            
                            end if;
                            
                            if(p_vlor_ttal <= v_vlr_total_anterior) then
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en if(p_vlor_ttal > v_vlr_total_anterior) then',1);
    
                             
                               select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => p_cdgo_clnte,
                                                                                   p_id_impsto            => v_id_impsto,
                                                                                   p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                                   p_vgncia               => v_vgncia,
                                                                                   p_id_prdo              => v_id_prdo,
                                                                                   p_id_cncpto            => v_id_cncpto,
                                                                                   p_vlor_cptal           => p_vlor_cncpto,
                                                                                   p_indcdor_clclo        => 'CLD',
                                                                                   p_cdgo_mvmnto_orgn     => 'DL',
                                                                                   --p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                                   p_fcha_pryccion        => to_timestamp(p_fcha_vncmnto, 'dd/mm/yyyy'))
                                                                                   into    v_vlor_intres
                                                                                   from    dual;
                                
                                
                                v_vlor_ttal_crccion := p_vlor_ttal + v_vlor_intres;
                                
                                if ( v_vlor_ttal_crccion > v_vlr_total_anterior ) then
                                        return v_vlor_intres;
                                end if;
                                
                            end if;
                            
                            
                            if(p_vlor_ttal <= v_vlr_total_anterior)then
                               v_vlor_intres := 0;
                               return v_vlor_intres;	
                            end if;
                        
                        end if;
                        
                        
                end if;
                
                    
               return v_vlor_intres;
    
     exception
         when others then
             return v_vlor_intres;
                
    end fnc_co_cncpto_intrs_vlddo_2;
