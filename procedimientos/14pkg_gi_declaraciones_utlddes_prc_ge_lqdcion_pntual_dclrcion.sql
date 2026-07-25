/*
  * @Descripción  : Generar Liquidación Puntual (Declaración)
  * @Creación     : 27/11/2019
  * @Modificación : 27/11/2019
  * @Modificación : 07/11/2024
  */

  procedure prc_ge_lqdcion_pntual_dclrcion( p_cdgo_clnte   in  df_s_clientes.cdgo_clnte%type
                                            , p_id_usrio     in  sg_g_usuarios.id_usrio%type 
                                            , p_id_dclrcion  in  gi_g_declaraciones.id_dclrcion%type 
                                            , o_id_lqdcion   out gi_g_liquidaciones.id_lqdcion%type
                                            , o_cdgo_rspsta  out number
                                            , o_mnsje_rspsta out varchar2 );
  /*
  * @Descripción  : Generar Liquidación Puntual (Declaración)
  * @Creación     : 27/11/2019
  * @Modificación : 27/11/2019
  * @Modificación : 07/11/2024
  */

   procedure prc_ge_lqdcion_pntual_dclrcion( p_cdgo_clnte   in  df_s_clientes.cdgo_clnte%type
                                            , p_id_usrio     in  sg_g_usuarios.id_usrio%type 
                                            , p_id_dclrcion  in  gi_g_declaraciones.id_dclrcion%type 
                                            , o_id_lqdcion   out gi_g_liquidaciones.id_lqdcion%type
                                            , o_cdgo_rspsta  out number
                                            , o_mnsje_rspsta out varchar2 ) as
        v_nvel                number;
        v_nmbre_up            sg_d_configuraciones_log.nmbre_up%type := 'pkg_gi_declaraciones_utlddes.prc_ge_lqdcion_pntual_dclrcion';
        v_gi_g_declaraciones  gi_g_declaraciones%rowtype;
        v_cdgo_prdcdad        df_i_periodos.cdgo_prdcdad%type;
        v_id_lqdcion_antrior  gi_g_liquidaciones.id_lqdcion_antrior%type;
        v_id_lqdcion_tpo      df_i_liquidaciones_tipo.id_lqdcion_tpo%type;
        v_fcha_vncmnto        date;
        v_indcdor_dlneacion        varchar2(2) := 'N';
        v_fcha_vncmiento_dlneacion varchar2(100);
        v_indcdor_dclrcion_fnal    varchar2(1);
        v_id_dclrcion_crrcion      varchar2(100);  
        v_id_lqdcion_ant           number;
        
        type t_cncptos is record
        (
           id_cncpto             df_i_conceptos.id_cncpto%type,
           id_impsto_acto_cncpto df_i_impuestos_acto_concepto.id_impsto_acto_cncpto%type,
           dscrpcion_cncpto      v_df_i_impuestos_acto_concepto.dscrpcion_cncpto%type
        );

        type r_cncptos is table of t_cncptos;
        v_cncptos r_cncptos;
    begin

        --Respuesta Exitosa
        o_cdgo_rspsta := 0;

        --Determinamos el Nivel del Log de la UP
        v_nvel := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up );

        o_mnsje_rspsta := 'Inicio del procedimiento ' || v_nmbre_up;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 1 );

        --Verifica si la Declaracion Existe                     
        begin
            select /*+ RESULT_CACHE */
                   a.*
              into v_gi_g_declaraciones
              from gi_g_declaraciones a
             where a.id_dclrcion = p_id_dclrcion;
        exception
             when no_data_found then
                  o_cdgo_rspsta  := 1;
                  o_mnsje_rspsta := o_cdgo_rspsta || '. La declaración #[' || p_id_dclrcion || '], no existe en el sistema.';
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                  return;
        end;
        begin
            select a.indcdor_dclrcion_fnal
            into v_indcdor_dclrcion_fnal
            from gi_d_declaraciones_tipo a
            join gi_d_dclrcnes_tpos_vgncias b
            on a.id_dclrcn_tpo = b.id_dclrcn_tpo
            join gi_d_dclrcnes_vgncias_frmlr c
            on b.id_dclrcion_tpo_vgncia = c.id_dclrcion_tpo_vgncia
            where c.id_dclrcion_vgncia_frmlrio =
            v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio; -- 13507
        exception
            /*when no_data_found then
            o_cdgo_rspsta  := 1;
            o_mnsje_rspsta := o_cdgo_rspsta || '';
            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                   , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
            return;*/
        when others then
            o_cdgo_rspsta  := 15;
            o_mnsje_rspsta := o_cdgo_rspsta ||
                  '. Erro al consultar el indicador Declaración Final.';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                      p_id_impsto  => null,
                      p_nmbre_up   => v_nmbre_up,
                      p_nvel_log   => v_nvel,
                      p_txto_log   => o_mnsje_rspsta,
                      p_nvel_txto  => 3);
            return;
        end;
        
        --Verifica si la Declaración no se Encuentra Liquidada
        if( v_gi_g_declaraciones.id_lqdcion is not null ) then 
            o_cdgo_rspsta  := 2;
            o_mnsje_rspsta := o_cdgo_rspsta || '. La declaración #' || v_gi_g_declaraciones.nmro_cnsctvo ||', ya se encuentra liquidada.';
            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                 , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
            return;
        end if;

        --Busca el Código de Periodicidad del Período
        begin
            select cdgo_prdcdad 
              into v_cdgo_prdcdad
              from df_i_periodos
             where id_prdo = v_gi_g_declaraciones.id_prdo;
        exception
             when no_data_found then
                  o_cdgo_rspsta  := 3;
                  o_mnsje_rspsta := o_cdgo_rspsta || '. El período #[' || v_gi_g_declaraciones.id_prdo || '], no existe en el sistema.';
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                  return;
        end;

        --Busca el Tipo de Liquidación
        begin
            select id_lqdcion_tpo 
              into v_id_lqdcion_tpo
              from df_i_liquidaciones_tipo 
             where cdgo_clnte       = p_cdgo_clnte
               and id_impsto        = v_gi_g_declaraciones.id_impsto
               and cdgo_lqdcion_tpo = 'DLC';
        exception
             when no_data_found then
                  o_cdgo_rspsta  := 4;
                  o_mnsje_rspsta := o_cdgo_rspsta || '. El tipo de liquidación [DLC], no existe en el sistema.';
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                  return;
        end;
        
            pkg_gi_declaraciones.prc_co_homologacion(p_cdgo_clnte    => p_cdgo_clnte,
                                                       p_cdgo_hmlgcion => 'PRD',
                                                       p_cdgo_prpdad   => 'NMC',
                                                       p_id_dclrcion   => p_id_dclrcion,
                                                       o_vlor          => v_id_dclrcion_crrcion,
                                                       o_cdgo_rspsta   => o_cdgo_rspsta,
                                                       o_mnsje_rspsta  => o_mnsje_rspsta);
                                               
        if (o_cdgo_rspsta <> 0) then
            rollback;
            o_cdgo_rspsta  := 14;
          o_mnsje_rspsta := '<details>' || '<summary>No se pudo consultar el número consecutivo de la declaración, validar la homologación de objetos el codigo NMC' ||
                            ' por favor intente nuevamente.' || o_mnsje_rspsta || '</summary>' || '<p>' ||
                            'Para mas informacion consultar el codigo -' || o_cdgo_rspsta || '.</p>' ||
                            '</details>';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,null,v_nmbre_up, v_nvel,o_mnsje_rspsta,2);
           /* pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  v_prcdmnto,
                                  v_nl,
                                  sqlerrm,
                                  2);*/
            return;
        end if;  
        
        begin    
          select a.id_lqdcion
          into   v_id_lqdcion_ant
          from gi_g_declaraciones a
          where a.id_dclrcion = to_number(v_id_dclrcion_crrcion);
        exception
            when    no_data_found   then
                null;
            when    others          then
                o_cdgo_rspsta  := 5;
                o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración #' ||
                          v_gi_g_declaraciones.nmro_cnsctvo ||
                          ', no fue posible encontrar la última liquidación ya que existe mas de un registro con estado [L].';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                      p_id_impsto  => null,
                                      p_nmbre_up   => v_nmbre_up,
                                      p_nvel_log   => v_nvel,
                                      p_txto_log   => (o_mnsje_rspsta || ' Error: ' ||
                                                      sqlerrm),
                                      p_nvel_txto  => 3);
            return;
        end;       
        --Busca si Existe Liquidación Actual
        begin
            select  id_lqdcion
            into    v_id_lqdcion_antrior
            from gi_g_liquidaciones
            where cdgo_clnte = p_cdgo_clnte
            and id_impsto = v_gi_g_declaraciones.id_impsto
            and id_impsto_sbmpsto = v_gi_g_declaraciones.id_impsto_sbmpsto
            and id_prdo = v_gi_g_declaraciones.id_prdo
            and id_sjto_impsto = v_gi_g_declaraciones.id_sjto_impsto
            and cdgo_lqdcion_estdo = 'L'
            and id_lqdcion_tpo = v_id_lqdcion_tpo
            and id_lqdcion     = v_id_lqdcion_ant
            --and v_indcdor_dclrcion_fnal = 'S'
            ;
        exception
             when no_data_found then
                  null;
             when too_many_rows then
                  o_cdgo_rspsta  := 5;
                  o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración #' || v_gi_g_declaraciones.nmro_cnsctvo || ', no fue posible encontrar la última liquidación ya que existe mas de un registro con estado [L].';
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                  return;
        end;

        --Inserta el Registro de Liquidación
        begin
          insert into gi_g_liquidaciones
            (cdgo_clnte,
             id_impsto,
             id_impsto_sbmpsto,
             vgncia,
             id_prdo,
             id_sjto_impsto,
             fcha_lqdcion,
             cdgo_lqdcion_estdo,
             bse_grvble,
             vlor_ttal,
             id_lqdcion_tpo,
             cdgo_prdcdad,
             id_lqdcion_antrior,
             id_usrio)
          values
            (p_cdgo_clnte,
             v_gi_g_declaraciones.id_impsto,
             v_gi_g_declaraciones.id_impsto_sbmpsto,
             v_gi_g_declaraciones.vgncia,
             v_gi_g_declaraciones.id_prdo,
             v_gi_g_declaraciones.id_sjto_impsto,
             systimestamp,
             'L',
             0,
             0,
             v_id_lqdcion_tpo,
             v_cdgo_prdcdad,
             v_id_lqdcion_antrior,
             p_id_usrio)
          returning id_lqdcion into o_id_lqdcion;
        exception
          when others then
            o_cdgo_rspsta  := 6;
            o_mnsje_rspsta := o_cdgo_rspsta ||
                              '. No fue posible crear el registro de liquidación.';
            pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                  p_id_impsto  => null,
                                  p_nmbre_up   => v_nmbre_up,
                                  p_nvel_log   => v_nvel,
                                  p_txto_log   => (o_mnsje_rspsta || ' Error: ' ||
                                                  sqlerrm),
                                  p_nvel_txto  => 3);
            return;
        end;                                                                   

        --Busca los Conceptos de la Liquidación
        select i.id_cncpto
             , i.id_impsto_acto_cncpto
             , i.dscrpcion_cncpto --
          bulk collect 
          into v_cncptos
          from v_df_i_impuestos_acto_concepto i
         where i.id_impsto_acto = (
                                        select c.id_impsto_acto
                                          from gi_d_dclrcnes_vgncias_frmlr a
                                          join gi_d_dclrcnes_tpos_vgncias b
                                            on a.id_dclrcion_tpo_vgncia     = b.id_dclrcion_tpo_vgncia
                                          join gi_d_declaraciones_tipo c
                                            on b.id_dclrcn_tpo              = c.id_dclrcn_tpo
                                         where a.id_dclrcion_vgncia_frmlrio = v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio
                                  )
           and i.vgncia  = v_gi_g_declaraciones.vgncia
           and i.id_prdo = v_gi_g_declaraciones.id_prdo
           and i.actvo   = 'S'
      order by i.orden;

        --Verifica si Existen Conceptos por Liquidar
        if( v_cncptos.count = 0 ) then 
            o_cdgo_rspsta  := 7;
            o_mnsje_rspsta := o_cdgo_rspsta || '. No se encuentra parametrizado los actos conceptos en el sistema.';
            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                 , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
            return;
        end if;

        declare
          v_idntfccion si_c_sujetos.idntfccion%type;
          v_vlor       clob;
        begin

          --Busca la Identificación del Sujeto Impuesto
          select a.idntfccion
            into v_idntfccion
            from si_c_sujetos a
           where a.id_sjto = (
                                  select b.id_sjto
                                    from si_i_sujetos_impuesto b
                                   where b.id_sjto_impsto = v_gi_g_declaraciones.id_sjto_impsto
                             );

          --Busca la Homologación del Tipo de Sujeto
          pkg_gi_declaraciones.prc_co_homologacion( p_cdgo_clnte    => p_cdgo_clnte
                                                  , p_cdgo_hmlgcion => 'PRD'
                                                  , p_cdgo_prpdad   => 'TST'
                                                  , p_id_dclrcion   => v_gi_g_declaraciones.id_dclrcion
                                                  , o_vlor          => v_vlor
                                                  , o_cdgo_rspsta   => o_cdgo_rspsta
                                                  , o_mnsje_rspsta  => o_mnsje_rspsta ); 

          --Verifica si Hubo Error
          if( o_cdgo_rspsta <> 0 ) then 
              o_cdgo_rspsta  := 8;
              o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración #[' || v_gi_g_declaraciones.id_dclrcion || '], no fue posible encontrar la homologación del tipo de sujeto.';
              pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
              return;
          end if;

  --Busca la Fecha de Vencimiento de la Declaración
          begin
            select a.indcdor_dlneacion
              into v_indcdor_dlneacion
              from gi_d_dclrcnes_vgncias_frmlr a
             where a.id_dclrcion_vgncia_frmlrio =
                   v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio;
          exception
            when too_many_rows then
              o_cdgo_rspsta  := 14;
              o_mnsje_rspsta := o_cdgo_rspsta ||
                                '. Error al consultar el indicado de delineación Urbana, existe más de un registro asociado a la vigencia. Validar la parametrica de Formularios por periodo';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                    p_id_impsto  => null,
                                    p_nmbre_up   => v_nmbre_up,
                                    p_nvel_log   => v_nvel,
                                    p_txto_log   => o_mnsje_rspsta,
                                    p_nvel_txto  => 3);
              return;
            when no_data_found then
              o_cdgo_rspsta  := 15;
              o_mnsje_rspsta := o_cdgo_rspsta ||
                                '. Error al consultar el indicado de delineación Urbana, no existe registro asociado a la vigencia.  Validar la parametrica de Formularios por periodo';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                    p_id_impsto  => null,
                                    p_nmbre_up   => v_nmbre_up,
                                    p_nvel_log   => v_nvel,
                                    p_txto_log   => o_mnsje_rspsta,
                                    p_nvel_txto  => 3);
              --return;
            when others then
              o_cdgo_rspsta  := 16;
              o_mnsje_rspsta := o_cdgo_rspsta ||       '.222 Error al consultar el indicado de delineación Urbana.';
              pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                    p_id_impsto  => null,
                                    p_nmbre_up   => v_nmbre_up,
                                    p_nvel_log   => v_nvel,
                                    p_txto_log   => o_mnsje_rspsta,
                                    p_nvel_txto  => 3);
              return;
          end;
          o_mnsje_rspsta := o_cdgo_rspsta ||
                                'v_indcdor_dlneacion => '||v_indcdor_dlneacion;

           pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,p_id_impsto  => null,p_nmbre_up => v_nmbre_up,p_nvel_log=> v_nvel, p_txto_log => o_mnsje_rspsta,p_nvel_txto  => 3);
      
          if (v_indcdor_dlneacion = 'N') then
            v_fcha_vncmnto := pkg_gi_declaraciones.fnc_co_fcha_lmte_dclrcion(p_id_dclrcion_vgncia_frmlrio => v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio,
                                                                             p_idntfccion                 => v_idntfccion,
                                                                             p_id_sjto_tpo                => to_char(v_vlor));
               
            pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,p_id_impsto  => null,p_nmbre_up => v_nmbre_up,p_nvel_log=> v_nvel, p_txto_log => 'v_fcha_vncmnto => '|| v_fcha_vncmnto, p_nvel_txto  => 3);  
            -- DBMS_OUTPUT.PUT_LINE('v_fcha_fnal: '||v_fcha_fnal) ;
      
      
          else
            --v_fcha_fnal :=  to_timestamp(p_fcha_expdcion, 'dd/mm/yyyy') ;
            --Busca la Homologación del Tipo de Sujeto
            pkg_gi_declaraciones.prc_co_homologacion(p_cdgo_clnte    => p_cdgo_clnte,
                                                     p_cdgo_hmlgcion => 'PRD',
                                                     p_cdgo_prpdad   => 'FEX',
                                                     p_id_dclrcion   => v_gi_g_declaraciones.id_dclrcion,
                                                     o_vlor          => v_fcha_vncmiento_dlneacion,
                                                     o_cdgo_rspsta   => o_cdgo_rspsta,
                                                     o_mnsje_rspsta  => o_mnsje_rspsta);
                                                     
             v_fcha_vncmnto :=   pkg_gi_declaraciones_funciones.fnc_ca_fecha_limite 	(	p_cdgo_clnte                    => p_cdgo_clnte,
                                                        p_id_dclrcion_vgncia_frmlrio	=> v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio,
                                                        p_fcha_expdcion 				=> v_fcha_vncmiento_dlneacion) ;                                         
            --v_fcha_vncmnto := v_fcha_vncmiento_dlneacion;
            o_mnsje_rspsta := 'v_fcha_vncmiento_dlneacion' ||
                              v_fcha_vncmiento_dlneacion;
            pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                  p_id_impsto  => null,
                                  p_nmbre_up   => v_nmbre_up,
                                  p_nvel_log   => v_nvel,
                                  p_txto_log   => o_mnsje_rspsta,
                                  p_nvel_txto  => 3);
          end if;
          
          --Verifica si la Fecha de Vencimiento no es Nula
          if( v_fcha_vncmnto is null ) then 
              o_cdgo_rspsta  := 9;
              o_mnsje_rspsta := o_cdgo_rspsta || '. Para la identificación #' || v_idntfccion || ', no fue posible encontrar la fecha de vencimiento. '   ||v_vlor
               ||'-formulario- '||v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio;
              pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
              return;
          end if;
        end;

        --Recorre la Colección de Conceptos
        for i in 1..v_cncptos.count loop
            declare
                v_vlor_clcldo gi_g_liquidaciones_concepto.vlor_clcldo%type;
                v_vlor_lqddo  gi_g_liquidaciones_concepto.vlor_lqddo%type;
                v_trfa        number;
            begin      
                --Verifica si Existe el Concepto en Declaración
                begin
                    select a.bse
                         , nvl(a.bse,0)
                         , a.trfa
                      into v_vlor_clcldo
                         , v_vlor_lqddo
                         , v_trfa
                      from table ( pkg_gi_declaraciones_utlddes.fnc_co_lqdcion_acto_cncpto( p_id_dclrcion => p_id_dclrcion )) a
                     where a.id_impsto_acto_cncpto = v_cncptos(i).id_impsto_acto_cncpto;
                exception
                    when others then
                        o_cdgo_rspsta  := 10;
                        o_mnsje_rspsta := o_cdgo_rspsta || '. Error al intentar consultar la homologación de conceptos en impuestos acto. '||v_cncptos(i).dscrpcion_cncpto ;-- p_id_dclrcion;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                            , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                        return;
                end;

                --Inserta el Registro de Liquidación Concepto
                begin
                     insert into gi_g_liquidaciones_concepto ( id_lqdcion , id_impsto_acto_cncpto , vlor_lqddo , vlor_clcldo , trfa 
                                                             , bse_cncpto , txto_trfa , vlor_intres , indcdor_lmta_impsto , fcha_vncmnto )
                                                      values ( o_id_lqdcion , v_cncptos(i).id_impsto_acto_cncpto , v_vlor_lqddo , v_vlor_clcldo , v_trfa 
                                                             , v_vlor_lqddo , ( v_trfa || '/' || g_divisor ) , 0 , 'N' , v_fcha_vncmnto );
                exception 
                      when others then
                           o_cdgo_rspsta  := 11;
                           o_mnsje_rspsta := sqlerrm; --o_cdgo_rspsta || '. No fue posible crear el registro de liquidación concepto.';
                           pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                           return;
                end;

                --Actualiza el Valor Total de la Liquidación
                update gi_g_liquidaciones 
                   set vlor_ttal  = nvl( vlor_ttal , 0 ) + v_vlor_lqddo
                 where id_lqdcion = o_id_lqdcion;

            exception
                 when no_data_found then
                      o_cdgo_rspsta  := 12;
                      o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración #' || v_gi_g_declaraciones.nmro_cnsctvo || ', no se encuentra el acto concepto homologado id#[' || v_cncptos(i).id_impsto_acto_cncpto || '].';
                      pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                      return;
                 when too_many_rows then
                      o_cdgo_rspsta  := 13;
                      o_mnsje_rspsta := o_cdgo_rspsta || '. Para la declaración #' || v_gi_g_declaraciones.nmro_cnsctvo || ', existe mas de un concepto acto homologado id#[' || v_cncptos(i).id_impsto_acto_cncpto || '].';
                      pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                      return;
                when others then
                      o_cdgo_rspsta  := 13;
                      o_mnsje_rspsta := 'Error: '||sqlerrm; --o_cdgo_rspsta || '. Para la declaración #' || v_gi_g_declaraciones.nmro_cnsctvo || ', existe mas de un concepto acto homologado id#[' || v_cncptos(i).id_impsto_acto_cncpto || '].';
                      pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                      return;
            end;             
        end loop;

        --Inactiva la Liquidación Anterior
        update gi_g_liquidaciones
           set cdgo_lqdcion_estdo = 'I'
         where id_lqdcion         = v_id_lqdcion_antrior;

        --Actualiza la Liquidación a Declaración
        update gi_g_declaraciones
           set id_lqdcion  = o_id_lqdcion
         where id_dclrcion = p_id_dclrcion;

        o_mnsje_rspsta := 'Fin del procedimiento ' || v_nmbre_up;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 1 );

        o_mnsje_rspsta := 'Liquidación creada con éxito #' || o_id_lqdcion || '.';  

    exception
         when others then
              o_cdgo_rspsta  := 99;
              o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible liquidar la declaración #[' || p_id_dclrcion || '], inténtelo más tarde.';
              pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );    
    end prc_ge_lqdcion_pntual_dclrcion;
