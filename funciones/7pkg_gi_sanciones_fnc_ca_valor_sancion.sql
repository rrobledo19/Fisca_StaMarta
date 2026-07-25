/********************** Funcion Calcula el valor de la sancion de la declaracion por Extemporaneidad o Correccion******************************************************************************************************************/  
	function fnc_ca_valor_sancion(		p_cdgo_clnte					in	number,
										p_id_dclrcion_vgncia_frmlrio 	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2,
										p_fcha_prsntcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type,-- o date('DD/MM/YY')?
                                        p_fcha_expdcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_incial%type default null,-- o date('DD/MM/YY')?
										p_id_sjto_tpo					in 	number default null,
										p_cdgo_sncion_tpo				in  gi_d_sanciones.cdgo_sncion_tpo%type,
										p_cdgo_dclrcion_uso				in	gi_d_declaraciones_uso.cdgo_dclrcion_uso%type,
										p_id_dclrcion_incial			in 	number default null,
										p_impsto_crgo					in	number default 0,
										p_ingrsos_brtos					in	number default 0,
										p_saldo_favor					in	number default 0)
										return number;
	
	
	/********************** Funcion Calcula el valor de la sancion de la declaracion por Extemporaneidad o Correccion******************************************************************************************************************/
	function fnc_ca_valor_sancion(		p_cdgo_clnte					in	number,
										p_id_dclrcion_vgncia_frmlrio 	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2,
										p_fcha_prsntcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type,-- o date('DD/MM/YY')?
                                        p_fcha_expdcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_incial%type default null,
										p_id_sjto_tpo					in 	number default null,
										p_cdgo_sncion_tpo				in  gi_d_sanciones.cdgo_sncion_tpo%type,
										p_cdgo_dclrcion_uso				in	gi_d_declaraciones_uso.cdgo_dclrcion_uso%type,
										p_id_dclrcion_incial			in 	number default null,
										p_impsto_crgo					in	number default 0,
										p_ingrsos_brtos					in	number default 0,
										p_saldo_favor					in	number default 0) return number as --PRAGMA autonomous_transaction;

		v_cdgo_rspsta							number;
		v_mnsje_rspsta							varchar2(1000);

		v_valor_sancion 						number := 0;
        v_vlor_dfrncia_impsto_crgo              number := 0;
		v_id_sjto_impsto						number;
		v_vgncia								number;
		v_id_prdo								number;
		v_sobrepaso_fecha_limite				varchar2(1);
		v_numero_meses_x_sancion				number;
		v_existe_emplazamiento					varchar2(1);
		v_prcntje_tarifa						number;
		v_prcntje_trfa_empl 					number;
		v_prcntje_trfa_ingrso_brto      		number;
		v_prcntje_trfa_ingrso_brt_empl    		number;
		v_undad_vlor_sncion_mnmo				varchar2(9);
		--v_cdgo_sncion_tpo						varchar2(4);
		v_vlor_mxmo_sncion						number;
		v_valor_sancion_min						number;
		v_vlor_sncion_mnsual_impsto_crgo_cro	number;
		v_prcntje_mxmo_impst_crg				number;
		v_prcntje_mxmo_impst_crg_empl			number;
		v_tpe_vlor_impst_crg					number;
		v_tpe_vlor_ingrsos_brtos				number;
		v_prcntje_mxmo_ingr_brt					number;
		v_prcntje_mxmo_ingr_brt_empl			number;
		v_impsto_crgo_incial					clob;
        v_vlor_sncion_anterior                  clob;
        v_impsto_crgo_anterior                  clob;
		v_fcha_prsntcion_dclrcion_incl      	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type;
		v_saldo_favor_inicial					clob;
		v_aumnt_prcntj_x_dclrcn_inc_extm		number;
		o_cdgo_rspsta                   		number;
		o_mnsje_rspsta                  		varchar2(100);
        v_indcdor_dlneacion                     varchar2(2);
        --BVM 4/3/2024
        v_cdgo_nmbre_vlor_sncn_prdtrmnda        varchar2(10);
        v_id_sncion                             number;
        v_nl                                    number;
        v_nmbre_up                              varchar2(100) := 'pkg_gi_sanciones.fnc_ca_valor_sancion';
        v_cdgo_prdcdad                          varchar2(3);

	begin
        v_nl := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte, null, v_nmbre_up);
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl, 'Entrando a Sanciones: '||systimestamp, 1);
		o_cdgo_rspsta :=	0;


		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'p_cdgo_clnte: '||p_cdgo_clnte
                                                                    ||', p_id_dclrcion_vgncia_frmlrio: '||p_id_dclrcion_vgncia_frmlrio
                                                                    ||', p_idntfccion: '||p_idntfccion
                                                                    ||', p_id_sjto_tpo: '||p_id_sjto_tpo
                                                                    ||', p_fcha_prsntcion: '||p_fcha_prsntcion
                                                                    ||', p_fcha_expdcion: '||p_fcha_expdcion, 1);
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,', p_cdgo_sncion_tpo: '||p_cdgo_sncion_tpo
                                                                    ||', p_cdgo_dclrcion_uso: '||p_cdgo_dclrcion_uso
                                                                    ||', p_id_dclrcion_incial: '||p_id_dclrcion_incial
                                                                    ||', p_impsto_crgo: '||p_impsto_crgo
                                                                    ||', p_ingrsos_brtos: '||p_ingrsos_brtos
                                                                    ||', p_saldo_favor: '||p_saldo_favor, 1);

		--Inicializacion del valor de la sancion
     	v_valor_sancion := 0;
		--Definir que se hace cuando no existe el sujeto impuesto
		--Consultar el sujeto impuesto
		begin 
			select      a.id_sjto_impsto,
						c.vgncia,
						c.id_prdo,
                        d.indcdor_dlneacion
			into        v_id_sjto_impsto,
						v_vgncia,
						v_id_prdo,
                        v_indcdor_dlneacion
			from        v_si_i_sujetos_impuesto     a
			inner join  gi_d_declaraciones_tipo     b   on  b.id_impsto             =   a.id_impsto
			inner join  gi_d_dclrcnes_tpos_vgncias  c   on  c.id_dclrcn_tpo         =   b.id_dclrcn_tpo
			inner join  gi_d_dclrcnes_vgncias_frmlr d   on  d.id_dclrcion_tpo_vgncia=   c.id_dclrcion_tpo_vgncia
			where       a.idntfccion_sjto               =   p_idntfccion
			and         d.id_dclrcion_vgncia_frmlrio    =   p_id_dclrcion_vgncia_frmlrio;
			exception
				when others then
					return ceil(v_valor_sancion);
		end;
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_id_sjto_impsto: '||v_id_sjto_impsto
                                                                    ||', v_vgncia: '||v_vgncia
                                                                    ||', v_id_prdo: '||v_id_prdo, 1);
        --BVM 4/3/2024
        --Valida que el periodo a presentar sea Anual para utilizar cuando existe una sanción predeterminada
        /*begin 
			select      a.cdgo_prdcdad
			into        v_cdgo_prdcdad
			from        df_i_periodos     a
			where       a.id_prdo         =   v_id_prdo
			and         a.cdgo_prdcdad    =   'ANU';
			exception
				when others then
					return ceil(v_valor_sancion);
		end;*/

		--Seleccion de las porcentajes aplicados a las tarifas 
		begin
				select	prcntje_trfa,
						prcntje_trfa_empl,
						prcntje_trfa_ingrso_brto,
						prcntje_trfa_ingrso_brto_empl,
						undad_vlor_sncion_mnmo,
						prcntje_mxmo_impst_crg,
						prcntje_mxmo_impst_crg_empl,
						prcntje_mxmo_ingr_brt,
						prcntje_mxmo_ingr_brt_empl,
						aumnt_prcntj_x_dclrcn_inc_extm
                       ,id_sncion --BVM 4/3/2024
				into	v_prcntje_tarifa,
						v_prcntje_trfa_empl,
						v_prcntje_trfa_ingrso_brto,
						v_prcntje_trfa_ingrso_brt_empl,
						v_undad_vlor_sncion_mnmo,
						v_prcntje_mxmo_impst_crg,
						v_prcntje_mxmo_impst_crg_empl,
						v_prcntje_mxmo_ingr_brt,
						v_prcntje_mxmo_ingr_brt_empl,
						v_aumnt_prcntj_x_dclrcn_inc_extm
                       ,v_id_sncion --BVM 4/3/2024
				from	gi_d_sanciones
				where	cdgo_sncion_tpo	=	p_cdgo_sncion_tpo
				and		vgncia 			=	v_vgncia
				and		id_prdo 		=	v_id_prdo;
		exception
            when no_Data_found  then
             pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'No se encontro sanción parametrizada: '||v_id_sncion, 1);
             return ceil(v_valor_sancion); 
			when others then
				return ceil(v_valor_sancion); 
		end;
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_id_sncion: '||v_id_sncion, 1);

        --BVM 4/3/2024
        begin
            select a.cdgo_nmbre_vlor
              into v_cdgo_nmbre_vlor_sncn_prdtrmnda
              from gi_d_sanciones_calculo_valor a
             where a.id_sncion = v_id_sncion
               and a.sncion_prdtrmnda = 'S';
               
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_cdgo_nmbre_vlor_sncn_prdtrmnda: '||v_cdgo_nmbre_vlor_sncn_prdtrmnda, 1);

        exception
            when too_many_rows then
                o_cdgo_rspsta := 2;
                o_mnsje_rspsta := 'Error al consultar sanción predeterminada, existe mas de un registro, por favor valide la parametrización.'||v_cdgo_nmbre_vlor_sncn_prdtrmnda;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, o_cdgo_rspsta||' - '||o_mnsje_rspsta, 1);
            when no_data_found then
                --v_cdgo_nmbre_vlor_sncn_prdtrmnda := 0;
                o_cdgo_rspsta := 3;
                o_mnsje_rspsta := 'Error al consultar sanción predeterminada, no existe registro, por favor valide la parametrización.'||v_cdgo_nmbre_vlor_sncn_prdtrmnda;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up,  v_nl, o_cdgo_rspsta||' - '||o_mnsje_rspsta, 1);
                --continue;
            /*when others then
                return ceil(v_valor_sancion);*/
        end;
    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'p_cdgo_dclrcion_uso: '||p_cdgo_dclrcion_uso, 1);

		-- Condicional si la Declarcion es Inicial 
		if (p_cdgo_dclrcion_uso = 'DIN') then
			--Condicional si el tipo de sancion es por Extemporaneidad --
			if (p_cdgo_sncion_tpo = 'EXT') then
			-- Condicion de verificacion si existe emplazamiento --
				begin
					-- Verificacion de fecha limite y retorno de nuemro de meses de sancion --
					pkg_gi_sanciones.prc_vl_fecha_limite(	p_id_dclrcion_vgncia_frmlrio	=>	p_id_dclrcion_vgncia_frmlrio,
															p_idntfccion					=>	p_idntfccion,
															p_fcha_prsntcion 				=>	p_fcha_prsntcion,
                                                            p_fcha_expdcion                 =>  p_fcha_expdcion,
															p_id_sjto_tpo					=> 	p_id_sjto_tpo,
															o_sobrepaso_fecha_limite		=>	v_sobrepaso_fecha_limite,
															o_numero_meses_x_sancion		=>	v_numero_meses_x_sancion,
															o_cdgo_rspsta					=>	o_cdgo_rspsta,
															o_mnsje_rspsta					=>	v_mnsje_rspsta);
					if (o_cdgo_rspsta <> 0) then
						return ceil(v_valor_sancion);
					end if;
				exception
					when others then
                   		return ceil(v_valor_sancion);
				end;

                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'10 v_sobrepaso_fecha_limite: '||v_sobrepaso_fecha_limite
                                                                          ||', v_numero_meses_x_sancion: '||v_numero_meses_x_sancion, 1);
				if (v_sobrepaso_fecha_limite = 'S') then
                    --BVM 4/3/2024
                    --if (v_cdgo_nmbre_vlor_sncn_prdtrmnda is null) then
                        begin
                            v_existe_emplazamiento:= pkg_gi_sanciones.fnc_vl_existe_emplazamiento(p_cdgo_clnte		=>	p_cdgo_clnte,
                                                                                                  p_id_sjto_impsto	=>	v_id_sjto_impsto);
                        end;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_existe_emplazamiento: '||v_existe_emplazamiento, 1);

                        begin
                            /*pkg_gi_sanciones.prc_cl_valor_sancion_min (p_cdgo_sncion_tpo		=>	p_cdgo_sncion_tpo,
                                                                       p_vgncia					=>	v_vgncia,
                                                                       p_id_prdo				=>	v_id_prdo,
                                                                       p_undad_vlor_sncion_mnmo	=>	v_undad_vlor_sncion_mnmo,
                                                                       o_vlor_sncion_mnmo		=>	v_valor_sancion_min,
                                                                       o_cdgo_rspsta			=>	o_cdgo_rspsta,
                                                                       o_mnsje_rspsta			=>	v_mnsje_rspsta);
                            */
                            pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo	=>	p_cdgo_sncion_tpo,
                                                            p_vgncia			=>	v_vgncia,
                                                            p_id_prdo			=>	v_id_prdo,
                                                            p_cdgo_nmbre_vlor 	=>	'SNCMIN',--'SNCMIN';  (parametro para recivir que valor se va a calcular)
                                                            o_vlor_clclo		=>	v_valor_sancion_min,
                                                            o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                            o_mnsje_rspsta		=>	v_mnsje_rspsta);

                            if (o_cdgo_rspsta <> 0) then
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,o_cdgo_rspsta ||' v_mnsje_rspsta: '||v_mnsje_rspsta, 1);
                                return ceil(v_valor_sancion);
                            end if;
                        exception
                            when others then
                                return ceil(v_valor_sancion);
                        end;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion_min: '||v_valor_sancion_min, 1);

                        if (v_cdgo_nmbre_vlor_sncn_prdtrmnda = 'SNCMIN') then
                            return v_valor_sancion_min;
                        else
                            if (v_existe_emplazamiento = 'N') then
                                --PROCESO SANCIONATORIO POR EXTEMPORANIEDAD DE LA DECLARACION INICIAL SIN EMPLAZAMIENTO
                                if ((p_impsto_crgo is not null) and (p_impsto_crgo > 0)) then
                                    v_tpe_vlor_impst_crg	:= p_impsto_crgo * v_prcntje_mxmo_impst_crg;
                                    v_valor_sancion 		:= v_prcntje_tarifa * v_numero_meses_x_sancion * p_impsto_crgo;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_tpe_vlor_impst_crg: '||v_tpe_vlor_impst_crg||
                                                                                                'v_valor_sancion: '||v_valor_sancion, 1);

                                    if(v_valor_sancion > v_tpe_vlor_impst_crg) then
                                        v_valor_sancion		:= v_tpe_vlor_impst_crg;
                                    end if;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);

									--se valida que la sanción sugerida no sea menor a la sanción minima cuando el impuesto a cargo es mayor a 0(cero).
                                    if(v_valor_sancion < v_valor_sancion_min) then
                                        v_valor_sancion 	:= v_valor_sancion_min;
                                    end if;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);

                                    return ceil(v_valor_sancion);		

                                elsif (p_impsto_crgo = 0) then
                                    pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo	=>	p_cdgo_sncion_tpo,
                                                                    p_vgncia			=>	v_vgncia,
                                                                    p_id_prdo			=>	v_id_prdo,
                                                                    p_cdgo_nmbre_vlor 	=>	'TICCER',
                                                                    o_vlor_clclo		=>	v_vlor_sncion_mnsual_impsto_crgo_cro,
                                                                    o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                                    o_mnsje_rspsta		=>	v_mnsje_rspsta);


                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_vlor_sncion_mnsual_impsto_crgo_cro: '||v_vlor_sncion_mnsual_impsto_crgo_cro, 1);

                                    v_valor_sancion 		:= ceil(v_vlor_sncion_mnsual_impsto_crgo_cro * v_numero_meses_x_sancion) ;  

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion_min: '||v_valor_sancion_min, 1);

									--se valida que la sanción sugerida no sea mayor a la sanción minima cuando el impuesto a cargo es igual a 0(cero).
                                    if (v_valor_sancion < v_valor_sancion_min) then --CONSULTAR ING MAYRA indicador > se cambio a < 
                                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en if (v_valor_sancion > v_valor_sancion_min) v_valor_sancion_min : '||v_valor_sancion_min, 1);

                                        v_valor_sancion := v_valor_sancion_min;
                                    end if;  

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);
                                    return ceil(v_valor_sancion);
                                else
                                    v_valor_sancion := v_valor_sancion_min;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);

                                    return ceil(v_valor_sancion); 	
                                end if;
                            elsif (v_existe_emplazamiento = 'S') then
                            -- /* PROCESO SANCIONATORIO POR EXTEMPORANIEDAD DE LA DECLARACION INICIAL CON EMPLAZAMIENTO */
                                if ((p_impsto_crgo is not null) and (p_impsto_crgo > 0)) then
                                    v_tpe_vlor_impst_crg	:= p_impsto_crgo * v_prcntje_mxmo_impst_crg_empl;
                                    v_valor_sancion 		:= v_prcntje_trfa_empl * v_numero_meses_x_sancion * p_impsto_crgo;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_tpe_vlor_impst_crg: '||v_tpe_vlor_impst_crg||
                                                                                                'v_valor_sancion: '||v_valor_sancion, 1);
                                    if(v_valor_sancion > v_tpe_vlor_impst_crg) then
                                        v_valor_sancion 	:= v_tpe_vlor_impst_crg;
                                    end if;  

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);

									--se valida que la sanción sugerida no sea menor a la sanción minima cuando el impuesto a cargo es mayor a 0(cero).
                                    if(v_valor_sancion < v_valor_sancion_min) then
                                        v_valor_sancion 	:= v_valor_sancion_min;
                                    end if;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);
                                    return ceil(v_valor_sancion);		
                                elsif (p_impsto_crgo = 0) then
                                    pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo	=>	p_cdgo_sncion_tpo,
                                                                    p_vgncia			=>	v_vgncia,
                                                                    p_id_prdo			=>	v_id_prdo,
                                                                    p_cdgo_nmbre_vlor 	=>	'TICCEM',
                                                                    o_vlor_clclo		=>	v_vlor_sncion_mnsual_impsto_crgo_cro,
                                                                    o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                                    o_mnsje_rspsta		=>	v_mnsje_rspsta);


                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_vlor_sncion_mnsual_impsto_crgo_cro: '||v_vlor_sncion_mnsual_impsto_crgo_cro, 1);

                                    v_valor_sancion 		:= v_vlor_sncion_mnsual_impsto_crgo_cro * v_numero_meses_x_sancion ; 

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1);

									--se valida que la sanción sugerida no sea mayor a la sanción minima cuando el impuesto a cargo es igual a 0(cero).                     
                                    if (v_valor_sancion > v_valor_sancion_min) then
                                        v_valor_sancion := v_valor_sancion_min;
                                    end if;

                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion: '||v_valor_sancion, 1); 
                                    return ceil(v_valor_sancion);
                                else
                                    v_valor_sancion := v_valor_sancion_min;
                                    return ceil(v_valor_sancion); 	
                                end if;
                            end if;
                        end if;
                    /*else
                        begin
                            v_existe_emplazamiento:= pkg_gi_sanciones.fnc_vl_existe_emplazamiento(p_cdgo_clnte		=>	p_cdgo_clnte,
                                                                                                  p_id_sjto_impsto	=>	v_id_sjto_impsto);
                        end;
                        begin
                            /*pkg_gi_sanciones.prc_cl_valor_sancion_min (p_cdgo_sncion_tpo		=>	p_cdgo_sncion_tpo,
                                                                       p_vgncia					=>	v_vgncia,
                                                                       p_id_prdo				=>	v_id_prdo,
                                                                       p_undad_vlor_sncion_mnmo	=>	v_undad_vlor_sncion_mnmo,
                                                                       o_vlor_sncion_mnmo		=>	v_valor_sancion_min,
                                                                       o_cdgo_rspsta			=>	o_cdgo_rspsta,
                                                                       o_mnsje_rspsta			=>	v_mnsje_rspsta);
                            *//*
                            pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo	=>	p_cdgo_sncion_tpo,
                                                            p_vgncia			=>	v_vgncia,
                                                            p_id_prdo			=>	v_id_prdo,
                                                            p_cdgo_nmbre_vlor 	=>	'SNCMIN',--'SNCMIN';  (parametro para recivir que valor se va a calcular)
                                                            o_vlor_clclo		=>	v_valor_sancion_min,
                                                            o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                            o_mnsje_rspsta		=>	v_mnsje_rspsta);

                            if (o_cdgo_rspsta <> 0) then
                                    return ceil(v_valor_sancion);
                                end if;
                        exception
                            when others then
                                return ceil(v_valor_sancion);
                        end;
                        if (v_existe_emplazamiento = 'N') then
                            --PROCESO SANCIONATORIO POR EXTEMPORANIEDAD DE LA DECLARACION INICIAL SIN EMPLAZAMIENTO
                            if ((p_impsto_crgo is not null) and (p_impsto_crgo > 0)) then
                                v_tpe_vlor_impst_crg	:= p_impsto_crgo * v_prcntje_mxmo_impst_crg;
                                v_valor_sancion 		:= v_prcntje_tarifa * v_numero_meses_x_sancion * p_impsto_crgo;
                                if(v_valor_sancion > v_tpe_vlor_impst_crg) then
                                    v_valor_sancion		:= v_tpe_vlor_impst_crg;
                                end if;
                                if(v_valor_sancion < v_valor_sancion_min) then
                                    v_valor_sancion 	:= v_valor_sancion_min;
                                end if;
                                return ceil(v_valor_sancion);		

                            elsif (p_impsto_crgo = 0) then
                                pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo	=>	p_cdgo_sncion_tpo,
                                                                p_vgncia			=>	v_vgncia,
                                                                p_id_prdo			=>	v_id_prdo,
                                                                p_cdgo_nmbre_vlor 	=>	'TICCER', ----'SNCMIN';  (parametro para recivir que valor se va a calcular)
                                                                o_vlor_clclo		=>	v_vlor_sncion_mnsual_impsto_crgo_cro,
                                                                o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                                o_mnsje_rspsta		=>	v_mnsje_rspsta);

                                v_valor_sancion 		:= v_vlor_sncion_mnsual_impsto_crgo_cro * v_numero_meses_x_sancion ;                      
                                if (v_valor_sancion < v_valor_sancion_min) then
                                    v_valor_sancion := v_valor_sancion_min;
                                end if;
                                return ceil(v_valor_sancion); 
                            /*elsif ((p_ingrsos_brtos is not null) and (p_ingrsos_brtos > 0)) then
                                v_tpe_vlor_ingrsos_brtos:= p_ingrsos_brtos * v_prcntje_mxmo_ingr_brt;
                                v_valor_sancion 		:= v_prcntje_trfa_ingrso_brto * v_numero_meses_x_sancion * p_ingrsos_brtos;                      
                                if (v_valor_sancion > v_tpe_vlor_ingrsos_brtos) then
                                    v_valor_sancion		:= v_tpe_vlor_ingrsos_brtos;
                                end if;
                                if (v_valor_sancion < v_valor_sancion_min) then
                                        v_valor_sancion := v_valor_sancion_min;
                                end if;
                                return ceil(v_valor_sancion); 
                            *//*
                            else
                                v_valor_sancion := v_valor_sancion_min;
                                return ceil(v_valor_sancion); 	
                            end if;
                        elsif (v_existe_emplazamiento = 'S') then
                        --  PROCESO SANCIONATORIO POR EXTEMPORANIEDAD DE LA DECLARACION INICIAL CON EMPLAZAMIENTO 
                            if ((p_impsto_crgo is not null) and (p_impsto_crgo > 0)) then
                                v_tpe_vlor_impst_crg	:= p_impsto_crgo * v_prcntje_mxmo_impst_crg_empl;
                                v_valor_sancion 		:= v_prcntje_trfa_empl * v_numero_meses_x_sancion * p_impsto_crgo;
                                if(v_valor_sancion > v_tpe_vlor_impst_crg) then
                                    v_valor_sancion 	:= v_tpe_vlor_impst_crg;
                                end if;
                                if(v_valor_sancion < v_valor_sancion_min) then
                                    v_valor_sancion 	:= v_valor_sancion_min;
                                end if;
                                return ceil(v_valor_sancion);		
                            elsif (p_impsto_crgo = 0) then
                                pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo	=>	p_cdgo_sncion_tpo,
                                                                p_vgncia			=>	v_vgncia,
                                                                p_id_prdo			=>	v_id_prdo,
                                                                p_cdgo_nmbre_vlor 	=>	'TICCEM', --'SNCMIN';  (parametro para recivir que valor se va a calcular)
                                                                o_vlor_clclo		=>	v_vlor_sncion_mnsual_impsto_crgo_cro,
                                                                o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                                o_mnsje_rspsta		=>	v_mnsje_rspsta);

                                v_valor_sancion 		:= v_vlor_sncion_mnsual_impsto_crgo_cro * v_numero_meses_x_sancion ;                      
                                if (v_valor_sancion < v_valor_sancion_min) then
                                    v_valor_sancion := v_valor_sancion_min;
                                end if;
                                return ceil(v_valor_sancion); 
                            /*elsif ((p_ingrsos_brtos is not null) and (p_ingrsos_brtos > 0)) then
                                v_tpe_vlor_ingrsos_brtos:= p_ingrsos_brtos * v_prcntje_mxmo_ingr_brt_empl;
                                v_valor_sancion 		:= v_prcntje_trfa_ingrso_brt_empl * v_numero_meses_x_sancion * p_ingrsos_brtos;                      
                                if (v_valor_sancion > v_tpe_vlor_ingrsos_brtos) then
                                    v_valor_sancion 	:= v_tpe_vlor_ingrsos_brtos;
                                end if;
                                if (v_valor_sancion < v_valor_sancion_min) then
                                        v_valor_sancion := v_valor_sancion_min;
                                end if;
                                return ceil(v_valor_sancion); 
                            *//*
                            else
                                v_valor_sancion := v_valor_sancion_min;
                                return ceil(v_valor_sancion); 	
                            end if;
                        end if;
                    end if;*/
				elsif (v_sobrepaso_fecha_limite = 'N') then
					v_valor_sancion := 0;
					return ceil(v_valor_sancion); 
				end if;
			end if;
		--Condicional si la Declarcion de Correccion
		elsif (p_cdgo_dclrcion_uso = 'DCO') then
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en  DCO: '||p_cdgo_dclrcion_uso, 1);
			--Condicional si el tipo de sancion es por Correccion
			if (p_cdgo_sncion_tpo='COR') then
                DBMS_OUTPUT.PUT_LINE('Paso 1');
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en  COR: '||p_cdgo_sncion_tpo, 1);

			   --seleccionar valor total y la fecha de presentacion de la declaracion inicial de la declaracion de correccion
				begin
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Antes v_fcha_prsntcion_dclrcion_incl: '||v_fcha_prsntcion_dclrcion_incl, 1);

					select	fcha_prsntcion  
					into	v_fcha_prsntcion_dclrcion_incl 
					from 	gi_g_declaraciones
					where	id_dclrcion = p_id_dclrcion_incial;
                    
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_fcha_prsntcion_dclrcion_incl: '||v_fcha_prsntcion_dclrcion_incl, 1);

				exception
					when others then
						return ceil(v_valor_sancion); 
				end;

			    --calcular si la declaracion inicial fue presentada por extemporaneidad
				begin
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Antes de calcular fecha limete: ', 1);

					pkg_gi_sanciones.prc_vl_fecha_limite(	p_id_dclrcion_vgncia_frmlrio	=>	p_id_dclrcion_vgncia_frmlrio,
															p_idntfccion					=>	p_idntfccion,
															p_fcha_prsntcion 				=>	p_fcha_prsntcion,
                                                            p_fcha_expdcion                 =>  p_fcha_expdcion,
															p_id_sjto_tpo					=> 	p_id_sjto_tpo,
															o_sobrepaso_fecha_limite		=>	v_sobrepaso_fecha_limite,
															o_numero_meses_x_sancion		=>	v_numero_meses_x_sancion,
															o_cdgo_rspsta					=>	o_cdgo_rspsta,
															o_mnsje_rspsta					=>	v_mnsje_rspsta);
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_sobrepaso_fecha_limite: '||v_sobrepaso_fecha_limite, 1);
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_numero_meses_x_sancion: '||v_numero_meses_x_sancion, 1);
                
					if (o_cdgo_rspsta <> 0) then
                        return ceil(v_valor_sancion); 
					end if;
                    
                    if (v_sobrepaso_fecha_limite = 'N' and v_numero_meses_x_sancion = 0 ) then
                        v_valor_sancion := 0;
                        return ceil(v_valor_sancion);
                    end if;
				exception
					when others then                    
						return ceil(v_valor_sancion); 
				end;

				begin	
				  -- Homologación el valor del impuesto a cargo en la declaracion inicial
					pkg_gi_declaraciones.prc_co_homologacion   (	p_cdgo_clnte 	=> p_cdgo_clnte,
																	p_cdgo_hmlgcion => 'FSN',
																	p_cdgo_prpdad 	=> 'CIC',
																	p_id_dclrcion 	=> p_id_dclrcion_incial,
																	o_vlor 			=> v_impsto_crgo_anterior,
																	o_cdgo_rspsta 	=> o_cdgo_rspsta,
																	o_mnsje_rspsta 	=> o_mnsje_rspsta);
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_impsto_crgo_anterior: '||v_impsto_crgo_anterior, 1);
                                                                    
					if (o_cdgo_rspsta <> 0) then
						return ceil(v_valor_sancion); 
					end if;
                    
                     -- Homologación el valor de la sanción en la declaracion anterior  VASA => Homologación del item del valor sanción manual
					pkg_gi_declaraciones.prc_co_homologacion   (	p_cdgo_clnte 	=> p_cdgo_clnte,
																	p_cdgo_hmlgcion => 'FIS',
																	p_cdgo_prpdad 	=> 'VASA', --Sanción manual
																	p_id_dclrcion 	=> p_id_dclrcion_incial,
																	o_vlor 			=> v_vlor_sncion_anterior,
																	o_cdgo_rspsta 	=> o_cdgo_rspsta,
																	o_mnsje_rspsta 	=> o_mnsje_rspsta);
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_vlor_sncion_anterior: '||v_vlor_sncion_anterior, 1);
                                                                    
                    if (o_cdgo_rspsta <> 0) then
						return ceil(v_valor_sancion); 
					end if;                    
                    --v_impsto_crgo_incial := to_char(to_number(to_char(v_impsto_crgo_anterior)) - to_number(to_char(v_vlor_sncion_anterior)));
                    v_impsto_crgo_incial := to_char(to_number(to_char(v_impsto_crgo_anterior)));

                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_impsto_crgo_incial: '||v_impsto_crgo_incial, 1);

				exception
					when others then
						return ceil(v_valor_sancion); 
				end;
				DBMS_OUTPUT.PUT_LINE('Paso 2');
				--Homologación del item de Saldo a Favor en el formulario
				begin	
					--parametrizar en la homologacion de las declaraciones
					pkg_gi_declaraciones.prc_co_homologacion   (	p_cdgo_clnte 	=> p_cdgo_clnte,
																	p_cdgo_hmlgcion => 'FSN',
																	p_cdgo_prpdad 	=> 'PRP',
																	p_id_dclrcion 	=> p_id_dclrcion_incial,
																	o_vlor 			=> v_saldo_favor_inicial,
																	o_cdgo_rspsta 	=> o_cdgo_rspsta,
																	o_mnsje_rspsta 	=> o_mnsje_rspsta);
                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_saldo_favor_inicial: '||v_saldo_favor_inicial, 1);

					if (o_cdgo_rspsta <> 0) then
						--return ceil(v_valor_sancion);
                        null;
					end if;
				exception
					when others then
                        DBMS_OUTPUT.PUT_LINE('Paso 2.5: ' || chr(13) || 'o_mnsje_rspsta: ' || o_mnsje_rspsta || chr(13) || sqlerrm);
						--return ceil(v_valor_sancion); 
                        null;
				end;
				DBMS_OUTPUT.PUT_LINE('Paso 3');

                --BVM 4/3/2024
        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Antes de if v_cdgo_nmbre_vlor_sncn_prdtrmnda: '||v_cdgo_nmbre_vlor_sncn_prdtrmnda, 1);

                --if (v_cdgo_nmbre_vlor_sncn_prdtrmnda is null) then
                
                    begin
                            v_existe_emplazamiento:= pkg_gi_sanciones.fnc_vl_existe_emplazamiento(p_cdgo_clnte		=>	p_cdgo_clnte,
                                                                                                  p_id_sjto_impsto	=>	v_id_sjto_impsto);
                                                                                                  
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en if v_cdgo_nmbre_vlor_sncn_prdtrmnda v_existe_emplazamiento: '||v_existe_emplazamiento, 1);
                                                                                                  
                    exception
                        when others then
                            return ceil(v_valor_sancion); 
                    end;
                    begin
                        /*pkg_gi_sanciones.prc_cl_valor_sancion_min (p_cdgo_sncion_tpo		=>	p_cdgo_sncion_tpo,
                                                                   p_vgncia					=>	v_vgncia,
                                                                   p_id_prdo				=>	v_id_prdo,
                                                                   p_undad_vlor_sncion_mnmo	=>	v_undad_vlor_sncion_mnmo,
                                                                   o_vlor_sncion_mnmo		=>	v_valor_sancion_min,
                                                                   o_cdgo_rspsta			=>	o_cdgo_rspsta,
                                                                   o_mnsje_rspsta			=>	v_mnsje_rspsta);*/

                        pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo		=>	p_cdgo_sncion_tpo,
                                                            p_vgncia			=>	v_vgncia,
                                                            p_id_prdo			=>	v_id_prdo,
                                                            p_cdgo_nmbre_vlor 	=>	'SNCMIN',-- --'SNCMIN';  (parametro para recivir que valor se va a calcular)
                                                            o_vlor_clclo		=>	v_valor_sancion_min,
                                                            o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                            o_mnsje_rspsta		=>	v_mnsje_rspsta);
                         pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion_min: '||v_valor_sancion_min, 1);
                         pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'o_cdgo_rspsta '||o_cdgo_rspsta, 1);

                        if (o_cdgo_rspsta <> 0) then
                            return ceil(v_valor_sancion); 
                        end if;
                    exception
                        when others then
                            return ceil(v_valor_sancion);
                    end;
                    if (v_cdgo_nmbre_vlor_sncn_prdtrmnda = 'SNCMIN') then
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en if v_cdgo_nmbre_vlor_sncn_prdtrmnda: '||v_cdgo_nmbre_vlor_sncn_prdtrmnda, 1);

                        return v_valor_sancion_min;
                    else
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en else v_cdgo_nmbre_vlor_sncn_prdtrmnda = SNCMIN: '||v_cdgo_nmbre_vlor_sncn_prdtrmnda, 1);

                        --Condicional si existe EMPLAZAMIENTO
                        if (v_existe_emplazamiento = 'N') then
                            /* Condicional si la declaracion inicial fue presentada extemporaneidad********/
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en emplazamiento N v_sobrepaso_fecha_limite '||v_sobrepaso_fecha_limite, 1);
                            
                            if (v_sobrepaso_fecha_limite='S') then
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_sobrepaso_fecha_limite = S'||v_sobrepaso_fecha_limite, 1);

                                v_prcntje_tarifa:= v_prcntje_tarifa + v_aumnt_prcntj_x_dclrcn_inc_extm;
                            end if;
                               
                            /*v_vlor_dfrncia_impsto_crgo := (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)));
                                
                                --Condición que valida sí el impuesto a cargo actual menos el anterior es igual a cero no debe cobrar valor sanción y devolver valor cero 0
                            if (v_vlor_dfrncia_impsto_crgo = 0) then
                                return v_vlor_dfrncia_impsto_crgo;
                            end if ;   */      
                            
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,' v_prcntje_tarifa => '||v_prcntje_tarifa, 1);                              

                            if (to_number(to_char(v_impsto_crgo_incial)) < p_impsto_crgo and to_number(to_char(v_saldo_favor_inicial)) = 0  and p_saldo_favor  = 0) then
                                v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)))  * v_prcntje_tarifa;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 1: v_valor_sancion => '||v_valor_sancion, 1);                              

                            elsif ( p_saldo_favor  > 0 and p_saldo_favor < to_number(to_char(v_saldo_favor_inicial)) and (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor)  > 0 ) then
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_tarifa;                                    
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 2: v_valor_sancion => '||v_valor_sancion, 1);                              
                            elsif p_saldo_favor  = 0   and to_number(to_char(v_saldo_favor_inicial)) > 0 and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                                    
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo) * v_prcntje_tarifa;
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 3: v_valor_sancion => '||v_valor_sancion, 1);                              
                           /* elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then						
                                    v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial) )) * v_prcntje_tarifa;
                           */
                            else
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro else:  (v_impsto_crgo_incial)) <= p_impsto_crg', 1);

                                --v_valor_sancion:= p_impsto_crgo * v_prcntje_tarifa;
                                v_valor_sancion:= 0;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 4: v_valor_sancion => '||v_valor_sancion, 1);                              
                            end if;	    				

                        elsif (v_existe_emplazamiento = 'S') then
                             pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro en emplazamiento S v_sobrepaso_fecha_limite '||v_sobrepaso_fecha_limite, 1);

                            /* Condicional si la declaracion inicial fue presentada extemporaneidad********/
                            if (v_sobrepaso_fecha_limite='S') then
                                v_prcntje_trfa_empl:= v_prcntje_trfa_empl + v_aumnt_prcntj_x_dclrcn_inc_extm;
                            end if;
                            /*if (to_number(to_char(v_impsto_crgo_incial)) <= p_impsto_crgo) then
                                v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)) )  * v_prcntje_trfa_empl;
                            else
                                v_valor_sancion:= p_impsto_crgo * v_prcntje_trfa_empl;
                            end if;	*/
                            if (to_number(to_char(v_impsto_crgo_incial)) < p_impsto_crgo and to_number(to_char(v_saldo_favor_inicial)) = 0  and p_saldo_favor  = 0) then
                                v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)))  * v_prcntje_trfa_empl;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 1: v_valor_sancion => '||v_valor_sancion, 1);                              

                            elsif ( p_saldo_favor  > 0 and p_saldo_favor < to_number(to_char(v_saldo_favor_inicial)) and (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor)  > 0 ) then
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_trfa_empl;                                    
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 2: v_valor_sancion => '||v_valor_sancion, 1);                              
                            elsif p_saldo_favor  = 0   and to_number(to_char(v_saldo_favor_inicial)) > 0 and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                                    
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo) * v_prcntje_trfa_empl;
                                    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 3: v_valor_sancion => '||v_valor_sancion, 1);                              
                           /* elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then						
                                    v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial) )) * v_prcntje_tarifa;
                           */
                            else
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro else:  (v_impsto_crgo_incial)) <= p_impsto_crg', 1);

                                --v_valor_sancion:= p_impsto_crgo * v_prcntje_tarifa;
                                v_valor_sancion:= 0;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 4: v_valor_sancion => '||v_valor_sancion, 1);                              
                            end if;	  

                        end if;	
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Antes :  if (v_prcntje_mxmo_impst_crg > 0 ) '||v_prcntje_mxmo_impst_crg, 1);

                        if (v_prcntje_mxmo_impst_crg > 0 ) then
                            
                            --v_vlor_mxmo_sncion := p_impsto_crgo * v_prcntje_mxmo_impst_crg;
                            if (to_number(to_char(v_impsto_crgo_incial)) < p_impsto_crgo and to_number(to_char(v_saldo_favor_inicial)) = 0  and p_saldo_favor  = 0) then
                                v_vlor_mxmo_sncion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)))  * v_prcntje_mxmo_impst_crg;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 1 max: v_valor_sancion => '||v_vlor_mxmo_sncion, 1);                              

                            elsif ( p_saldo_favor  > 0 and p_saldo_favor < to_number(to_char(v_saldo_favor_inicial)) and (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor)  > 0 ) then
                                    v_vlor_mxmo_sncion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_mxmo_impst_crg;                                    
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 2 max: v_valor_sancion => '||v_vlor_mxmo_sncion, 1);                              
                            elsif p_saldo_favor  = 0   and to_number(to_char(v_saldo_favor_inicial)) > 0 and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                                    
                                    v_vlor_mxmo_sncion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo) * v_prcntje_mxmo_impst_crg;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 3 max: v_valor_sancion => '||v_vlor_mxmo_sncion, 1);                              
                           /* elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then						
                                    v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial) )) * v_prcntje_tarifa;
                           */
                            else
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro else:  (v_impsto_crgo_incial)) <= p_impsto_crg', 1);

                                --v_valor_sancion:= p_impsto_crgo * v_prcntje_tarifa;
                                v_vlor_mxmo_sncion := p_impsto_crgo * v_prcntje_mxmo_impst_crg;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 4 max: v_valor_sancion => '||v_vlor_mxmo_sncion, 1);                              
                            end if;	 
                                              
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_vlor_mxmo_sncion '||v_vlor_mxmo_sncion, 1);
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'v_valor_sancion '||v_valor_sancion, 1);
                            
                            if (v_valor_sancion > v_vlor_mxmo_sncion) then
                                v_valor_sancion := v_vlor_mxmo_sncion;
                            end if;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro :  if (v_prcntje_mxmo_impst_crg > 0 ) '||v_valor_sancion, 1);

                        end if;	
                 
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'If validar valor sanción minina  v_valor_sancion => '||v_valor_sancion, 1);
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'If validar valor sanción minina  v_valor_sancion_min => '||v_valor_sancion_min, 1);
                        
                        if ((v_valor_sancion < v_valor_sancion_min) and (v_valor_sancion > 0)) then
                             v_valor_sancion := v_valor_sancion_min;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro :  if (v_valor_sancion < v_valor_sancion_min) '||v_valor_sancion, 1);

                        end if;
                    end if;
                /*else
                    
                    begin
                            v_existe_emplazamiento:= pkg_gi_sanciones.fnc_vl_existe_emplazamiento(p_cdgo_clnte		=>	p_cdgo_clnte,
                                                                                                  p_id_sjto_impsto	=>	v_id_sjto_impsto);
                    exception
                        when others then
                            return ceil(v_valor_sancion); 
                    end;

                    begin
                        /*pkg_gi_sanciones.prc_cl_valor_sancion_min (p_cdgo_sncion_tpo		=>	p_cdgo_sncion_tpo,
                                                                   p_vgncia					=>	v_vgncia,
                                                                   p_id_prdo				=>	v_id_prdo,
                                                                   p_undad_vlor_sncion_mnmo	=>	v_undad_vlor_sncion_mnmo,
                                                                   o_vlor_sncion_mnmo		=>	v_valor_sancion_min,
                                                                   o_cdgo_rspsta			=>	o_cdgo_rspsta,
                                                                   o_mnsje_rspsta			=>	v_mnsje_rspsta);*//*

                        pkg_gi_sanciones.prc_cl_valor ( p_cdgo_sncion_tpo		=>	p_cdgo_sncion_tpo,
                                                            p_vgncia			=>	v_vgncia,
                                                            p_id_prdo			=>	v_id_prdo,
                                                            p_cdgo_nmbre_vlor 	=>	'SNCMIN',-- --'SNCMIN';  (parametro para recivir que valor se va a calcular)
                                                            o_vlor_clclo		=>	v_valor_sancion_min,
                                                            o_cdgo_rspsta		=>	o_cdgo_rspsta,
                                                            o_mnsje_rspsta		=>	v_mnsje_rspsta);

                        if (o_cdgo_rspsta <> 0) then
                            return ceil(v_valor_sancion); 
                        end if;
                    exception
                        when others then
                            return ceil(v_valor_sancion);
                    end;
                    --Condicional si existe EMPLAZAMIENTO
                    if (v_existe_emplazamiento = 'N') then
                        -- Condicional si la declaracion inicial fue presentada extemporaneidad
                        if (v_sobrepaso_fecha_limite='S') then
                            v_prcntje_tarifa:= v_prcntje_tarifa + v_aumnt_prcntj_x_dclrcn_inc_extm;
                        end if;
                        /*if (p_saldo_favor  < to_number(to_char(v_saldo_favor_inicial))) and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                            v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo ) * v_prcntje_tarifa;
                        elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then						
                            v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial) )) * v_prcntje_tarifa;
                        elsif ( p_saldo_favor < to_number(to_char(v_saldo_favor_inicial))) then
                            v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_tarifa;
                        end if;*/
                        /*if (to_number(to_char(v_impsto_crgo_incial)) <= p_impsto_crgo) then
                            v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)))  * v_prcntje_tarifa;
                        else
                            v_valor_sancion:= p_impsto_crgo * v_prcntje_tarifa;
                        end if;	*//*
                            if (to_number(to_char(v_impsto_crgo_incial)) < p_impsto_crgo) then
                                v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)))  * v_prcntje_tarifa;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 1: v_valor_sancion => '||v_valor_sancion, 1);                              

                            elsif ( p_saldo_favor < to_number(to_char(v_saldo_favor_inicial)) and (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor)  > 0 ) then
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_tarifa;                                    
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 2: v_valor_sancion => '||v_valor_sancion, 1);                              
                            elsif p_saldo_favor  = 0   and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                                    
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo) * v_prcntje_tarifa;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 3: v_valor_sancion => '||v_valor_sancion, 1);                              
                           /* elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then						
                                    v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial) )) * v_prcntje_tarifa;
                           *//*
                            else
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro else:  (v_impsto_crgo_incial)) <= p_impsto_crg', 1);

                                --v_valor_sancion:= p_impsto_crgo * v_prcntje_tarifa;
                                v_valor_sancion:= 0;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 4: v_valor_sancion => '||v_valor_sancion, 1);                              
                            end if;	

                    elsif (v_existe_emplazamiento = 'S') then
                        -- Condicional si la declaracion inicial fue presentada extemporaneidad
                        if (v_sobrepaso_fecha_limite='S') then
                            v_prcntje_trfa_empl:= v_prcntje_trfa_empl + v_aumnt_prcntj_x_dclrcn_inc_extm;
                        end if;
                        /*if (p_saldo_favor  < to_number(to_char(v_saldo_favor_inicial))) and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                            v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo ) * v_prcntje_trfa_empl;
                        elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial))  ) then						
                            v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)) ) * v_prcntje_trfa_empl;
                        elsif ( p_saldo_favor < to_number(to_char(v_saldo_favor_inicial)) ) then
                            v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_trfa_empl;
                        end if;*/
                        /*if (to_number(to_char(v_impsto_crgo_incial)) <= p_impsto_crgo) then
                            v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)) )  * v_prcntje_trfa_empl;
                        else
                            v_valor_sancion:= p_impsto_crgo * v_prcntje_trfa_empl;
                        end if;	*//*
                         if (to_number(to_char(v_impsto_crgo_incial)) < p_impsto_crgo) then
                                v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial)))  * v_prcntje_tarifa;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 1: v_valor_sancion => '||v_valor_sancion, 1);                              

                            elsif ( p_saldo_favor < to_number(to_char(v_saldo_favor_inicial)) and (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor)  > 0 ) then
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) - p_saldo_favor ) * v_prcntje_tarifa;                                    
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 2: v_valor_sancion => '||v_valor_sancion, 1);                              
                            elsif p_saldo_favor  = 0   and (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then
                                    
                                    v_valor_sancion:= (to_number(to_char(v_saldo_favor_inicial)) + p_impsto_crgo) * v_prcntje_tarifa;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 3: v_valor_sancion => '||v_valor_sancion, 1);                              
                           /* elsif (p_impsto_crgo > to_number(to_char(v_impsto_crgo_incial)) ) then						
                                    v_valor_sancion:= (p_impsto_crgo - to_number(to_char(v_impsto_crgo_incial) )) * v_prcntje_tarifa;
                           *//*
                            else
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro else:  (v_impsto_crgo_incial)) <= p_impsto_crg', 1);

                                --v_valor_sancion:= p_impsto_crgo * v_prcntje_tarifa;
                                v_valor_sancion:= 0;
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Entro 4: v_valor_sancion => '||v_valor_sancion, 1);                              
                            end if;	

                    end if;
                    if (v_prcntje_mxmo_impst_crg > 0 ) then 
                        v_vlor_mxmo_sncion := p_impsto_crgo * v_prcntje_mxmo_impst_crg;
                        if (v_valor_sancion > v_vlor_mxmo_sncion) then
                            v_valor_sancion := v_vlor_mxmo_sncion;
                        end if;
                    end if;	
                    if ((v_valor_sancion < v_valor_sancion_min) and (v_valor_sancion > 0)) then
                        v_valor_sancion := v_valor_sancion_min;
                    end if;*/
                --end if;
            end if;
        end if;
    pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_nmbre_up, v_nl,'Antes de return '||v_valor_sancion, 1);

    return ceil(v_valor_sancion);
 end fnc_ca_valor_sancion;
