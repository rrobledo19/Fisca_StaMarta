--Funcion de declaraciones que consulta el valor de la sancion de la declaracion
	--FDCL120
	function fnc_co_valor_sancion		   (p_cdgo_clnte                    number,
											p_id_dclrcion_vgncia_frmlrio    number,
											p_idntfccion                    varchar2,
											p_id_sjto_tpo					number default null,
											p_fcha_prsntcion                varchar2,
                                            p_fcha_expdcion                 varchar2 default null, --Parametro usado para calcular sí debe aplicarse sanción - solo para DELINEACIÓN 
											p_cdgo_sncion_tpo               varchar2,
											p_cdgo_dclrcion_uso             varchar2,
											p_id_dclrcion_incial            number,
											p_impsto_crgo                   number,
											p_ingrsos_brtos                 number,
											p_saldo_favor                   number)
	return number;
	
	--Funcion de declaraciones que consulta el valor de la sancion de la declaracion
	--FDCL120
	function fnc_co_valor_sancion		   (p_cdgo_clnte                    number,
											p_id_dclrcion_vgncia_frmlrio    number,
											p_idntfccion                    varchar2,
											p_id_sjto_tpo					number default null,
											p_fcha_prsntcion                varchar2,
                                            p_fcha_expdcion                 varchar2 default null, --Parametro usado para calcular sí debe aplicarse sanción - solo para DELINEACIÓN
											p_cdgo_sncion_tpo               varchar2,
											p_cdgo_dclrcion_uso             varchar2,
											p_id_dclrcion_incial            number,
											p_impsto_crgo                   number,
											p_ingrsos_brtos                 number,
											p_saldo_favor                   number)
	return number as
		v_vlor_sncion	number := 0;
	begin

		--Se hace el llamado a la funcion de sanciones que retorna el valor
		v_vlor_sncion := pkg_gi_sanciones.fnc_ca_valor_sancion(p_cdgo_clnte                 =>  p_cdgo_clnte,
															   p_id_dclrcion_vgncia_frmlrio	=>  p_id_dclrcion_vgncia_frmlrio,
															   p_idntfccion					=>  p_idntfccion,
															   p_fcha_prsntcion 			=>  to_timestamp(p_fcha_prsntcion, 'dd/mm/yyyy'),
                                                               p_fcha_expdcion 			    =>  to_timestamp(p_fcha_expdcion, 'dd/mm/yyyy'), --Parametro usado para calcular sí debe aplicarse sanción - solo para DELINEACIÓN
															   p_id_sjto_tpo                =>  p_id_sjto_tpo,
															   p_cdgo_sncion_tpo			=>  p_cdgo_sncion_tpo,
															   p_cdgo_dclrcion_uso			=>  p_cdgo_dclrcion_uso,
															   p_id_dclrcion_incial			=>  p_id_dclrcion_incial,
															   p_impsto_crgo				=>  p_impsto_crgo,
															   p_ingrsos_brtos				=>  p_ingrsos_brtos,
															   p_saldo_favor				=>  p_saldo_favor);

		return v_vlor_sncion;

		exception
			when others then
				return v_vlor_sncion;
	end fnc_co_valor_sancion;
