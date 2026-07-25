	--Procedimiento que actualiza el estado de la declaracion
	--DCL240
	procedure prc_rg_dclrcion_mvmnto_fnncro(p_cdgo_clnte   in number,
                                          p_id_dclrcion  in number,
                                          p_idntfccion   in varchar2,
                                          p_indcdor_pgo  in varchar2 default null,
                                          o_cdgo_rspsta  out number,
                                          o_mnsje_rspsta out varchar2);
										  
	--Procedimiento que actualiza el estado de la declaracion
	--DCL240
	procedure prc_rg_dclrcion_mvmnto_fnncro		(p_cdgo_clnte			in	number,
												 p_id_dclrcion			in	number,
												 p_idntfccion			in	varchar2,
                                                 p_indcdor_pgo          in  varchar2 default null,
												 o_cdgo_rspsta			out number,
												 o_mnsje_rspsta			out varchar2) as

	  --Manejo de errores
	  v_nl       	number;
	  v_cdgo_prcso	varchar2(6) := 'DCL240';
	  v_prcdmnto 	varchar2(200) := 'pkg_gi_declaraciones.prc_rg_dclrcion_mvmnto_fnncro';

	  v_cdgo_dclrcion_estdo		varchar2(3);
	  v_id_dclrcion_crrccion	number;
	  v_insert      			varchar2(4000);
	  v_vlor_cncpto				number;
	  v_dscnto 					number;

	begin
		--Determinamos el nivel del Log de la UPv
		v_nl := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte, null, v_prcdmnto);
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Proceso iniciado.', 1);
		o_cdgo_rspsta :=	0;

		--Se valida si existe la declaración
		begin
			select  a.cdgo_dclrcion_estdo,
                    a.id_dclrcion_crrccion
			into	v_cdgo_dclrcion_estdo,
					v_id_dclrcion_crrccion
			from    gi_g_declaraciones  a
			where   a.id_dclrcion   =   p_id_dclrcion;
			exception
				when others then
					o_cdgo_rspsta	:= 1;
					o_mnsje_rspsta := '<details>' ||  
											'<summary>La declaración no existe, ' ||
											'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
											'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
											--'<br><p>' || sqlerrm || '.</p>' ||
									  '</details>';
					pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
					pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
					return;
		end;

		--Se valida el estado de la declaración
		if (v_cdgo_dclrcion_estdo not in ('RLA', 'PRS') and p_indcdor_pgo is null) then
			o_cdgo_rspsta	:= 2;
			o_mnsje_rspsta := '<details>' ||  
									'<summary>El estado de la declaración no permite actualizar información financiera, ' ||
									'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
									'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
									--'<br><p>' || sqlerrm || '.</p>' ||
							  '</details>';
			pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
			pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
			return;
		end if;

		--Se eliminan los datos financieros actuales en la tabla de declaraciones
		begin
			delete  gi_g_dclrcnes_mvmnto_fnncro a
			where   a.id_dclrcion = p_id_dclrcion;
		exception
			when others then
				rollback;
				o_cdgo_rspsta	:= 3;
				o_mnsje_rspsta := '<details>' ||  
										'<summary>Los datos financieros actuales de la declaración no han podido ser eliminados, ' ||
										'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										--'<br><p>' || sqlerrm || '.</p>' ||
								  '</details>';
				pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
				pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
				return;
		end;

		--Se recorren los conceptos de la declaración
		begin
			for c_prueba in (select     b.fcha_prsntcion_pryctda,
										b.fcha_prsntcion,
										b.id_dclrcion_vgncia_frmlrio,
										c.id_cncpto,
                                        c.id_impsto_acto_cncpto,
										c.cdgo_cncpto_tpo,
										decode(c.cdgo_cncpto_tpo, 'DBT', 'vlor_dbe', 'CRD', 'vlor_hber') clmna_vlor,
										a.vlor,
										c.ctgria_cncpto,
										c.id_cncpto_rlcnal,
										a.id_frmlrio_rgion,
										a.id_frmlrio_rgion_atrbto,
										a.fla
							from        gi_g_declaraciones_detalle      a
							inner join  gi_g_declaraciones              b   on  b.id_dclrcion                   =   a.id_dclrcion
							inner join  v_gi_d_declaraciones_concepto   c   on  c.id_dclrcion_vgncia_frmlrio    =   b.id_dclrcion_vgncia_frmlrio
																			and c.id_frmlrio_rgion_atrbto       =   a.id_frmlrio_rgion_atrbto
																			and c.fla                           =   a.fla
							where       b.id_dclrcion   =   p_id_dclrcion
							order by    decode(c.ctgria_cncpto, 'C', 1, 'I', 2, 3))
			loop
				--Se registran los conceptos de capital e interés
				if (c_prueba.ctgria_cncpto in ('C', 'I') and to_number(c_prueba.vlor) >= 0) then --modificado
					v_insert := 'insert into gi_g_dclrcnes_mvmnto_fnncro (id_dclrcion, ' ||
																		 'id_cncpto, ' ||
																		 'id_impsto_acto_cncpto, ' ||
																		 c_prueba.clmna_vlor || ', ' ||
																		 'cdgo_cncpto_tpo, ' ||
																		 'id_cncpto_rlcnal, ' ||
																		 'id_frmlrio_rgion, ' ||
																		 'id_frmlrio_rgion_atrbto, ' ||
																		 'fla) ' ||
																 'values (''' || p_id_dclrcion || ''', ' ||
																		  '''' ||c_prueba.id_cncpto || ''', ' ||
																		  '''' ||c_prueba.id_impsto_acto_cncpto || ''', ' ||
																		  '''' ||c_prueba.vlor || ''', ' ||
																		  '''' ||c_prueba.ctgria_cncpto || ''', ' ||
																		  '''' ||c_prueba.id_cncpto_rlcnal || ''', ' ||
																		  '''' ||c_prueba.id_frmlrio_rgion || ''', ' ||
																		  '''' ||c_prueba.id_frmlrio_rgion_atrbto || ''', ' ||
																		  '''' ||c_prueba.fla || ''')';
					begin
						execute immediate v_insert;
					exception
						when others then
							rollback;
							o_cdgo_rspsta	:= 4;
							o_mnsje_rspsta := '<details>' ||  
													'<summary>No pudo ser actualizado un concepto capital de la declaración, ' ||
													'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
													'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
													--'<br><p>' || sqlerrm || '.</p>' ||
											  '</details>';
							pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
							pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
							return;
					end;
				--Se registran los conceptos de descuento
				elsif (c_prueba.ctgria_cncpto = 'D') then
					v_vlor_cncpto := 0;
					v_dscnto	  := 0;

					if	(
							(v_id_dclrcion_crrccion is null and trunc(c_prueba.fcha_prsntcion) <= trunc(c_prueba.fcha_prsntcion_pryctda) and to_number(c_prueba.vlor) > 0)
							or
							(v_id_dclrcion_crrccion is not null)
						) then
						--Se identifica el valor del concepto relacional
						begin
							select  a.vlor_dbe
							into    v_vlor_cncpto
							from    gi_g_dclrcnes_mvmnto_fnncro a
							where   a.id_dclrcion   =   p_id_dclrcion
							and     a.id_cncpto     =   c_prueba.id_cncpto_rlcnal;
						exception
							when no_data_found then
								null;
							when others then
								rollback;
								o_cdgo_rspsta	:= 5;
								o_mnsje_rspsta := '<details>' ||  
														'<summary>No pudo ser validado un concepto de descuento en la declaración, ' ||
														'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
														'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
														--'<br><p>' || sqlerrm || '.</p>' ||
												  '</details>';
								pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
								pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
								return;
						end;

						--Se valida la fecha de presentación de la declaración
						if (c_prueba.fcha_prsntcion_pryctda is null) then
							rollback;
							o_cdgo_rspsta	:= 6;
							o_mnsje_rspsta := '<details>' ||  
													'<summary>La fecha de presentación se encuentra nula, ' ||
													'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
													'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
													--'<br><p>' || sqlerrm || '.</p>' ||
											  '</details>';
							pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
							pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
							return;
						end if;
						--Se validan y recorren los conceptos de descuentos relacionados a un concepto en la declaracion
						begin
							for c_dscntos in (select  a.id_dscnto_rgla,
													  a.prcntje_dscnto,
													  a.vlor_dscnto,
													  a.id_cncpto_dscnto_grpo
											  from    table(pkg_gi_declaraciones.fnc_co_valor_descuento(p_id_dclrcion_vgncia_frmlrio    => c_prueba.id_dclrcion_vgncia_frmlrio,
																										p_id_dclrcion_crrccion			=> v_id_dclrcion_crrccion,
																										p_id_cncpto                     => c_prueba.id_cncpto_rlcnal,
																										p_vlor_cncpto                   => v_vlor_cncpto,
																										p_idntfccion                    => p_idntfccion,
																										p_fcha_pryccion                 => to_char(c_prueba.fcha_prsntcion_pryctda, 'dd/mm/yyyy'))) a)
							loop
								v_insert := 'insert into gi_g_dclrcnes_mvmnto_fnncro (id_dclrcion, ' ||
																					 'id_cncpto, ' ||
																					 'id_impsto_acto_cncpto, ' ||
																					 c_prueba.clmna_vlor || ', ' ||
																					 'cdgo_cncpto_tpo, ' ||
																					 'id_cncpto_rlcnal, ' ||
																					 'id_dscnto_rgla, ' ||
																					 'prcntje_dscnto, ' ||
																					 'id_frmlrio_rgion, ' ||
																					 'id_frmlrio_rgion_atrbto, ' ||
																					 'fla) ' ||
																			 'values (''' || p_id_dclrcion || ''', ' ||
																					  '''' ||c_dscntos.id_cncpto_dscnto_grpo || ''', ' ||
																					  '''' ||c_prueba.id_impsto_acto_cncpto || ''', ' ||
																					  --'''' ||c_dscntos.vlor_dscnto || ''', ' ||
																					  '''' ||to_number(c_prueba.vlor) || ''', ' ||
																					  '''' ||c_prueba.ctgria_cncpto || ''', ' ||
																					  '''' ||c_prueba.id_cncpto_rlcnal || ''', ' ||
																					  '''' ||c_dscntos.id_dscnto_rgla || ''', ' ||
																					  '''' ||c_dscntos.prcntje_dscnto || ''', ' ||
																					  '''' ||c_prueba.id_frmlrio_rgion || ''', ' ||
																					  '''' ||c_prueba.id_frmlrio_rgion_atrbto || ''', ' ||
																					  '''' ||c_prueba.fla || ''')';
								begin
									execute immediate v_insert;
								exception
									when others then
										rollback;
										o_cdgo_rspsta	:= 7;
										o_mnsje_rspsta := '<details>' ||  
																'<summary>No pudo ser actualizado un concepto de descuento en la declaración, ' ||
																'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
																'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
																--'<br><p>' || sqlerrm || '.</p>' ||
														  '</details>';
										pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
										pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
										return;
								end;
							end loop;
						exception
							when others then
								rollback;
								o_cdgo_rspsta	:= 8;
								o_mnsje_rspsta := '<details>' ||  
														'<summary>Los conceptos de descuentos en la declaración no han podido ser identificados, ' ||
														'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
														'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
														--'<br><p>' || sqlerrm || '.</p>' ||
												  '</details>';
								pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
								pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
								return;
						end;

						--Se valida que el descuento a nivel de formulario es el mismo calculado 
						--para el registro en movimientos financieros de declaraciones
						begin
							select  sum(a.vlor_hber)
							into	v_dscnto
							from    gi_g_dclrcnes_mvmnto_fnncro a
							where   a.id_dclrcion       =   p_id_dclrcion
							and     a.id_cncpto_rlcnal  =   c_prueba.id_cncpto_rlcnal
							and     a.cdgo_cncpto_tpo   =   'D';
						exception
							when others then
								rollback;
								o_cdgo_rspsta	:= 9;
								o_mnsje_rspsta := '<details>' ||  
														'<summary>No pudo ser identificado el valor de descuento en uno de los conceptos en la declaración, ' ||
														'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
														'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
														--'<br><p>' || sqlerrm || '.</p>' ||
												  '</details>';
								pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
								pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
								return;
						end;

						if (v_dscnto <> to_number(c_prueba.vlor)) then
							rollback;
							o_cdgo_rspsta	:= 10;
							o_mnsje_rspsta := '<details>' ||  
													'<summary>El valor de los descuentos en la declaración no pudo ser validado, ' ||
													'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
													'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
													--'<br><p>' || sqlerrm || '.</p>' ||
											  '</details>';
							pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
							pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
							return;
						end if;
					end if;
				end if;
			end loop;
		exception
			when others then
				rollback;
				o_cdgo_rspsta	:= 11;
				o_mnsje_rspsta := '<details>' ||  
										'<summary>Los conceptos en la declaración no han podido ser identificados, ' ||
										'por favor intente nuevamente. '||o_mnsje_rspsta || '</summary>' ||
										'<p>' || 'Para mas información consultar el código ' || v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
										--'<br><p>' || sqlerrm || '.</p>' ||
								  '</details>';
				pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, o_mnsje_rspsta, 2);
				pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, sqlerrm, 2);
				return;
		end;		
		pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, v_prcdmnto,  v_nl, 'Proceso terminado.', 1);
	end prc_rg_dclrcion_mvmnto_fnncro;
