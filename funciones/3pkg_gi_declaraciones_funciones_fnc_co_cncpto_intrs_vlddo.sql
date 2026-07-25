function fnc_co_cncpto_intrs_vlddo(
									p_id_dclrcion_vgncia_frmlrio	number	,
									p_item_acto_cncpto				varchar2	default null,
                                    p_item                          varchar2  	default null,--Parametro que recibe el nombre del atributo creado en la pagina DECLARACIÓN VERSIÓN 2
									p_vlor_acto_cncpto              number,
									p_dclrcion_uso                  varchar2 	default null,
									p_id_dclrcion_antrior			number 		default null,
									p_idntfccion                    varchar2,
									p_id_sjto_tpo					number 		default null,
									p_fcha_pryccion                 varchar2,
                                    p_fcha_expdcion                 varchar2 	default null, --NUEVO CAMPO PARA CALCULAR INTERES DE DELINEACIÓN  Luis Ariza
                                    p_vlor_ttal                     number 		default null)
	return number;
	
 function fnc_co_cncpto_intrs_vlddo(
									p_id_dclrcion_vgncia_frmlrio	number,
									p_item_acto_cncpto				varchar2 default null,
                                    p_item                          varchar2  default null,--Parametro que recibe el nombre del atributo creado en la pagina DECLARACIÓN VERSIÓN 2
									p_vlor_acto_cncpto              number,
									p_dclrcion_uso                  varchar2 default null,
									p_id_dclrcion_antrior			number default null,
									p_idntfccion                    varchar2,
									p_id_sjto_tpo					number default null,
									p_fcha_pryccion                 varchar2,
                                    p_fcha_expdcion                 varchar2 default null, --NUEVO CAMPO PARA CALCULAR INTERES DE DEL
									p_vlor_ttal						number default null)
	
									
		return number as
		
        
        
        v_nmbre_up					    varchar2(100)		:= 'pkg_gi_declaraciones_funciones.fnc_co_cncpto_intrs_vlddo';
        v_id_frmlrio_rgion_atrbto	    number;
		v_vlr_total_anterior			number := 0;
		v_fla                           number;
		v_id_cncpto                     number;
		v_gnra_intres_mra               varchar2(1);
		v_cdgo_clnte                    number;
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
        
        
	begin
        begin
            select a.cdgo_clnte
            into v_cdgo_clnte
            from df_s_clientes a
            where a.actvo = 'S';
        exception
            when others then
                null;
        end;
        v_nl := pkg_sg_log.fnc_ca_nivel_log( v_cdgo_clnte, null, v_nmbre_up);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_id_dclrcion_vgncia_frmlrio' || p_id_dclrcion_vgncia_frmlrio,1);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_item_acto_cncpto' || p_item_acto_cncpto,1);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_vlor_acto_cncpto' || p_vlor_acto_cncpto,1);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_idntfccion' || p_idntfccion,1);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_id_sjto_tpo' || p_id_sjto_tpo,1);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_fcha_pryccion' || p_fcha_pryccion,1);
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_dclrcion_uso' || p_dclrcion_uso,1);

        /*p_id_dclrcion_vgncia_frmlrio	:=9941;
        p_item_acto_cncpto				:='RGN1042ATR5128FLAX';
        p_vlor_acto_cncpto              :=500000;
        p_dclrcion_uso                  :='DCO';
        p_id_dclrcion_antrior		   :=773392;
        p_idntfccion                   :=860020369;
        p_id_sjto_tpo					:=345;
        p_fcha_pryccion                 :='15/04/2022';*/
        
        if(p_dclrcion_uso is null or p_fcha_pryccion is null or p_id_sjto_tpo is null) then
                pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_dclrcion_uso is null or p_fcha_pryccion is null or p_id_sjto_tpo is null',1);

            return 0;
        end if;
		--Se identifica el atributo en el item
		select  to_number(regexp_substr(regexp_substr(p_item_acto_cncpto, 'ATR[1-9][0-9]*'), '[0-9]+'))
		into    v_id_frmlrio_rgion_atrbto
		from    dual;
        
        
		--Se identifica la fila en el item
		select  nvl(to_number(regexp_substr(regexp_substr(p_item_acto_cncpto, 'FLA[1-9][0-9]*'), '[0-9]+')), 1)
		into    v_fla
		from    dual;
        
        DBMS_OUTPUT.PUT_LINE('v_fla : '||v_fla) ;
        
		--Se identifica el concepto
		 --Se identifica el concepto
    select b.id_cncpto, b.gnra_intres_mra
      into v_id_cncpto, v_gnra_intres_mra
      from df_i_impuestos_acto_concepto b
     where exists
     (select 1
              from gi_d_dclrcnes_acto_cncpto c
             where c.id_dclrcion_vgncia_frmlrio =
                   p_id_dclrcion_vgncia_frmlrio
                and 1 = case 
                        when  c.id_frmlrio_rgion_atrbto = v_id_frmlrio_rgion_atrbto then 
                                1
                        when  upper(c.id_frmlrio_rgion_item) like upper(p_item) then
                                1
                        else 
                                0
                    end 
               and 
               1 = case
                        when c.fla = v_fla  then
                            1
                        when upper(c.id_frmlrio_rgion_item) like upper(p_item) then
                                1
                    else 
                            0
                    end 

               and c.id_impsto_acto_cncpto = b.id_impsto_acto_cncpto);


		if (v_gnra_intres_mra = 'N') then
			pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_gnra_intres_mra = N' ,1);
  
			return v_vlor_intres;

		end if;

        --DBMS_OUTPUT.PUT_LINE('COMENZANDO 3') ;--retorna 0
		--Se consultan los datos necesarios para calcular la sancion
		select      c.cdgo_clnte,
					c.id_impsto,
					c.id_impsto_sbmpsto,
					b.vgncia,
					b.id_prdo,
                    a.indcdor_dlneacion
		into        v_cdgo_clnte,
					v_id_impsto,
					v_id_impsto_sbmpsto,
					v_vgncia,
					v_id_prdo,
                    v_indcdor_dlneacion
		from        gi_d_dclrcnes_vgncias_frmlr a
		inner join  gi_d_dclrcnes_tpos_vgncias  b   on  b.id_dclrcion_tpo_vgncia    =   a.id_dclrcion_tpo_vgncia
		inner join  gi_d_declaraciones_tipo     c   on  c.id_dclrcn_tpo             =   b.id_dclrcn_tpo
		where       a.id_dclrcion_vgncia_frmlrio    =   p_id_dclrcion_vgncia_frmlrio;

        
        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Cosnulta tipo de fecha de vencimiento' ,1);

		--Se consulta la fecha limite de declaracion
        DBMS_OUTPUT.PUT_LINE('v_cdgo_clnte : '||v_cdgo_clnte||'v_id_impsto : '||v_id_impsto_sbmpsto||'v_vgncia: '||v_vgncia||'v_id_prdo: '||v_id_prdo) ;
		if (v_indcdor_dlneacion = 'N') then
            select  pkg_gi_declaraciones.fnc_co_fcha_lmte_dclrcion(p_id_dclrcion_vgncia_frmlrio	=>  p_id_dclrcion_vgncia_frmlrio,
                                                           p_idntfccion					=>  p_idntfccion,
                                                           p_id_sjto_tpo				=>	p_id_sjto_tpo)
            into    v_fcha_fnal
            from    dual;
           -- DBMS_OUTPUT.PUT_LINE('v_fcha_fnal: '||v_fcha_fnal) ;
        else        
            --v_fcha_fnal :=  to_timestamp(p_fcha_expdcion, 'dd/mm/yyyy') ;
             v_fcha_fnal :=   fnc_ca_fecha_limite 	(	p_cdgo_clnte                    => v_cdgo_clnte,
                                                        p_id_dclrcion_vgncia_frmlrio	=> p_id_dclrcion_vgncia_frmlrio,
                                                        p_idntfccion					=> p_idntfccion,
                                                       -- p_fcha_prsntcion 				=> p_fcha_pryccion,
                                                        p_fcha_expdcion 				=> p_fcha_expdcion,
                                                        p_id_sjto_tpo					=> p_id_sjto_tpo) ;
              --v_fcha_fnal :=  p_fcha_expdcion ;
        end if;
        

        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_fcha_fnal => '||v_fcha_fnal ,1);

		
        if (p_dclrcion_uso = 'DCO') then
        --se calcula el valor total de la declaracion inicial
					pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_dclrcion_uso = DCO' ,1);
                    
                     --se calcula la fecha de la presentación de la declaracion inicial
                   
                    begin
                        select a.fcha_prsntcion,
                               a.id_dclrcion
                        into v_fcha_prsntcion_inicial,
                             v_id_dclrcion_anterior                        
                        from gi_g_declaraciones a
                        where a.nmro_cnsctvo = p_id_dclrcion_antrior;
                    
                    exception
                        when no_data_found then
                             return v_vlor_intres;
                        when too_many_rows then 
                            return v_vlor_intres;
                    end;
                    
                    pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_id_dclrcion_anterior => '||v_id_dclrcion_anterior,1);
                    pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_id_cncpto => '||v_id_cncpto,1);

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
                        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro al for de pagos=> ',1);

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
                            
                           pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'for de pagos v_vlor_rcdo => '||v_vlor_rcdo,1);
                           pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'for de pagos v_vlor_interes_anterior => '||v_vlor_interes_anterior,1);
             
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
                    pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_vlr_total_anterior => '||v_vlr_total_anterior,1);

                    pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, '2. Antes de entrar al if p_vlor_ttal <=v_vlr_total_anterior' ,1);

                    --Se calcula el valor de los interes en base a las condiciones del cliente		
                    --1.
                    if( (p_vlor_ttal <= v_vlr_total_anterior or p_vlor_ttal >= v_vlr_total_anterior) and p_fcha_pryccion < v_fcha_fnal) then
                        
                        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en el if que retorna 0',1);

                        return v_vlor_intres;
                        
                    end if;
                    
                    --2.Cuando la declaración inicial se presenta dentro del plazo y la declaración de corrección se presenta fuera del plazo.
                    if(v_fcha_prsntcion_inicial <= v_fcha_fnal and p_fcha_pryccion > v_fcha_fnal ) then
                        
                     pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en el if que retorna calculo interes',1);

                        --¿Qué sucede si el nuevo valor a pagar es mayor?
                        --En este caso, cuando es mayor valor a pagar, 
                        --SI se genera intereses de mora sobre ese mayor valor,
                       if(p_vlor_ttal > v_vlr_total_anterior) then
                        
                       
                            
                            select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => v_cdgo_clnte,
                                                                               p_id_impsto            => v_id_impsto,
                                                                               p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                               p_vgncia               => v_vgncia,
                                                                               p_id_prdo              => v_id_prdo,
                                                                               p_id_cncpto            => v_id_cncpto,
                                                                               p_vlor_cptal           => p_vlor_acto_cncpto,
                                                                               p_indcdor_clclo        => 'PRY',
                                                                               p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                               p_fcha_pryccion        => to_timestamp(p_fcha_pryccion, 'dd/mm/yyyy'))
                                                                               into    v_vlor_intres
                                                                               from    dual;
            
                            return v_vlor_intres;
                            
                        
                       end if;
                        
                        if(p_vlor_ttal <= v_vlr_total_anterior) then			
                            
                            return v_vlor_intres;
                            
                        end if;
                    
                    end if;
                    

                    if(v_fcha_prsntcion_inicial > v_fcha_fnal and p_fcha_pryccion > v_fcha_fnal and p_fcha_pryccion = v_fcha_prsntcion_inicial) then
                             
                             
                             if(p_vlor_ttal = (v_vlr_total_anterior - v_vlor_ttal_interes_anterior)) then
                                    v_vlor_intres := 0;
                                    return v_vlor_intres;                          
                             end if;
                             
                             if(p_vlor_ttal > v_vlr_total_anterior) then
                                    
                                    select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => v_cdgo_clnte,
                                                                               p_id_impsto            => v_id_impsto,
                                                                               p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                               p_vgncia               => v_vgncia,
                                                                               p_id_prdo              => v_id_prdo,
                                                                               p_id_cncpto            => v_id_cncpto,
                                                                               p_vlor_cptal           => p_vlor_acto_cncpto,
                                                                               p_indcdor_clclo        => 'PRY',
                                                                               p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                               p_fcha_pryccion        => to_timestamp(p_fcha_pryccion, 'dd/mm/yyyy'))
                                    into    v_vlor_intres
                                    from    dual;
                            
                                    return v_vlor_intres;                          
                             end if;
                    
                    end if;
                    
                    pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Antes de fcha proyección mayor a inicial',1);

                    /*if(v_fcha_prsntcion_inicial > v_fcha_fnal and p_fcha_pryccion > v_fcha_fnal and p_fcha_pryccion > v_fcha_prsntcion_inicial) then
                     pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro de fcha proyección mayor a inicial',1);

                         /*
                            Recordemos que  p_vlor_ttal y v_vlr_total_anterior 
                            contienen ambas el capital  más la suma del interes                         
                         */
                         /*
                             if(p_vlor_ttal = (v_vlr_total_anterior - v_vlor_ttal_interes_anterior)) then
                                pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro de fcha proyección mayor a inicial igual valor',1);

                                    select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => v_cdgo_clnte,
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
                    if(v_fcha_prsntcion_inicial > v_fcha_fnal and p_fcha_pryccion > v_fcha_fnal ) then
                        
                        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Cuando la declaración inicial se presenta fuera del plazo',1);
                        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'v_vlr_total_anterior => '||v_vlr_total_anterior,1);
                        pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'p_vlor_ttal => '||p_vlor_ttal,1);

                        if(p_vlor_ttal > v_vlr_total_anterior) then
                            pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en if(p_vlor_ttal > v_vlr_total_anterior) then',1);

                         
                            select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => v_cdgo_clnte,
                                                                               p_id_impsto            => v_id_impsto,
                                                                               p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                               p_vgncia               => v_vgncia,
                                                                               p_id_prdo              => v_id_prdo,
                                                                               p_id_cncpto            => v_id_cncpto,
                                                                               p_vlor_cptal           => p_vlor_acto_cncpto,
                                                                               p_indcdor_clclo        => 'PRY',
                                                                               p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                               p_fcha_pryccion        => to_timestamp(p_fcha_pryccion, 'dd/mm/yyyy'))
                            into    v_vlor_intres
                            from    dual;
                            
                            return v_vlor_intres;
                        
                        end if;
                        
                        if(p_vlor_ttal <= v_vlr_total_anterior) then
                            pkg_sg_log.prc_rg_log( v_cdgo_clnte, null, v_nmbre_up,  v_nl, 'Entro en if(p_vlor_ttal > v_vlr_total_anterior) then',1);

                         
                            select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => v_cdgo_clnte,
                                                                               p_id_impsto            => v_id_impsto,
                                                                               p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
                                                                               p_vgncia               => v_vgncia,
                                                                               p_id_prdo              => v_id_prdo,
                                                                               p_id_cncpto            => v_id_cncpto,
                                                                               p_vlor_cptal           => p_vlor_acto_cncpto,
                                                                               p_indcdor_clclo        => 'PRY',
                                                                               p_fcha_incio_vncmnto   => v_fcha_fnal,
                                                                               p_fcha_pryccion        => to_timestamp(p_fcha_pryccion, 'dd/mm/yyyy'))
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
            
        if(p_dclrcion_uso in ('DIN', 'RCO') )then
            
                select  pkg_gf_movimientos_financiero.fnc_cl_interes_mora (p_cdgo_clnte   => v_cdgo_clnte,
																   p_id_impsto            => v_id_impsto,
																   p_id_impsto_sbmpsto    => v_id_impsto_sbmpsto,
																   p_vgncia               => v_vgncia,
																   p_id_prdo              => v_id_prdo,
																   p_id_cncpto            => v_id_cncpto,
																   p_vlor_cptal           => p_vlor_acto_cncpto,
																   p_indcdor_clclo        => 'PRY',
																   p_fcha_incio_vncmnto   => v_fcha_fnal,
																   p_fcha_pryccion        => to_timestamp(p_fcha_pryccion, 'dd/mm/yyyy'))
                into    v_vlor_intres
                from    dual;

                return v_vlor_intres;
                
            end if;
                
           return v_vlor_intres;

 exception
     when others then
         return v_vlor_intres;
            
end fnc_co_cncpto_intrs_vlddo;
