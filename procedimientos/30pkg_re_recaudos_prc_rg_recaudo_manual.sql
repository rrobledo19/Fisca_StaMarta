/*
  * @Descripcion  : Registra recaudo manual
  * @Creacion     : 19/08/2020    Autor: Luis Torres
  * @Modificacion : 
  */
  procedure prc_rg_recaudo_manual(p_cdgo_clnte   in number,
                                  p_id_usrio     in number,
                                  p_json_rcdo    in clob,
                                  o_cdgo_rspsta  out number,
                                  o_mnsje_rspsta out varchar2);
								  
								  
	procedure prc_rg_recaudo_manual(p_cdgo_clnte   in number,
                                  p_id_usrio     in number,
                                  p_json_rcdo    in clob,
                                  o_cdgo_rspsta  out number,
                                  o_mnsje_rspsta out varchar2) as

    v_nvel                   number;
    v_id_rcdo_cntrol         number;
    v_id_rcdo                number;
    v_rgstros                number;
    v_id_dcmnto              number;
    v_id_mvmnto_fncro        number;
    v_vgncia                 number;
    v_prdo                   number;
    v_id_orgen               number := 0;
    v_fcha_prsntcion_pryctda timestamp;
    v_vigencia               clob;
    v_nmbre_up               sg_d_configuraciones_log.nmbre_up%type := 'pkg_re_recaudos.prc_rg_recaudo_manual';
    v_re_g_recaudos_manual   re_g_recaudos_manual%rowtype;
    v_vlor_sldo_fvor         number :=0;

  begin

    --Respuesta Exitosa
    o_cdgo_rspsta := 0;

    --Determinamos el Nivel del Log de la UP
    v_nvel := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte => p_cdgo_clnte,
                                          p_id_impsto  => null,
                                          p_nmbre_up   => v_nmbre_up);

    o_mnsje_rspsta := 'Inicio del procedimiento ' || v_nmbre_up;

    pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                          p_id_impsto  => null,
                          p_nmbre_up   => v_nmbre_up,
                          p_nvel_log   => v_nvel,
                          p_txto_log   => o_mnsje_rspsta,
                          p_nvel_txto  => 1);

    for c_recaudo in (select id_rcdos_mnual
                        from json_table(nvl(p_json_rcdo, '[]'),
                                        '$[*]' columns(id_rcdos_mnual number path
                                                '$.ID_RCDOS_MNUAL'))) loop

      --Se obtiene el recaudo
      begin
        select /*+ RESULT_CACHE */
         a.*
          into v_re_g_recaudos_manual
          from re_g_recaudos_manual a
         where a.id_rcdos_mnual = c_recaudo.id_rcdos_mnual;
      exception
        when others then
          o_cdgo_rspsta  := 1;
          o_mnsje_rspsta := 'No se pudo obtener el recuado';
          return;
      end;

      if v_re_g_recaudos_manual.cdgo_frma_pgo = 'CH' then

        --Se valida si se adjunto el cheque al recaudo
        begin

          select count(*)
            into v_rgstros
            from re_g_recaudos_manual_soprte a
            join re_d_documento_soporte_tipo b
              on a.id_dcmnto_sprte_tpo = b.id_dcmnto_sprte_tpo
           where b.cdgo_clnte = v_re_g_recaudos_manual.cdgo_clnte
             and a.id_rcdos_mnual = c_recaudo.id_rcdos_mnual
             and b.cdgo_dcmnto_sprte_tpo = 'CHE';

          if v_rgstros = 0 then
            o_cdgo_rspsta  := 2;
            o_mnsje_rspsta := 'Agregue el recibo del cheque ';
            return;
          end if;

        end;

      elsif v_re_g_recaudos_manual.cdgo_frma_pgo = 'TR' then

        --Se valida si se adjunto la transferencia
        select count(*)
          into v_rgstros
          from re_g_recaudos_manual_soprte a
          join re_d_documento_soporte_tipo b
            on a.id_dcmnto_sprte_tpo = b.id_dcmnto_sprte_tpo
         where b.cdgo_clnte = v_re_g_recaudos_manual.cdgo_clnte
           and a.id_rcdos_mnual = c_recaudo.id_rcdos_mnual
           and b.cdgo_dcmnto_sprte_tpo = 'RTF';

        if v_rgstros = 0 then
          o_cdgo_rspsta  := 3;
          o_mnsje_rspsta := 'Agregue el recibo de tranferencia';
          return;
        end if;

      end if;

      if v_id_orgen <> v_re_g_recaudos_manual.id_orgen then

        --Se obtiene informacion de la declaracion
        begin
          select a.fcha_prsntcion_pryctda, a.vgncia, b.prdo
            into v_fcha_prsntcion_pryctda, v_vgncia, v_prdo
            from gi_g_declaraciones a
            join df_i_periodos b
              on a.id_prdo = b.id_prdo
           where id_dclrcion = v_re_g_recaudos_manual.id_orgen;
        exception
          when others then
            o_cdgo_rspsta  := 4;
            o_mnsje_rspsta := 'No se pudo obtener la fecha proyectada de declaracion';
            return;
        end;

        --Se coloca la declaracion como presentada
        begin
          pkg_gi_declaraciones.prc_ac_declaracion_estado(p_cdgo_clnte          => p_cdgo_clnte,
                                                         p_id_dclrcion         => v_re_g_recaudos_manual.id_orgen,
                                                         p_cdgo_dclrcion_estdo => 'PRS',
                                                         p_fcha                => systimestamp,
                                                         o_cdgo_rspsta         => o_cdgo_rspsta,
                                                         o_mnsje_rspsta        => o_mnsje_rspsta);
          if o_cdgo_rspsta > 0 then
            return;
          end if;
        exception
          when others then
            o_cdgo_rspsta  := 5;
            o_mnsje_rspsta := 'Problema al llamar la up que coloca la presentacion presentada';
            return;
        end;

        --Se pasa la declaracion a movimiento financiero
        begin
          pkg_gi_declaraciones_utlddes.prc_ap_declaracion(p_cdgo_clnte   => p_cdgo_clnte,
                                                          p_id_usrio     => v_re_g_recaudos_manual.id_usrio,
                                                          p_id_dclrcion  => v_re_g_recaudos_manual.id_orgen,
                                                          o_vlor_sldo_fvor => v_vlor_sldo_fvor,
                                                          o_cdgo_rspsta  => o_cdgo_rspsta,
                                                          o_mnsje_rspsta => o_mnsje_rspsta);

          if o_cdgo_rspsta > 0 then
            return;
          end if;

        exception
          when others then
            o_cdgo_rspsta  := 6;
            o_mnsje_rspsta := 'Problema al llamar la up que registra la declaracion en movimienot financiero';
            return;
        end;

        v_id_orgen := v_re_g_recaudos_manual.id_orgen;

      end if;

      begin

        v_vigencia := '{"VGNCIA_PRDO":[{"vgncia":' || v_vgncia ||
                      ',"prdo":' || v_prdo || ',"id_orgen":' || v_id_orgen ||
                      '}]}';

        -- Se genera el documento a pagar.
        v_id_dcmnto := pkg_re_documentos.fnc_gn_documento(p_cdgo_clnte          => p_cdgo_clnte,
                                                          p_id_impsto           => v_re_g_recaudos_manual.id_impsto,
                                                          p_id_impsto_sbmpsto   => v_re_g_recaudos_manual.id_impsto_sbmpsto,
                                                          p_cdna_vgncia_prdo    => v_vigencia,
                                                          p_cdna_vgncia_prdo_ps => null,
                                                          p_id_dcmnto_lte       => null,
                                                          p_id_sjto_impsto      => v_re_g_recaudos_manual.id_sjto_impsto,
                                                          p_fcha_vncmnto        => v_fcha_prsntcion_pryctda,
                                                          p_cdgo_dcmnto_tpo     => 'DAB',
                                                          p_nmro_dcmnto         => null,
                                                          p_vlor_ttal_dcmnto    => v_re_g_recaudos_manual.vlor,
                                                          p_indcdor_entrno      => 'PRVDO');

        if v_id_dcmnto is null then
          o_cdgo_rspsta  := 5;
          o_mnsje_rspsta := 'No se pudo generar el documento';
          return;
        end if;

      exception
        when others then
          o_cdgo_rspsta  := 7;
          o_mnsje_rspsta := 'No se pudo llamar a la funcion que genera el documento';
          return;
      end;

      --Se registra el recaudo control
      begin
        prc_rg_recaudo_control(p_cdgo_clnte        => v_re_g_recaudos_manual.cdgo_clnte,
                               p_id_impsto         => v_re_g_recaudos_manual.id_impsto,
                               p_id_impsto_sbmpsto => v_re_g_recaudos_manual.id_impsto_sbmpsto,
                               p_id_bnco           => v_re_g_recaudos_manual.id_bnco,
                               p_id_bnco_cnta      => v_re_g_recaudos_manual.id_bnco_cnta,
                               p_fcha_cntrol       => v_re_g_recaudos_manual.fcha_cntrol,
                               p_obsrvcion         => v_re_g_recaudos_manual.obsrvcion,
                               p_cdgo_rcdo_orgen   => 'MN',
                               p_id_usrio          => v_re_g_recaudos_manual.id_usrio,
                               o_id_rcdo_cntrol    => v_id_rcdo_cntrol,
                               o_cdgo_rspsta       => o_cdgo_rspsta,
                               o_mnsje_rspsta      => o_mnsje_rspsta);

        if o_cdgo_rspsta > 0 then
          return;
        end if;

      exception
        when others then
          o_cdgo_rspsta  := 8;
          o_mnsje_rspsta := 'Problema al llamar la up que registra el recaudo control';
          return;

      end;

      --Se registra el recaudo
      begin
        pkg_re_recaudos.prc_rg_recaudo(p_cdgo_clnte         => v_re_g_recaudos_manual.cdgo_clnte,
                                       p_id_rcdo_cntrol     => v_id_rcdo_cntrol,
                                       p_id_sjto_impsto     => v_re_g_recaudos_manual.id_sjto_impsto,
                                       p_cdgo_rcdo_orgn_tpo => 'DC',
                                       p_rcdo_orgn          => v_re_g_recaudos_manual.rcdo_orgn,
                                       p_id_orgen           => v_id_dcmnto,
                                       p_vlor               => v_re_g_recaudos_manual.vlor,
                                       p_obsrvcion          => v_re_g_recaudos_manual.obsrvcion,
                                       p_cdgo_frma_pgo      => v_re_g_recaudos_manual.cdgo_frma_pgo,
                                       p_cdgo_rcdo_estdo    => 'RG',
                                       o_id_rcdo            => v_id_rcdo,
                                       o_cdgo_rspsta        => o_cdgo_rspsta,
                                       o_mnsje_rspsta       => o_mnsje_rspsta);

        if o_cdgo_rspsta > 0 then
          return;
        end if;

      exception
        when others then
          o_cdgo_rspsta  := 9;
          o_mnsje_rspsta := 'Problema al llamar la up que registra el recaudo';
          return;
      end;

      --Se aplica el recaudo
      begin
        pkg_re_recaudos.prc_ap_recaudo(p_id_usrio     => p_id_usrio,
                                       p_cdgo_clnte   => p_cdgo_clnte,
                                       p_id_rcdo      => v_id_rcdo,
                                       o_cdgo_rspsta  => o_cdgo_rspsta,
                                       o_mnsje_rspsta => o_mnsje_rspsta);

        if o_cdgo_rspsta > 0 then
          return;
        end if;

      exception
        when others then
          o_cdgo_rspsta  := 10;
          o_mnsje_rspsta := 'No se pudo llamar la up que aplica el recaudo';
          return;
      end;

      --Se actualiza la columna de recaudo en recaudo manual
      begin
        update re_g_recaudos_manual a
           set a.id_rcdo = v_id_rcdo, a.cdgo_rcdo_estdo = 'AP'
         where a.id_rcdos_mnual = c_recaudo.id_rcdos_mnual;
      exception
        when others then
          o_cdgo_rspsta  := 11;
          o_mnsje_rspsta := 'No se pudo actualizar el recuado manual';
          return;
      end;

    end loop;

  end prc_rg_recaudo_manual;
