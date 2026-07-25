 --Procedimiento que registra las declaraciones de anticipo para el impuesto de delineación Urbana.
    -- Para las declaraciones final o pago se pueden registrar declaraciones de anticipo o reconocimiento
    -- Por el cual se debera registrar y controlar para que solo sean aplicada una vez.
    -- Creado: Luis Ariza
    -- Fecha:  24/10/2024
    procedure prc_rg_declaracion_anticipo( p_cdgo_clnte                 in number,
                                           p_id_dclrcion                in number,
                                           p_id_dclrcion_atrbto         in number ,
                                           p_vlor_dclrcion_atrbto       in number ,
                                           o_cdgo_rspsta                out number,
                                           o_mnsje_rspsta               out varchar2);
                                           
                                           
	--Procedimiento que registra las declaraciones de anticipo para el impuesto de delineación Urbana.
    -- Para las declaraciones final o pago se pueden registrar declaraciones de anticipo o reconocimiento
    -- Por el cual se debera registrar y controlar para que solo sean aplicada una vez.
    -- Creado: Luis Ariza
    -- Fecha:  24/10/2024
	procedure prc_rg_declaracion_anticipo( p_cdgo_clnte                 in number,
                                           p_id_dclrcion                in number,
                                           p_id_dclrcion_atrbto         in number,  
                                           p_vlor_dclrcion_atrbto       in number,                                           
                                           o_cdgo_rspsta                out number,
                                           o_mnsje_rspsta               out varchar2) as
		v_nl         number;
		v_prcdmnto   varchar2(200) := 'pkg_gi_declaraciones.prc_rg_declaracion_anticipo'; 
		v_gi_g_declaraciones_detalle      gi_g_declaraciones_detalle%rowtype ;
		v_vlro_pgo      number;
    
    begin
        v_nl := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte, null, v_prcdmnto);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, 'Proceso iniciado', 6);
        o_cdgo_rspsta := 0;
        
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, 'p_id_dclrcion =>' || p_id_dclrcion 
                                                                 || '- p_id_frmlrio_rgion_atrbto' || p_id_dclrcion_atrbto
                                                                 || '- p_vlor_dclrcion_atrbto' || p_vlor_dclrcion_atrbto, 1);
        begin
            for c_anticipos in (select  id_dclrcion,
                                        id_frmlrio_rgion,
                                        fla,
                                        orden,
                                        vlor,
                                        vlor_dsplay
                                from gi_g_declaraciones_detalle a
                                where a.id_dclrcion = p_id_dclrcion
                                and a.id_frmlrio_rgion_atrbto = p_id_dclrcion_atrbto 
                                and vlor is not null ) loop
                                
               begin
                    select  to_number(b.vlor)
                    into    v_vlro_pgo
                    from gi_g_declaraciones_detalle b
                    where b.id_dclrcion = p_id_dclrcion
                    and b.id_frmlrio_rgion_atrbto = p_vlor_dclrcion_atrbto
                    and b.fla = c_anticipos.fla;
                                
                exception 
                    when no_data_found  then
                         o_cdgo_rspsta  := 1;
                         o_mnsje_rspsta := '<details>' ||
                                    '<summary> No se encontró la homologación del atributo , RGN'||c_anticipos.id_frmlrio_rgion||'ATR'||p_vlor_dclrcion_atrbto||'FLA'||c_anticipos.fla||
                                    'por favor intente nuevamente.' ||
                                    o_mnsje_rspsta || '</summary>' || '<p>' ||
                                    ' Error: ' || sqlerrm || '.</p>' ||
                                    '</details>';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
                    when    others      then
                         o_cdgo_rspsta  := 1;
                         o_mnsje_rspsta := '<details>' ||
                                    '<summary> Error al consultar la homologación del atributo , RGN'||c_anticipos.id_frmlrio_rgion||'ATR'||p_vlor_dclrcion_atrbto||'FLA'||c_anticipos.fla||
                                    'por favor intente nuevamente.' ||
                                    o_mnsje_rspsta || '</summary>' || '<p>' ||
                                    ' Error: ' || sqlerrm || '.</p>' ||
                                    '</details>';
                        pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
                    
                end;
            
            
            --Se inserta el detalle de declaraciones temporales
              begin
              
                insert into gi_g_declaraciones_anticipo
                  (id_dclrcion,
                   id_dclrcion_rgstrda,
                   dscrpcion,
                   vlro_pgo,
                   aplcdo,
                   fla
                   )
                values
                  (p_id_dclrcion,
                   to_number(c_anticipos.vlor),
                   c_anticipos.vlor_dsplay,
                   v_vlro_pgo,
                   'N',
                   c_anticipos.fla
                   );
              exception
                when others then
                  rollback;
                  o_cdgo_rspsta  := 2;
                  o_mnsje_rspsta := '<details>' ||
                                    '<summary>No se pudo registrar las declaraciones de anticipos, ' ||
                                    'por favor intente nuevamente.' ||
                                    o_mnsje_rspsta || '</summary>' || '<p>' ||
                                    ' Error: ' || sqlerrm || '.</p>' ||
                                    '</details>';
                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
               
                  return;
              end;
            end loop;
        exception
            when no_data_found  then
                 o_cdgo_rspsta  := 1;
                         o_mnsje_rspsta := '<details>' ||
                                    '<summary> No se encontraron declaraciones de anticipo para la declaración '||p_id_dclrcion||
                                    'por favor intente nuevamente.' ||
                                    o_mnsje_rspsta || '</summary>' || '<p>' ||
                                    ' Error: ' || sqlerrm || '.</p>' ||
                                    '</details>';
                
            when    others      then
                o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := o_cdgo_rspsta ||
                              ' Error al consultar el detalle de la declaración para registrar las declaraciones de anticipo';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, o_mnsje_rspsta, 2);
            --  pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, sqlerrm, 2);
                return;
        end ;                            
                                               
    end prc_rg_declaracion_anticipo;  
