	--Procedimiento que actualiza el estado de la declaracion
	--DCL230
	procedure prc_ac_declaracion_estado			(p_cdgo_clnte			in	number,
												 p_id_dclrcion			in	number,
												 p_cdgo_dclrcion_estdo	in	varchar2,
												 p_fcha					in	timestamp,
												 p_id_rcdo				in	number default null,
												 p_id_usrio_aplccion	in	number default null,
												 o_cdgo_rspsta			out number,
												 o_mnsje_rspsta			out varchar2);
                                           
                                           

 --Procedimiento que actualiza el estado de la declaracion
	--DCL230
     
  procedure prc_ac_declaracion_estado(p_cdgo_clnte          in number,
                                      p_id_dclrcion         in number,
                                      p_cdgo_dclrcion_estdo in varchar2,
                                      p_fcha                in timestamp,
                                      p_id_rcdo             in number default null,
                                      p_id_usrio_aplccion   in number default null,
                                      o_cdgo_rspsta         out number,
                                      o_mnsje_rspsta        out varchar2) as
    --Manejo de errores
    v_nl         number;
    v_cdgo_prcso varchar2(6) := 'DCL230';
    v_prcdmnto   varchar2(200) := 'pkg_gi_declaraciones.prc_ac_declaracion_estado';
  
    v_cdgo_dclrcion_estdo          varchar2(3);
    v_id_dclrcion_crrccion         number;
    v_cdgo_dclrcion_crrccion_estdo varchar2(3);
    v_idntfccion_sjto              varchar2(100);
  begin
    --Determinamos el nivel del Log de la UPv
    v_nl := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte, null, v_prcdmnto);
    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                          null,
                          v_prcdmnto,
                          v_nl,
                          'Proceso iniciado.',
                          1);
    o_cdgo_rspsta := 0;
  
    --Se consulta el estado actual de la declaracion
    begin
      select a.cdgo_dclrcion_estdo, a.id_dclrcion_crrccion
        into v_cdgo_dclrcion_estdo, v_id_dclrcion_crrccion
        from gi_g_declaraciones a
        
       where a.id_dclrcion = p_id_dclrcion;
    exception
      when others then
        o_cdgo_rspsta  := 1;
        o_mnsje_rspsta := '<details>' ||
                          '<summary>La declaracion no pudo ser consultada, ' ||
                          'por favor intente nuevamente. ' ||
                          o_mnsje_rspsta || '</summary>' || '<p>' ||
                          'Para mas informacion consultar el codigo ' ||
                          v_cdgo_prcso || '-' || o_cdgo_rspsta || '.</p>' ||
                         --'<br><p>' || sqlerrm || '.</p>' ||
                          '</details>';
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              v_prcdmnto,
                              v_nl,
                              o_mnsje_rspsta,
                              2);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              v_prcdmnto,
                              v_nl,
                              sqlerrm,
                              2);
        return;
    end;
  
    --Se determina la actualizacion del estado de la declaracion segun el parametro
    begin
      case p_cdgo_dclrcion_estdo
        when 'AUT' then
          --Se define el estado de la declaracion a ser impresa
          --Se valida que la declaracion se encuentre autorizada
          if (v_cdgo_dclrcion_estdo <> 'REG') then
            o_cdgo_rspsta  := 2;
            o_mnsje_rspsta := '<details>' ||
                              '<summary>El estado de la declaracion es diferente a registrado, ' ||
                              'por este motivo no puede ser actualizado su estado, ' ||
                              'por favor intente nuevamente. ' ||
                              o_mnsje_rspsta || '</summary>' || '<p>' ||
                              'Para mas informacion consultar el codigo ' ||
                              v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                              '.</p>' ||
                             --'<br><p>' || sqlerrm || '.</p>' ||
                              '</details>';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  o_mnsje_rspsta,
                                  2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  sqlerrm,
                                  2);
            return;
          end if;
        
          --Se actualiza el estado de la declaracion
          begin
            update gi_g_declaraciones a
               set a.cdgo_dclrcion_estdo = p_cdgo_dclrcion_estdo
			   ,a.fcha_autrzcion     =   p_fcha									   
             where a.id_dclrcion = p_id_dclrcion;
          exception
            when others then
              o_cdgo_rspsta  := 3;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
          
        when 'PPF' then
          --Se define el estado de la declaracion a ser impresa
          --Se valida que la declaracion se encuentre autorizada
          if (v_cdgo_dclrcion_estdo <> 'REG') then
            o_cdgo_rspsta  := 2;
            o_mnsje_rspsta := '<details>' ||
                              '<summary>El estado de la declaracion es diferente a registrado, ' ||
                              'por este motivo no puede ser actualizado su estado, ' ||
                              'por favor intente nuevamente. ' ||
                              o_mnsje_rspsta || '</summary>' || '<p>' ||
                              'Para mas informacion consultar el codigo ' ||
                              v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                              '.</p>' ||
                             --'<br><p>' || sqlerrm || '.</p>' ||
                              '</details>';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  o_mnsje_rspsta,
                                  2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  sqlerrm,
                                  2);
            return;
          end if;
        
          --Se actualiza el estado de la declaracion
          begin
            update gi_g_declaraciones a
               set a.cdgo_dclrcion_estdo = p_cdgo_dclrcion_estdo
             where a.id_dclrcion = p_id_dclrcion;
          exception
            when others then
              o_cdgo_rspsta  := 3;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
                    
        when 'PRS' then
          --Se define el estado de la declaracion a ser presentada
          --Se valida que la declaracion se encuentre autorizada o imprimida
          if (v_cdgo_dclrcion_estdo <> 'AUT') then
            --Se valida si el estado de la declaracion es presentada PRS
            --En caso de serlo el mensaje de respuesta sera 1000
            if (v_cdgo_dclrcion_estdo = 'PRS') then
              o_cdgo_rspsta  := 1000;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion ya se encuentra en estado presentada, ' ||
                                'no se ha actualizado el estado. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
            else
              o_cdgo_rspsta  := 4;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no ha sido autorizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
            end if;
          
          end if;
          if v_cdgo_dclrcion_estdo = 'REG' then
            --autorizar la declaracion
            update gi_g_declaraciones a
               set a.cdgo_dclrcion_estdo = p_cdgo_dclrcion_estdo
             where a.id_dclrcion = p_id_dclrcion;
          end if;
        
          --Se valida si es una declaracion de correccion
          if (v_id_dclrcion_crrccion is not null) then
            --Se consulta el estado de la declaracion inicial
            begin
              select a.cdgo_dclrcion_estdo
                into v_cdgo_dclrcion_crrccion_estdo
                from gi_g_declaraciones a
               where a.id_dclrcion = v_id_dclrcion_crrccion;
            exception
              when others then
                o_cdgo_rspsta  := 5;
                o_mnsje_rspsta := '<details>' ||
                                  '<summary>No se pudo consultar la declaracion de correccion no existe, ' ||
                                  'por favor intente nuevamente. ' ||
                                  o_mnsje_rspsta || '</summary>' || '<p>' ||
                                  'Para mas informacion consultar el codigo ' ||
                                  v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                  '.</p>' ||
                                 --'<br><p>' || sqlerrm || '.</p>' ||
                                  '</details>';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      v_prcdmnto,
                                      v_nl,
                                      o_mnsje_rspsta,
                                      2);
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      v_prcdmnto,
                                      v_nl,
                                      sqlerrm,
                                      2);
                return;
            end;
          
            --Se valida y actualiza el estado de la declaracion inicial
            if (v_cdgo_dclrcion_crrccion_estdo in ('APL', 'PRS')) then
              begin
                update gi_g_declaraciones a
                   set a.cdgo_dclrcion_estdo = 'COR'
                 where a.id_dclrcion = v_id_dclrcion_crrccion;
              exception
                when others then
                  o_cdgo_rspsta  := 6;
                  o_mnsje_rspsta := '<details>' ||
                                    '<summary>No se pudo actualizar la declaracion de correccion no existe, ' ||
                                    'por favor intente nuevamente. ' ||
                                    o_mnsje_rspsta || '</summary>' || '<p>' ||
                                    'Para mas informacion consultar el codigo ' ||
                                    v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                    '.</p>' ||
                                   --'<br><p>' || sqlerrm || '.</p>' ||
                                    '</details>';
                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                        null,
                                        v_prcdmnto,
                                        v_nl,
                                        o_mnsje_rspsta,
                                        2);
                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                        null,
                                        v_prcdmnto,
                                        v_nl,
                                        sqlerrm,
                                        2);
                  return;
              end;
            else
              o_cdgo_rspsta  := 7;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>El estado de la declaracion inicial no permite tener una declaracion de correccion, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
            end if;
          end if;
        
          --Se actualiza el estado de la declaracion
          begin
            update gi_g_declaraciones a
               set a.cdgo_dclrcion_estdo = p_cdgo_dclrcion_estdo,
                   a.fcha_prsntcion      = p_fcha,
                   a.id_rcdo             = p_id_rcdo
             where a.id_dclrcion = p_id_dclrcion;
          exception
            when others then
              o_cdgo_rspsta  := 8;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
        
          --Se consulta la identificacion del sujeto.
          begin
            select a.idntfccion_sjto
              into v_idntfccion_sjto
              from v_si_i_sujetos_impuesto a
             where exists
             (select 1
                      from gi_g_declaraciones b
                     where b.id_dclrcion = p_id_dclrcion
                       and b.id_sjto_impsto = a.id_sjto_impsto);
          exception
            when others then
              o_cdgo_rspsta  := 9;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
        
          --Se registran los datos financieros
          begin
            pkg_gi_declaraciones.prc_rg_dclrcion_mvmnto_fnncro(p_cdgo_clnte   => p_cdgo_clnte,
                                                               p_id_dclrcion  => p_id_dclrcion,
                                                               p_idntfccion   => v_idntfccion_sjto,
                                                               o_cdgo_rspsta  => o_cdgo_rspsta,
                                                               o_mnsje_rspsta => o_mnsje_rspsta);
            if (o_cdgo_rspsta <> 0) then
              o_cdgo_rspsta  := 10;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
            end if;
          exception
            when others then
              o_cdgo_rspsta  := 11;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
        
          begin
            pkg_fi_fiscalizacion.prc_ac_candidato_vigencia(p_cdgo_clnte   => p_cdgo_clnte,
                                                           p_id_dclrcion  => p_id_dclrcion,
                                                           o_cdgo_rspsta  => o_cdgo_rspsta,
                                                           o_mnsje_rspsta => o_mnsje_rspsta);
            if (o_cdgo_rspsta <> 0) then
              o_cdgo_rspsta  := 12;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
            end if;
          exception
            when others then
              o_cdgo_rspsta  := 13;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
        
        when 'APL' then
          --Se define el estado de la declaracion a aplicada
          --Se valida que la declaracion se encuentre presentada
          if (v_cdgo_dclrcion_estdo not in ('RLA', 'PRS')) then
            o_cdgo_rspsta  := 12;
            o_mnsje_rspsta := '<details>' ||
                              '<summary>La declaracion no ha sido presentada, ' ||
                              'por favor intente nuevamente. ' ||
                              o_mnsje_rspsta || '</summary>' || '<p>' ||
                              'Para mas informacion consultar el codigo ' ||
                              v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                              '.</p>' ||
                             --'<br><p>' || sqlerrm || '.</p>' ||
                              '</details>';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  o_mnsje_rspsta,
                                  2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  sqlerrm,
                                  2);
            return;
          end if;
        
          --Se actualiza el estado de la declaracion
          begin
            update gi_g_declaraciones a
               set a.cdgo_dclrcion_estdo = p_cdgo_dclrcion_estdo,
                   a.fcha_aplccion       = p_fcha,
                   a.id_usrio_aplccion   = p_id_usrio_aplccion
             where a.id_dclrcion = p_id_dclrcion;
          exception
            when others then
              o_cdgo_rspsta  := 13;
              o_mnsje_rspsta := '<details>' ||
                                '<summary>La declaracion no pudo ser actualizada, ' ||
                                'por favor intente nuevamente. ' ||
                                o_mnsje_rspsta || '</summary>' || '<p>' ||
                                'Para mas informacion consultar el codigo ' ||
                                v_cdgo_prcso || '-' || o_cdgo_rspsta ||
                                '.</p>' ||
                               --'<br><p>' || sqlerrm || '.</p>' ||
                                '</details>';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    o_mnsje_rspsta,
                                    2);
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    v_prcdmnto,
                                    v_nl,
                                    sqlerrm,
                                    2);
              return;
          end;
      end case;
    end;
    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                          null,
                          v_prcdmnto,
                          v_nl,
                          'Proceso terminado.',
                          1);
  end prc_ac_declaracion_estado;
  