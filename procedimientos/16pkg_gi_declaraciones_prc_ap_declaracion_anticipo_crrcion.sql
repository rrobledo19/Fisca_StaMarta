	--Procedimiento que aplica las declaraciones de anticipo para el impuesto de delineación Urbana.
    -- Para las declaraciones final o pago de corección se pueden desvincular las declaraciones de 
	-- anticipo registradas y aplicadas en la declaración inicial
    -- Por el cual se debera actualizar y controlar para que esten asociadas a la nueva corrección o queden en estado no aplicado para 
	--poder usarse en otra declaración final o pago.
    -- Creado: Luis Ariza
    -- Fecha:  24/10/2024
    procedure prc_ap_declaracion_anticipo_crrcion( p_cdgo_clnte                 in number,
                                           p_id_dclrcion                in number,
                                           p_id_dclrcion_atrbto         in number ,
                                           p_vlor_dclrcion_atrbto       in number default null ,
                                           o_cdgo_rspsta                out number,
                                           o_mnsje_rspsta               out varchar2);
                                           
                                           

	procedure prc_ap_declaracion_anticipo_crrcion(   p_cdgo_clnte                 in number,
                                                   p_id_dclrcion                in number,
                                                   p_id_dclrcion_atrbto         in number,  
                                                   p_vlor_dclrcion_atrbto       in number default null,                                           
                                                   o_cdgo_rspsta                out number,
                                                   o_mnsje_rspsta               out varchar2) as
    v_nl         number;
    v_prcdmnto   varchar2(200) := 'pkg_gi_declaraciones.prc_ap_declaracion_anticipo_crrcion'; 
    v_gi_g_declaraciones_detalle      gi_g_declaraciones_detalle%rowtype ;
    v_vlro_pgo      number;
    v_id_dclrcion_crrccion   number;
    begin
        v_nl := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte, null, v_prcdmnto);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, 'Proceso iniciado', 6);
        o_cdgo_rspsta := 0;
        
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_prcdmnto, v_nl, 'p_id_dclrcion =>' || p_id_dclrcion 
                                                                 || '- p_id_frmlrio_rgion_atrbto' || p_id_dclrcion_atrbto
                                                                 || '- p_vlor_dclrcion_atrbto' || p_vlor_dclrcion_atrbto, 1);
        begin
            select  a.id_dclrcion_crrccion
            into    v_id_dclrcion_crrccion
            from gi_g_declaraciones a
            where a.id_dclrcion = p_id_dclrcion;
        exception
            when no_data_found  then
              o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := '<details>' ||
                            '<summary> No se encontró una declaración de corrección para el ID declaración: '||p_id_dclrcion||
                            o_mnsje_rspsta || '</summary>' || '<p>' ||
                            ' Error: ' || sqlerrm || '.</p>' ||
                            '</details>';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
                return;
            when    others      then
                o_cdgo_rspsta  := 2;
                o_mnsje_rspsta := '<details>' ||
                            '<summary> Error al consultar la declaración de corrección para el ID declaración: '||p_id_dclrcion||
                            o_mnsje_rspsta || '</summary>' || '<p>' ||
                            ' Error: ' || sqlerrm || '.</p>' ||
                            '</details>';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
        end;
    
        
        begin
            update gi_g_declaraciones_anticipo a 
            set a.aplcdo = 'N'                  
            where a.id_dclrcion = v_id_dclrcion_crrccion;  
        exception
            
            when no_data_found  then
              o_cdgo_rspsta  := 3;
                o_mnsje_rspsta := '<details>' ||
                            '<summary> No se encontró una declaración de corrección para el ID declaración: '||p_id_dclrcion||
                            o_mnsje_rspsta || '</summary>' || '<p>' ||
                            ' Error: ' || sqlerrm || '.</p>' ||
                            '</details>';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
                return;
            when    others      then
             o_cdgo_rspsta  := 4;
                         o_mnsje_rspsta := '<details>' ||
                                    '<summary> Error al intentar acutalizar el estado de los anticipos registrados a  la declaración id # ' ||p_id_dclrcion||
                                    o_mnsje_rspsta || '</summary>' || '<p>' ||
                                    ' Error: ' || sqlerrm || '.</p>' ||
                                    '</details>';
                    pkg_sg_log.prc_rg_log(p_cdgo_clnte,  null, v_prcdmnto, v_nl,  o_mnsje_rspsta,  3);
        end;
        
        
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
                    update gi_g_declaraciones_anticipo a 
                    set a.id_dclrcion = p_id_dclrcion,
                    a.aplcdo = 'S'                  
                    where a.id_dclrcion_rgstrda = to_number(c_anticipos.vlor);  
                                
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
                                               
    end prc_ap_declaracion_anticipo_crrcion;  
   