	--Funcion de declaraciones que calcula el valor de descuento de un concepto
	--FDCL170
	  function fnc_ca_vlor_dscnto_crrccion(p_id_dclrcion_crrccion number,
										   p_id_cncpto            number,
										   p_vlor_cncpto          number)
		return pkg_re_documentos.g_dtos_dscntos
		pipelined;
	
	--Función de declaraciones que calcula el valor de descuento de un concepto
	--FDCL170
	function fnc_ca_vlor_dscnto_crrccion   (p_id_dclrcion_crrccion			number,
											p_id_cncpto						number,
											p_vlor_cncpto                   number)
	return pkg_re_documentos.g_dtos_dscntos pipelined as

		v_dscnto					pkg_re_documentos.t_dtos_dscntos;
		v_cdgo_tpo_dscnto_crrccion	varchar2(3);
		v_cdgo_clnte				number;
		v_vlor_dbe					number;
		v_vlor_cncpto				number;
		v_vlor_dscnto				number := 0;
		v_nmro_dcmles				number;
        v_id_impsto                 number;

		v_error						exception;

	begin
		--Se consulta el tipo de descuento a aplicar para el formulario en ese periodo
		select      b.cdgo_tpo_dscnto_crrccion,
                    a.cdgo_clnte,
                    a.id_impsto
		into		v_cdgo_tpo_dscnto_crrccion,
					v_cdgo_clnte,
                    v_id_impsto
		from        gi_g_declaraciones          a
		inner join  gi_d_dclrcnes_vgncias_frmlr b   on  b.id_dclrcion_vgncia_frmlrio    =   a.id_dclrcion_vgncia_frmlrio
		where       a.id_dclrcion   =   p_id_dclrcion_crrccion;

		--Se consulta el número de decimales parametrizado por el cliente
		v_nmro_dcmles := to_number(pkg_gn_generalidades.fnc_cl_defniciones_cliente(p_cdgo_clnte 				=> v_cdgo_clnte,
																				   p_cdgo_dfncion_clnte_ctgria	=> 'GFN',
																				   p_cdgo_dfncion_clnte			=> 'RVD'));
                                                                                   
          --Busca la Definición del Impuesto        
            begin
                select vlor
                  into v_nmro_dcmles
                  from df_i_definiciones_impuesto
                 where cdgo_clnte           = v_cdgo_clnte
                   and id_impsto            = v_id_impsto
                   and cdgo_dfncn_impsto    = 'RVI';
            exception
                when others then
                    v_nmro_dcmles := to_number('-2');
            end;                                                                                   

		--Se valida si el tipo de descuento parametrizado para un declaración de corrección es de valor
		if (v_cdgo_tpo_dscnto_crrccion = 'V') then
			begin
				select  a.vlor_dbe
				into	v_vlor_dbe
				from    gi_g_dclrcnes_mvmnto_fnncro a
				where   a.id_dclrcion   =   p_id_dclrcion_crrccion
				and     a.id_cncpto     =   p_id_cncpto;
			exception
				when others then
					raise v_error;
			end;

			--Si el valor del concepto en la declaración inicial es menor al de la declaración de corrección
			--El descuento no se tiene cuenta
			if (v_vlor_dbe < p_vlor_cncpto) then
				raise v_error;
			end if;
		end if;

		--Se recorren los descuentos de la declaración inicial
		v_vlor_cncpto := p_vlor_cncpto;
		for c_dscntos in (select  a.id_dscnto_rgla,
								  a.prcntje_dscnto,
								  a.vlor_hber vlor_dscnto,
								  null id_cncpto_dscnto,
								  a.id_cncpto id_cncpto_dscnto_grpo
						  from    gi_g_dclrcnes_mvmnto_fnncro a
						  where   a.id_dclrcion       =   p_id_dclrcion_crrccion
						  and     a.id_cncpto_rlcnal  =   p_id_cncpto
						  and     a.cdgo_cncpto_tpo   =   'D'
						  order by a.prcntje_dscnto)
		loop
			--Se define el valor del descuento según la parametrización en el periodo de la declaración
			if (v_cdgo_tpo_dscnto_crrccion = 'V') then
				v_vlor_dscnto := c_dscntos.vlor_dscnto;
			elsif (v_cdgo_tpo_dscnto_crrccion = 'P') then
				v_vlor_dscnto := round(v_vlor_cncpto * c_dscntos.prcntje_dscnto, v_nmro_dcmles);
				v_vlor_cncpto := v_vlor_cncpto - v_vlor_dscnto;
			end if;
			v_dscnto.id_dscnto_rgla 		:= c_dscntos.id_dscnto_rgla;
			v_dscnto.prcntje_dscnto			:= c_dscntos.prcntje_dscnto;
			v_dscnto.vlor_dscnto			:= v_vlor_dscnto;
			v_dscnto.id_cncpto_dscnto		:= c_dscntos.id_cncpto_dscnto;
			v_dscnto.id_cncpto_dscnto_grpo	:= c_dscntos.id_cncpto_dscnto_grpo;

			pipe row(v_dscnto);
		end loop;
	exception
		when others then
			pkg_sg_log.prc_rg_log(v_cdgo_clnte, null, 'fnc_ca_vlor_dscnto_crrccion', 0, SQLERRM, 9);
			null;
	end fnc_ca_vlor_dscnto_crrccion;
