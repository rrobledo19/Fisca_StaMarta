	--Función de declaraciones que calcula el valor de descuento de un concepto
	--FDCL140
	function fnc_co_valor_descuento		   (p_id_dclrcion_vgncia_frmlrio    number,
											p_id_dclrcion_crrccion			number,
											p_id_cncpto						number,
											p_vlor_cncpto                   number,
											p_idntfccion                    varchar2,
											p_fcha_pryccion                 varchar2,
                                            p_cdgo_orgen                    varchar2 default 'DCL' --Se agrega el parametro p_cdgo_orgen para definifir si el calculo del concepto proviene de DECLARACIONES  Ejemplo: DNO = DOCUMENTO ; DCL= DECLARACIONES  

                                            )
	return pkg_re_documentos.g_dtos_dscntos pipelined;
	
	--Función de declaraciones que calcula el valor de descuento de un concepto
	--FDCL140
	function fnc_co_valor_descuento		   (p_id_dclrcion_vgncia_frmlrio    number,
											p_id_dclrcion_crrccion			number,
											p_id_cncpto						number,
											p_vlor_cncpto                   number,
											p_idntfccion                    varchar2,
											p_fcha_pryccion                 varchar2,
                                            p_cdgo_orgen                    varchar2 default 'DCL' --Se agrega el parametro p_cdgo_orgen para definifir si el calculo del concepto proviene de DECLARACIONES  Ejemplo: DNO = DOCUMENTO ; DCL= DECLARACIONES  
                                            )
	return pkg_re_documentos.g_dtos_dscntos pipelined as 

		v_cdgo_clnte                number;
		v_id_impsto                 number;
		v_id_impsto_sbmpsto         number;
		v_vgncia                    number;
		v_id_prdo                   number;
		v_id_sjto_impsto            number;

		v_dscnto                    pkg_re_documentos.g_dtos_dscntos := pkg_re_documentos.g_dtos_dscntos();
	begin
		--Se consultan los datos necesarios para calcular el descuento
		select      c.cdgo_clnte,
					c.id_impsto,
					c.id_impsto_sbmpsto,
					b.vgncia,
					b.id_prdo
		into        v_cdgo_clnte,
					v_id_impsto,
					v_id_impsto_sbmpsto,
					v_vgncia,
					v_id_prdo
		from        gi_d_dclrcnes_vgncias_frmlr a
		inner join  gi_d_dclrcnes_tpos_vgncias  b   on  b.id_dclrcion_tpo_vgncia    =   a.id_dclrcion_tpo_vgncia
		inner join  gi_d_declaraciones_tipo     c   on  c.id_dclrcn_tpo             =   b.id_dclrcn_tpo
		where       a.id_dclrcion_vgncia_frmlrio    =   p_id_dclrcion_vgncia_frmlrio;

		--Se valida si existe el sujeto impuesto
		begin
			select  a.id_sjto_impsto
			into    v_id_sjto_impsto
			from    v_si_i_sujetos_impuesto a
			where   a.cdgo_clnte        =   v_cdgo_clnte
			and     a.id_impsto         =   v_id_impsto
			and     a.idntfccion_sjto   =   p_idntfccion;
		exception
			when no_data_found then
				null;
		end;

		--Se valida si es una declaración de corrección
		if (p_id_dclrcion_crrccion is not null and p_id_dclrcion_crrccion > 0) then
			--Se calcula el descuento
			select  a.id_dscnto_rgla,
					a.prcntje_dscnto,
					a.vlor_dscnto,
					a.id_cncpto_dscnto,
					a.id_cncpto_dscnto_grpo,
                    null,
                    null,
                    null,
                    null
			bulk collect into v_dscnto
			from    table(pkg_gi_declaraciones.fnc_ca_vlor_dscnto_crrccion(p_id_dclrcion_crrccion	=> p_id_dclrcion_crrccion,
																		   p_id_cncpto				=> p_id_cncpto,
																		   p_vlor_cncpto            => p_vlor_cncpto))  a;
			for i in 1 ..  v_dscnto.count loop
				pipe row(v_dscnto(i));
			end loop;
		else
			--Se calcula el descuento
			select  a.id_dscnto_rgla,
					a.prcntje_dscnto,
					a.vlor_dscnto,
					a.id_cncpto_dscnto,
					a.id_cncpto_dscnto_grpo,
                    null,
                    null,
                    null,
                    null
			bulk collect into v_dscnto
			from    table(pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo(p_cdgo_clnte             => v_cdgo_clnte,
																		   p_id_impsto              => v_id_impsto,
																		   p_id_impsto_sbmpsto      => v_id_impsto_sbmpsto,
																		   p_vgncia                 => v_vgncia,
																		   p_id_prdo                => v_id_prdo,
																		   p_id_cncpto              => p_id_cncpto,
																		   p_id_sjto_impsto         => v_id_sjto_impsto,
																		   p_fcha_pryccion          => to_date(p_fcha_pryccion, 'dd/mm/yyyy'),
																		   p_vlor                   => p_vlor_cncpto,
                                                                           p_cdna_vgncia_prdo_pgo   => '{}',
                                                                           p_cdgo_orgen             => 'DCL'  ))  a
            where   a.id_dscnto_rgla is not null;
            
			for i in 1 ..  v_dscnto.count loop
				pipe row(v_dscnto(i));
			end loop;
		end if;
	exception
		when others then
			pkg_sg_log.prc_rg_log(v_cdgo_clnte, null, 'fnc_co_valor_descuento', 0, SQLERRM, 9);
			null;
	end fnc_co_valor_descuento;