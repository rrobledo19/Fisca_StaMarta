  /*
  * @Descripcion  : Aplicacion de Recaudo
  * @Creacion     : 01/08/2018
  * @Modificacion : 01/08/2018
  */
  procedure prc_ap_recaudo(p_id_usrio     in sg_g_usuarios.id_usrio%type,
                           p_cdgo_clnte   in df_s_clientes.cdgo_clnte%type,
                           p_id_rcdo      in re_g_recaudos.id_rcdo%type,
                           o_cdgo_rspsta  out number,
                           o_mnsje_rspsta out varchar2);
						   
	
  /*
  * @Descripcion    : Aplicacion de Recaudo
  * @Autor          : Ing. Nelson Ardila
  * @Creacion       : 01/08/2018
  * @Modificacion   : 01/08/2018
  * @Modificacion   : 07/11/2024 Luis Ariza
  */

    procedure prc_ap_recaudo(p_id_usrio     in sg_g_usuarios.id_usrio%type,
                           p_cdgo_clnte   in df_s_clientes.cdgo_clnte%type,
                           p_id_rcdo      in re_g_recaudos.id_rcdo%type,
                           o_cdgo_rspsta  out number,
                           o_mnsje_rspsta out varchar2) as
    v_nvel             number;
    v_nmbre_up         sg_d_configuraciones_log.nmbre_up%type := 'pkg_re_recaudos.prc_ap_recaudo';
    v_re_g_recaudos    re_g_recaudos%rowtype;
    v_re_g_documentos  re_g_documentos%rowtype;
    v_id_sldo_fvor     gf_g_saldos_favor.id_sldo_fvor%type;
    recaudo_encontrado exception;
    v_vlor_sldo_fvor   number :=0; 
    v_vlor_ttal_rcdo   number :=0;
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

    --Verifica si el Recaudo Existe
    begin
      select /*+ RESULT_CACHE */
       a.*
        into v_re_g_recaudos
        from re_g_recaudos a
       where a.id_rcdo = p_id_rcdo;

      pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                            p_id_impsto  => null,
                            p_nmbre_up   => v_nmbre_up,
                            p_nvel_log   => v_nvel,
                            p_txto_log   => 'SUJETO: '||v_re_g_recaudos.id_sjto_impsto,
                            p_nvel_txto  => 3);
                            
      if (v_re_g_recaudos.cdgo_rcdo_estdo = 'AP') then
        raise recaudo_encontrado;
      end if;

    exception
      when recaudo_encontrado then
        o_cdgo_rspsta  := 1;
        o_mnsje_rspsta := o_cdgo_rspsta || '.1 El recaudo #' || p_id_rcdo ||
                          ', se encuentra aplicado en el sistema.';
        pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                              p_id_impsto  => null,
                              p_nmbre_up   => v_nmbre_up,
                              p_nvel_log   => v_nvel,
                              p_txto_log   => o_mnsje_rspsta,
                              p_nvel_txto  => 3);
        return;

      when no_data_found then
        o_cdgo_rspsta  := 1;
        o_mnsje_rspsta := o_cdgo_rspsta || '. El recaudo #' || p_id_rcdo ||
                          ', no existe en el sistema.';
        pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                              p_id_impsto  => null,
                              p_nmbre_up   => v_nmbre_up,
                              p_nvel_log   => v_nvel,
                              p_txto_log   => o_mnsje_rspsta,
                              p_nvel_txto  => 3);
        return;
    end;

    --Indicador de Documentos
    if (v_re_g_recaudos.cdgo_rcdo_orgn_tpo = 'DC') then

      --Verifica si Existe el Documento de Pago
      begin
        select /*+ RESULT_CACHE */
         a.*
          into v_re_g_documentos
          from re_g_documentos a
         where id_dcmnto = v_re_g_recaudos.id_orgen;
      exception
        when no_data_found then
          o_cdgo_rspsta  := 2;
          o_mnsje_rspsta := o_cdgo_rspsta || '. El documento de pago #' ||
                            v_re_g_recaudos.id_orgen ||
                            ', no existe en el sistema.';
          pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                p_id_impsto  => null,
                                p_nmbre_up   => v_nmbre_up,
                                p_nvel_log   => v_nvel,
                                p_txto_log   => o_mnsje_rspsta,
                                p_nvel_txto  => 3);
          return;
      end;

      o_mnsje_rspsta := ' v_re_g_documentos.cdgo_dcmnto_tpo ' ||
                        v_re_g_documentos.cdgo_dcmnto_tpo;
      pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                            p_id_impsto  => null,
                            p_nmbre_up   => v_nmbre_up,
                            p_nvel_log   => v_nvel,
                            p_txto_log   => o_mnsje_rspsta,
                            p_nvel_txto  => 3);

      --Indicador de Documento Normal o Masivo
      if (v_re_g_documentos.cdgo_dcmnto_tpo in ('DNO', 'DMA')) then

        --Up para Aplicacion de Pago de Documento Normal
        pkg_re_recaudos.prc_ap_documento_dno(p_id_usrio     => p_id_usrio,
                                             p_cdgo_clnte   => p_cdgo_clnte,
                                             p_id_rcdo      => p_id_rcdo,
                                             o_id_sldo_fvor => v_id_sldo_fvor,
                                             o_cdgo_rspsta  => o_cdgo_rspsta,
                                             o_mnsje_rspsta => o_mnsje_rspsta);

        --Verifica si Hubo Error
        if (o_cdgo_rspsta <> 0) then
          o_cdgo_rspsta  := 3;
          o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                p_id_impsto  => null,
                                p_nmbre_up   => v_nmbre_up,
                                p_nvel_log   => v_nvel,
                                p_txto_log   => o_mnsje_rspsta,
                                p_nvel_txto  => 3);
          return;
        end if;

        --Indicador de Documento de Abono
      elsif (v_re_g_documentos.cdgo_dcmnto_tpo = 'DAB') then

        --Up para Aplicacion de Pago de Documento Abono
        pkg_re_recaudos.prc_ap_documento_dab(p_id_usrio     => p_id_usrio,
                                             p_cdgo_clnte   => p_cdgo_clnte,
                                             p_id_rcdo      => p_id_rcdo,
                                             o_id_sldo_fvor => v_id_sldo_fvor,
                                             o_cdgo_rspsta  => o_cdgo_rspsta,
                                             o_mnsje_rspsta => o_mnsje_rspsta);

        --Verifica si Hubo Error
        if (o_cdgo_rspsta <> 0) then
          --o_cdgo_rspsta  := 4;
          o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                p_id_impsto  => null,
                                p_nmbre_up   => v_nmbre_up,
                                p_nvel_log   => v_nvel,
                                p_txto_log   => o_mnsje_rspsta,
                                p_nvel_txto  => 3);
          return;
        end if;

        --Indicador de Documento de Convenio de Pago
      elsif (v_re_g_documentos.cdgo_dcmnto_tpo = 'DCO') then

        o_mnsje_rspsta := ' Entro a re_g_documentos.cdgo_dcmnto_tpo = DCO';
        pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                              p_id_impsto  => null,
                              p_nmbre_up   => v_nmbre_up,
                              p_nvel_log   => v_nvel,
                              p_txto_log   => o_mnsje_rspsta,
                              p_nvel_txto  => 3);

        --Up para Aplicacion de Pago de Documento Convenio
        pkg_re_recaudos.prc_ap_documento_dco(p_id_usrio     => p_id_usrio,
                                             p_cdgo_clnte   => p_cdgo_clnte,
                                             p_id_rcdo      => p_id_rcdo,
                                             o_id_sldo_fvor => v_id_sldo_fvor,
                                             o_cdgo_rspsta  => o_cdgo_rspsta,
                                             o_mnsje_rspsta => o_mnsje_rspsta);

        --Verifica si Hubo Error
        if (o_cdgo_rspsta <> 0) then
          o_cdgo_rspsta  := 5;
          o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                p_id_impsto  => null,
                                p_nmbre_up   => v_nmbre_up,
                                p_nvel_log   => v_nvel,
                                p_txto_log   => o_mnsje_rspsta,
                                p_nvel_txto  => 3);
          return;
        end if;
      else
        o_cdgo_rspsta  := 6;
        o_mnsje_rspsta := 'El tipo de documento [' ||
                          v_re_g_documentos.cdgo_dcmnto_tpo ||
                          '], no posee operaciones.';
        return;
      end if;

      --Actualiza Documento como Aplicado
      update re_g_documentos
         set indcdor_pgo_aplcdo = 'S'
       where id_dcmnto = v_re_g_documentos.id_dcmnto;

    else

      pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_nmbre_up, v_nvel, 'INGRESA A DECLARACIONES UTL. VLOR RCDO: '||v_re_g_recaudos.vlor, 3);
      --Aplicacion de Declaracion
      pkg_gi_declaraciones_utlddes.prc_ap_declaracion(p_cdgo_clnte     => p_cdgo_clnte,
                                                      p_id_usrio       => p_id_usrio,
                                                      p_id_dclrcion    => v_re_g_recaudos.id_orgen,
                                                      o_vlor_sldo_fvor => v_vlor_sldo_fvor,
                                                      o_cdgo_rspsta    => o_cdgo_rspsta,
                                                      o_mnsje_rspsta   => o_mnsje_rspsta);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_nmbre_up, v_nvel, 'TERMINA DECLARACIONES UTL.', 3);

      --Verifica si Hubo Error
      if (o_cdgo_rspsta <> 0) then
        o_cdgo_rspsta  := 7;
        o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
        pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                              p_id_impsto  => null,
                              p_nmbre_up   => v_nmbre_up,
                              p_nvel_log   => v_nvel,
                              p_txto_log   => o_mnsje_rspsta,
                              p_nvel_txto  => 3);
        return;
      end if;


      pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_nmbre_up, v_nvel, 'VLOR RCDO:.'||v_re_g_recaudos.vlor, 3);
        
      --Indica si se Aplica el Recaudo de Declaracion
      v_vlor_ttal_rcdo :=(v_re_g_recaudos.vlor + v_vlor_sldo_fvor); --Se suma el saldo a favor generado de la correción más el valor del recaudo
      if ( v_vlor_ttal_rcdo > 0) then

        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_nmbre_up, v_nvel, 'INICA AP DECLARACIONES VLOR > '||v_re_g_recaudos.vlor, 3);
        --Up para Aplicacion de Pago Declaracion
        pkg_re_recaudos.prc_ap_declaracion(p_id_usrio       => p_id_usrio,
                                           p_cdgo_clnte     => p_cdgo_clnte,
                                           p_id_rcdo        => p_id_rcdo,
                                           p_vlor_sldo_fvor => v_vlor_sldo_fvor,
                                           o_id_sldo_fvor   => v_id_sldo_fvor,
                                           o_cdgo_rspsta    => o_cdgo_rspsta,
                                           o_mnsje_rspsta   => o_mnsje_rspsta);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte, null, v_nmbre_up, v_nvel, 'TERMINA AP DECLARACIONES VLOR > 0.', 3);

        --Verifica si Hubo Error
        if (o_cdgo_rspsta <> 0) then
          o_cdgo_rspsta  := 8;
          o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                p_id_impsto  => null,
                                p_nmbre_up   => v_nmbre_up,
                                p_nvel_log   => v_nvel,
                                p_txto_log   => o_mnsje_rspsta,
                                p_nvel_txto  => 3);
          return;
        end if;
      end if;
    end if;

    --Actualiza el Consolidado de Cartera Despues de Aplicar Recaudo
    begin
      pkg_gf_movimientos_financiero.prc_ac_concepto_consolidado(p_cdgo_clnte     => p_cdgo_clnte,
                                                                p_id_sjto_impsto => v_re_g_recaudos.id_sjto_impsto);
    exception
      when others then
        o_cdgo_rspsta := 9;
        pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                              p_id_impsto  => null,
                              p_nmbre_up   => v_nmbre_up,
                              p_nvel_log   => v_nvel,
                              p_txto_log   => (o_mnsje_rspsta || '.' ||
                                              sqlerrm),
                              p_nvel_txto  => 3);
        o_mnsje_rspsta := 'No fue posible actualizar el consolidado del sujeto impuesto.';
        return;
    end;

    --Actualiza los Datos del Recaudo Aplicado
    update re_g_recaudos a
       set cdgo_rcdo_estdo = 'AP',
           fcha_apliccion  = systimestamp,
           mnsje_rspsta    = nvl(o_mnsje_rspsta, 'Aplicado'),
           id_usrio_aplco  = p_id_usrio,
           id_sldo_fvor    = v_id_sldo_fvor
     where id_rcdo = p_id_rcdo
       and cdgo_rcdo_estdo = 'RG';

    o_mnsje_rspsta := 'Fin del procedimiento ' || v_nmbre_up;
    pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                          p_id_impsto  => null,
                          p_nmbre_up   => v_nmbre_up,
                          p_nvel_log   => v_nvel,
                          p_txto_log   => o_mnsje_rspsta,
                          p_nvel_txto  => 1);

    o_mnsje_rspsta := 'Recaudo #' || p_id_rcdo || ' aplicado con exito.';

  exception
    when others then
      o_cdgo_rspsta  := 10;
      o_mnsje_rspsta := o_cdgo_rspsta ||
                        '. No fue posible aplicar el recaudo #[' ||
                        p_id_rcdo || '], intentelo mas tarde.';
      pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                            p_id_impsto  => null,
                            p_nmbre_up   => v_nmbre_up,
                            p_nvel_log   => v_nvel,
                            p_txto_log   => (o_mnsje_rspsta || ' Error: ' ||
                                            sqlerrm),
                            p_nvel_txto  => 3);
  end prc_ap_recaudo;
  