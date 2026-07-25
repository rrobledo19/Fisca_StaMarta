	--Procedimiento que presenta la declaracion
	--DCL300
	procedure prc_apl_declaracion	(
										p_cdgo_clnte		in	number,
										p_id_usrio			in	number,
										p_id_dclrcion		in	number,
										o_cdgo_rspsta		out number,
										o_mnsje_rspsta		out varchar2
									);
									

	--Procedimiento que presenta la declaracion
	--DCL300
	procedure prc_apl_declaracion	(
										p_cdgo_clnte		in	number,
										p_id_usrio			in	number,
										p_id_dclrcion		in	number,
										o_cdgo_rspsta		out number,
										o_mnsje_rspsta		out varchar2
									) as

		--Manejo de errores
		v_nl			number;
		v_cdgo_prcso	varchar2(6) := 'DCL300';
		v_prcdmnto		varchar2(200) := 'pkg_gi_declaraciones.prc_apl_declaracion';

		v_cdgo_dclrcion_estdo   varchar2(5);
		v_indcdor_adjntos		varchar2(1);
		v_tmnio_blob			number;
		v_vlor_pago             number;
		v_indcdor_prsntcion_web	varchar2(1);
        v_vlor_sldo_fvor        number :=0; 
	begin
		--Determinamos el nivel del Log de la UP
		v_nl := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte, null, v_prcdmnto);
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Proceso iniciado.', 1);
		o_cdgo_rspsta := 0;

		--Se valida la declaracion
		begin
			select  a.cdgo_dclrcion_estdo,
					a.vlor_pago,
					d.indcdor_prsntcion_web
			into    v_cdgo_dclrcion_estdo,
					v_vlor_pago,
					v_indcdor_prsntcion_web
			from    gi_g_declaraciones          a
			join    gi_d_dclrcnes_vgncias_frmlr b   on  b.id_dclrcion_vgncia_frmlrio    =   a.id_dclrcion_vgncia_frmlrio
			join    gi_d_dclrcnes_tpos_vgncias  c   on  c.id_dclrcion_tpo_vgncia        =   b.id_dclrcion_tpo_vgncia
			join    gi_d_declaraciones_tipo     d   on  d.id_dclrcn_tpo                 =   c.id_dclrcn_tpo
			where   a.id_dclrcion           =   p_id_dclrcion;
		exception
			when others then
				o_cdgo_rspsta	:= 1;
				o_mnsje_rspsta := '<details>' ||  
										'<summary>No se pudo validar la declaración, por favor intente nuevamente.</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										'<p>' || sqlerrm || '.</p>' ||
										'<p>' || o_mnsje_rspsta || '.</p>' ||
								  '</details>';
				return;
		end;

		--Se valida el estado de la declaracion
		if (v_cdgo_dclrcion_estdo <> 'AUT') then
			o_cdgo_rspsta	:= 2;
			o_mnsje_rspsta := '<details>' ||  
									'<summary>La declaración no se encuentra en estado Autorizada, por este motivo no puede ser presentada.</summary>' ||
									'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
									'<p>' || sqlerrm || '.</p>' ||
									'<p>' || o_mnsje_rspsta || '.</p>' ||
							  '</details>';
			return;
		end if;

		--Se valida si hay archivos adjuntos
		begin
			pkg_gi_declaraciones.prc_vl_declrcnes_adjnto	(
																p_cdgo_clnte		=>	p_cdgo_clnte,
																p_id_dclrcion		=>	p_id_dclrcion,
																o_cdgo_rspsta		=>	o_cdgo_rspsta,
																o_mnsje_rspsta		=>	o_mnsje_rspsta
															);

			if (o_cdgo_rspsta <> 0) then
				return;
			end if;
		exception
			when others then
				o_cdgo_rspsta	:= 3;
				o_mnsje_rspsta := '<details>' ||  
										'<summary>No se pudo validar si declaración requiere adjuntos, por este motivo no puede ser presentada.</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										'<p>' || sqlerrm || '.</p>' ||
										'<p>' || o_mnsje_rspsta || '.</p>' ||
								  '</details>';
				return;
		end;

		--Validar si permite presentacion web
		if (v_indcdor_prsntcion_web <> 'S') then
			o_cdgo_rspsta := 4;
			o_mnsje_rspsta := '<details>' ||  
									'<summary>La declaración no admite presentación web, por favor descargarla y hacer la presentación física.</summary>' ||
									'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
									'<p>' || sqlerrm || '.</p>' ||
									'<p>' || o_mnsje_rspsta || '.</p>' ||
							  '</details>';
			return;
		end if;

		--Up Para Actualizar el Estado de la Declaracion - Presentada
		begin
			pkg_gi_declaraciones.prc_ac_declaracion_estado  (
																p_cdgo_clnte          => p_cdgo_clnte,
																p_id_dclrcion         => p_id_dclrcion,
																p_cdgo_dclrcion_estdo => 'PRS',
																p_fcha                => systimestamp,
																o_cdgo_rspsta         => o_cdgo_rspsta,
																o_mnsje_rspsta        => o_mnsje_rspsta
															);

			if (o_cdgo_rspsta <> 0) then
				rollback;
				o_cdgo_rspsta	:= 5;
				o_mnsje_rspsta := '<details>' ||  
										'<summary>La declaración no pudo ser presentada, por favor intente nuevamente.</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										'<p>' || sqlerrm || '.</p>' ||
										'<p>' || o_mnsje_rspsta || '.</p>' ||
								  '</details>';
				return;
			end if;
		exception
			when others then
				rollback;
				o_cdgo_rspsta := 6;
				o_mnsje_rspsta := '<details>' ||  
										'<summary>La declaración no pudo ser presentada, por favor intente nuevamente.</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										'<p>' || sqlerrm || '.</p>' ||
										'<p>' || o_mnsje_rspsta || '.</p>' ||
								  '</details>';
				return;
		end;

		--Se valida el valor de la declaracion
		if (v_vlor_pago = 0) then --Si es igual a cero se hace la presentacion automaticamente
			begin
				  pkg_gi_declaraciones_utlddes.prc_ap_declaracion(p_cdgo_clnte   => p_cdgo_clnte,
                                                        p_id_usrio     => p_id_usrio,
                                                        p_id_dclrcion  => p_id_dclrcion,
                                                        o_vlor_sldo_fvor => v_vlor_sldo_fvor,
                                                        o_cdgo_rspsta  => o_cdgo_rspsta,
                                                        o_mnsje_rspsta => o_mnsje_rspsta);
				if (o_cdgo_rspsta <> 0) then
					rollback;
					o_cdgo_rspsta := 7;
					o_mnsje_rspsta := '<details>' ||  
										'<summary>La declaración no pudo ser presentada, por favor intente nuevamente.</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										'<p>' || sqlerrm || '.</p>' ||
										'<p>' || o_mnsje_rspsta || '.</p>' ||
								  '</details>';
					return;
				end if;
			exception
				when others then --Si es mayor que cero debe redireccionar a 
					rollback;
					o_cdgo_rspsta := 8;
					o_mnsje_rspsta := '<details>' ||  
										'<summary>La declaración no pudo ser presentada, por favor intente nuevamente.</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										'<p>' || sqlerrm || '.</p>' ||
										'<p>' || o_mnsje_rspsta || '.</p>' ||
								  '</details>';
					return;
			end;

		elsif (v_vlor_pago > 0) then --Si es mayor que cero se hace la presentacion automaticamente
			rollback;
			o_cdgo_rspsta := 9;
			o_mnsje_rspsta := '<details>' ||  
								'<summary>La declaración no pudo ser presentada, todo el proceso se hará automáticamente una vez hecho el pago.</summary>' ||
								'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
								'<p>' || sqlerrm || '.</p>' ||
								'<p>' || o_mnsje_rspsta || '.</p>' ||
						  '</details>';
			return;
		else
			rollback;
			o_cdgo_rspsta := 10;
			o_mnsje_rspsta := '<details>' ||  
								'<summary>La declaración tiene un valor a pagar errado, por favor gestione una nuevamente, si el problema persiste comuníquese con la administración.</summary>' ||
								'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
								'<p>' || sqlerrm || '.</p>' ||
								'<p>' || o_mnsje_rspsta || '.</p>' ||
						  '</details>';
			return;
		end if;

		commit;
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Proceso finalizado.', 1);
	end prc_apl_declaracion;
    