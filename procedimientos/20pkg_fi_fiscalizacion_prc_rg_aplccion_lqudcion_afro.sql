  procedure prc_rg_aplccion_lqudcion_afro(p_cdgo_clnte   in df_s_clientes.cdgo_clnte%type,
                                          p_json_cnddto  in clob,
                                          o_vlor_sldo_fvor out number,
                                          o_cdgo_rspsta  out number,
                                          o_mnsje_rspsta out varchar2);
                                           

procedure prc_rg_aplccion_lqudcion_afro(p_cdgo_clnte   in df_s_clientes.cdgo_clnte%type,
                                          p_json_cnddto  in clob,
                                          o_vlor_sldo_fvor out number,
                                          o_cdgo_rspsta  out number,
                                          o_mnsje_rspsta out varchar2) as

    v_nl        number;
    v_mnsje_log varchar2(4000);
    nmbre_up    varchar2(200) := 'pkg_fi_fiscalizacion.prc_rg_aplccion_lqudcion_afro';

  begin

    o_cdgo_rspsta := 0;

    --Determinamos el nivel de log
    v_nl := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte,
                                        null,
                                        'pkg_fi_fiscalizacion.prc_rg_cnddto_fncnrio_msvo');
    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                          null,
                          nmbre_up,
                          v_nl,
                          'Entrando:' || systimestamp,
                          1);

    begin

      for dclrcion in (select c.id_dclrcion,
                              c.id_usrio_rgstro,
                              d.id_fsclzcion_expdnte_acto,
                              nmro_acto
                         from fi_g_candidatos_vigencia a
                         join fi_g_fsclzc_expdn_cndd_vgnc b
                           on a.id_cnddto_vgncia = b.id_cnddto_vgncia
                         join (select id_cnddto,
                                     id_fsclzcion_expdnte_acto,
                                     nmro_acto
                                from json_table(p_json_cnddto,
                                                '$[*]'
                                                columns(id_cnddto varchar2 path
                                                        '$.id_cnddto',
                                                        id_fsclzcion_expdnte_acto
                                                        varchar2 path
                                                        '$.id_fsclzcion_expdnte_acto',
                                                        nmro_acto varchar2 path
                                                        '$.nmro_acto'))) d
                           on a.id_cnddto = d.id_cnddto
                         join gi_g_declaraciones c
                           on a.id_cnddto_vgncia = c.id_cnddto_vgncia) loop

        begin
          pkg_gi_declaraciones_utlddes.prc_ap_declaracion(p_cdgo_clnte   => p_cdgo_clnte,
                                                          p_id_usrio     => dclrcion.id_usrio_rgstro,
                                                          p_id_dclrcion  => dclrcion.id_dclrcion,
                                                          o_vlor_sldo_fvor => o_vlor_sldo_fvor,--COMENTAR/DESCOMENTAR ESTA LINEA EN CASO DE NO COMPILAR EL PAQUETE
                                                          o_cdgo_rspsta  => o_cdgo_rspsta,
                                                          o_mnsje_rspsta => o_mnsje_rspsta);

          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                nmbre_up,
                                v_nl,
                                'Despues de aplicar declaracion ' ||
                                o_mnsje_rspsta || ',' || sqlerrm,
                                6);
        exception
          when others then
            o_cdgo_rspsta  := 22;
            o_mnsje_rspsta := o_cdgo_rspsta || '-' || o_mnsje_rspsta;
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  nmbre_up,
                                  v_nl,
                                  o_mnsje_rspsta || ',' || sqlerrm,
                                  6);
            return;
        end;
        /*AGREGADO PARA ACTUALIZAR EL ID_DCLRCION del expediente */
        /*
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              nmbre_up,
                              v_nl,
                              'Antes de actualizar candidadto dclrcion.id_dclrcio: ' ||
                              dclrcion.id_dclrcion ||
                              '- dclrcion.id_dclrcion : ' ||
                              dclrcion.id_dclrcion ||
                              '-  dclrcion.id_usrio_rgstro : ' ||
                              dclrcion.id_usrio_rgstro ||
                              '-  dclrcion.id_fsclzcion_expdnte_acto: ' ||
                              dclrcion.id_fsclzcion_expdnte_acto ||
                              '- dclrcion.nmro_acto : ' ||
                              dclrcion.nmro_acto,

                              6);

        prc_ac_candidato_vigencia(p_cdgo_clnte   => p_cdgo_clnte,
                                  p_id_dclrcion  => dclrcion.id_dclrcion,
                                  o_cdgo_rspsta  => o_cdgo_rspsta,
                                  o_mnsje_rspsta => o_mnsje_rspsta);

        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              nmbre_up,
                              v_nl,
                              'Despues de actualizar candidadto dclrcion.id_dclrcio: ' ||
                              o_mnsje_rspsta,
                              6);

        if o_cdgo_rspsta > 0 then

          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                nmbre_up,
                                v_nl,
                                o_mnsje_rspsta || ',' || sqlerrm,
                                6);

          o_cdgo_rspsta  := 23;
          o_mnsje_rspsta := o_cdgo_rspsta || '-' ||
                            'Error al llamar el procedimiento prc_ac_candidato_vigencia';
          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                nmbre_up,
                                v_nl,
                                o_mnsje_rspsta || ',' || sqlerrm,
                                6);
          return;
        end if;
        */
        begin
          update fi_g_fsclzcion_expdnte_acto a
             set a.indcdor_aplcdo = 'S'
           where a.id_fsclzcion_expdnte_acto =
                 dclrcion.id_fsclzcion_expdnte_acto;
        exception
          when others then
            o_cdgo_rspsta  := 23;
            o_mnsje_rspsta := o_cdgo_rspsta || '-' ||
                              'No se pudo marcar la liquidacion oficial ' ||
                              dclrcion.nmro_acto || 'como aplicada';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  nmbre_up,
                                  v_nl,
                                  o_mnsje_rspsta || ',' || sqlerrm,
                                  6);
            return;
        end;
      end loop;
    end;
  end prc_rg_aplccion_lqudcion_afro;