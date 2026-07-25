 /*
  * @Descripcion  : Aplicacion de Recaudo - Declaracion
  * @Creacion     : 01/08/2018
  * @Modificacion : 11/06/2019
  * @Modificacion2 : 22/07/2024 @Luis Ariza
  */

    procedure prc_ap_declaracion( p_id_usrio     in  sg_g_usuarios.id_usrio%type 
                                , p_cdgo_clnte   in  df_s_clientes.cdgo_clnte%type 
                                , p_id_rcdo      in  re_g_recaudos.id_rcdo%type
                                , p_vlor_sldo_fvor in number default 0
                                , o_id_sldo_fvor out gf_g_saldos_favor.id_sldo_fvor%type
                                , o_cdgo_rspsta  out number
                                , o_mnsje_rspsta out varchar2 );
						   
	
  /*
  * @Descripcion  : Aplicacion de Recaudo - Declaracion
  * @Creacion     : 01/08/2018
  * @Modificacion : 11/06/2019
  * @Modificacion2 : 22/07/2024 @Luis Ariza
  */

	procedure prc_ap_declaracion( p_id_usrio     in  sg_g_usuarios.id_usrio%type 
                                , p_cdgo_clnte   in  df_s_clientes.cdgo_clnte%type 
                                , p_id_rcdo      in  re_g_recaudos.id_rcdo%type
                                , p_vlor_sldo_fvor in number default 0
                                , o_id_sldo_fvor out gf_g_saldos_favor.id_sldo_fvor%type
                                , o_cdgo_rspsta  out number
                                , o_mnsje_rspsta out varchar2 )
    as
        v_nvel               number;
        v_nmbre_up           sg_d_configuraciones_log.nmbre_up%type := 'pkg_re_recaudos.prc_ap_declaracion';
        v_re_g_recaudos      re_g_recaudos%rowtype;
        v_gi_g_declaraciones gi_g_declaraciones%rowtype;
        v_cdgo_sldo_fvor_tpo gf_g_saldos_favor.cdgo_sldo_fvor_tpo%type;
        v_json_crtra         clob;
        v_json_dscnto        clob;
        v_json_object        json_object_t;
        v_json               clob;
        v_vlor_aplcdo        number := 0;
        v_vlor_sldo_cptal    number;
        v_vlor_rcdo          number; --variable que contiene el valor del recaudo más el valor p_vlor_sldo_fvor.
    begin

        --Respuesta Exitosa
        o_cdgo_rspsta := 0;

        --Determinamos el Nivel del Log de la UP
        v_nvel := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up );

        o_mnsje_rspsta := 'Inicio del procedimiento ' || v_nmbre_up;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 1 );

        --Verifica si el Recaudo Existe                    
        begin 
            select /*+ RESULT_CACHE */ 
                   a.*
              into v_re_g_recaudos 
              from re_g_recaudos a
             where a.id_rcdo            = p_id_rcdo
               and a.cdgo_rcdo_estdo    = 'RG'
               and a.cdgo_rcdo_orgn_tpo = 'DL';
        exception 
              when no_data_found then
                   o_cdgo_rspsta  := 1;
                   o_mnsje_rspsta := o_cdgo_rspsta || '. El recaudo #' || p_id_rcdo ||' con origen [DL], no se encuentra en estado registrado.';
                   pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                        , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                   return;
        end;  


        --Verifica si Existe el Documento de Pago
        begin
            select /*+ RESULT_CACHE */ 
                   a.*
              into v_gi_g_declaraciones
              from gi_g_declaraciones a
             where id_dclrcion = v_re_g_recaudos.id_orgen;
        exception
             when no_data_found then
                  o_cdgo_rspsta  := 2;
                  o_mnsje_rspsta := o_cdgo_rspsta || '. El documento de declaracion #' || v_re_g_recaudos.id_orgen ||', no existe en el sistema.';
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                  return;
        end;                     

        --Json de Cartera de la Declaracion
        select json_object
             ( 'carteras' value 
                            json_arrayagg( 
                                           json_object( 'vgncia' value a.vgncia 
                                                      , 'prdo' value a.prdo 
                                                      , 'id_prdo' value a.id_prdo 
                                                      , 'cdgo_prdcdad' value a.cdgo_prdcdad 
                                                      , 'id_cncpto' value a.id_cncpto 
                                                      , 'cdgo_cncpto' value a.cdgo_cncpto 
                                                      , 'id_mvmnto_fncro' value a.id_mvmnto_fncro 
                                                      , 'vlor_sldo_cptal' value a.vlor_sldo_cptal 
                                                      , 'id_impsto_acto_cncpto' value a.id_impsto_acto_cncpto
                                                      , 'fcha_vncmnto' value a.fcha_vncmnto
                                                      , 'cdgo_mvmnto_orgn' value a.cdgo_mvmnto_orgn
                                                      , 'id_orgen' value a.id_orgen
                                                      , 'id_sjto_impsto' value a.id_sjto_impsto) 
                                              returning clob
                                         )
              absent on null
              returning clob
            ) as json
            , nvl( sum(a.vlor_sldo_cptal) , 0 )
         into v_json_crtra
            , v_vlor_sldo_cptal
         from v_gf_g_cartera_x_concepto a
        where a.cdgo_clnte        = p_cdgo_clnte
          and a.id_impsto         = v_gi_g_declaraciones.id_impsto
          and a.id_impsto_sbmpsto = v_gi_g_declaraciones.id_impsto_sbmpsto
          and a.id_sjto_impsto    = v_gi_g_declaraciones.id_sjto_impsto
          and a.id_mvmnto_fncro  in (
                                            select c.id_mvmnto_fncro
                                              from gi_g_dclrcnes_mvmnto_fnncro b
                                              join gf_g_movimientos_detalle c
                                                on b.id_mvmnto_dtlle = c.id_mvmnto_dtlle 
                                             where b.id_dclrcion     = v_re_g_recaudos.id_orgen
                                               and b.id_mvmnto_dtlle is not null
                                          group by c.id_mvmnto_fncro
                                    )
          and a.vlor_sldo_cptal > 0;

          if(v_vlor_sldo_cptal > 0 and v_json_crtra = '{}') then 
            o_cdgo_rspsta  := 3;
            o_mnsje_rspsta := o_cdgo_rspsta || '. ' || 'No se pudo obtener la cartera a la que se le va aplicar el recaudo. Intentelo mas tarde';
            return;
          end if;


pkg_sg_log.prc_rg_log( p_cdgo_clnte ,  null ,v_nmbre_up, v_nvel , 'v_json_crtra: '||v_json_crtra , 3 );
pkg_sg_log.prc_rg_log( p_cdgo_clnte ,  null ,v_nmbre_up, v_nvel , 'v_json_crtra: '||v_json_crtra , 3 );
                                       
        --Json de Descuentos de la Declaracion
        select json_object( 
                'descuentos' value 
                                json_arrayagg ( 
                                                json_object( 'id_mvmnto_fncro' value a.id_mvmnto_fncro 
                                                           , 'id_impsto_acto_cncpto' value a.id_impsto_acto_cncpto   
                                                           , 'id_cncpto' value a.id_cncpto 
                                                           , 'id_cncpto_rlcnal' value a.id_cncpto_rlcnal 
                                                           , 'vlor_dscnto' value a.vlor_dscnto ) 
                                                   returning clob
                                              ) 
                absent on null
                returning clob
             )  as json
          into v_json_dscnto
          from (
                     select b.id_mvmnto_fncro
                          , b.id_impsto_acto_cncpto
                          , max(a.id_cncpto) as id_cncpto
                          , a.id_cncpto_rlcnal  
                          , sum(a.vlor_hber) as vlor_dscnto
                       from gi_g_dclrcnes_mvmnto_fnncro a
                       join gf_g_movimientos_detalle b
                         on a.id_mvmnto_dtlle = b.id_mvmnto_dtlle
                      where a.vlor_hber > 0
                        and a.id_dclrcion = v_gi_g_declaraciones.id_dclrcion
                   group by b.id_mvmnto_fncro
                          , b.id_impsto_acto_cncpto
                          , a.id_cncpto_rlcnal
             ) a;
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte ,  null ,v_nmbre_up, v_nvel , 'v_json_dscnto: '||v_json_dscnto , 3 );

           if ( v_gi_g_declaraciones.id_dclrcion_crrccion is not null) then
                    v_json_dscnto := '{}';
                     o_cdgo_rspsta  := 3;
                    o_mnsje_rspsta := o_cdgo_rspsta || '. ' || 'Se deja el json descuento vacio, para no aplicar dos veces descuentos cuando es una corrección';
                     pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                     , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
           end if;

        --Asigna el Json al Objeto
        v_json_object := json_object_t(v_json_crtra);
        --Merge de Json de Cartera Documento y Descuentos
        v_json_object.mergepatch( json_object_t(v_json_dscnto));
        --Json de Aplicador
        v_json := v_json_object.to_clob();

        --Se guarda una foto de como se encontraba la cartera antes de aplicar el recaudo
        begin
            insert into re_g_recaudos_cartera (id_rcdo,   json_crtra) 
                                        values(p_id_rcdo, v_json);
        exception
            when others then
                o_cdgo_rspsta  := 4;
                o_mnsje_rspsta := o_cdgo_rspsta || '. ' || 'No se pudo guardar la foto de la cartera'|| sqlerrm;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                     , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                return;
        end;
 
        --Cursor de Cartera Aplicada
        v_vlor_rcdo := v_re_g_recaudos.vlor + p_vlor_sldo_fvor ;
        for c_crtra in (
                            select a.*
                             -- from table ( pkg_re_recaudos.prc_ap_recaudo_prprcnal( p_cdgo_clnte        => p_cdgo_clnte
                              from table ( pkg_re_recaudos.prc_ap_recaudo_prprcnal_correccion( p_cdgo_clnte        => p_cdgo_clnte
                                                                                  , p_id_impsto         => v_gi_g_declaraciones.id_impsto
                                                                                  , p_id_impsto_sbmpsto => v_gi_g_declaraciones.id_impsto_sbmpsto
                                                                                  , p_fcha_vncmnto      => v_gi_g_declaraciones.fcha_prsntcion_pryctda
                                                                                  , p_vlor_rcdo         => v_vlor_rcdo --  v_re_g_recaudos.vlor
                                                                                  , p_json_crtra        => v_json
                                                                                  , p_id_dclrcion_crrccion => v_gi_g_declaraciones.id_dclrcion_crrccion)) a
                       ) loop

            declare
                v_indcdor_mvmnto_blqdo gf_g_movimientos_financiero.indcdor_mvmnto_blqdo%type;
                v_cdgo_trza_orgn       gf_g_movimientos_traza.cdgo_trza_orgn%type;
                v_id_orgen             gf_g_movimientos_traza.id_orgen%type;
                v_obsrvcion_blquo      gf_g_movimientos_traza.obsrvcion%type;
            begin


                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'EN EL FOR  DE c_crtra pkg_re_recaudos.prc_ap_recaudo_prprcnal: '||c_crtra.cdgo_mvmnto_tpo, 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'EN EL FOR  DE c_crtra.vlor_hber: '||c_crtra.vlor_hber, 1 );

                --Saldo a Favor, Pago Capital y Pago Interes
                if( c_crtra.cdgo_mvmnto_tpo in ( 'SF' , 'PC' , 'PI'/*, 'DC','DI'*/ )) then
                    v_vlor_aplcdo := v_vlor_aplcdo + c_crtra.vlor_sldo_fvor + c_crtra.vlor_hber;                    
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'v_vlor_aplcdo: '||v_vlor_aplcdo, 1 ); 
                end if;

                --Indicador de Saldo a Favor
                if( c_crtra.cdgo_mvmnto_tpo = 'SF' ) then

                    --Pago en Exceso
                    v_cdgo_sldo_fvor_tpo := 'PEE';
                        --Esta Pendiente por Confirmar el Estado Anulado
                    if( not v_gi_g_declaraciones.cdgo_dclrcion_estdo in ( 'REG' , 'AUT' , 'ANU' )) then 
                        --Pago Doble
                        v_cdgo_sldo_fvor_tpo := 'SPD';
                    end if;

                    --Up Registro Saldo a Favor
                    pkg_re_recaudos.prc_rg_saldo_favor( p_id_usrio           => p_id_usrio
                                                      , p_cdgo_clnte         => p_cdgo_clnte
                                                      , p_id_impsto          => v_gi_g_declaraciones.id_impsto
                                                      , p_id_impsto_sbmpsto  => v_gi_g_declaraciones.id_impsto_sbmpsto
                                                      , p_id_sjto_impsto     => v_gi_g_declaraciones.id_sjto_impsto
                                                      , p_id_rcdo            => v_re_g_recaudos.id_rcdo
                                                      , p_id_orgen           => v_re_g_recaudos.id_orgen
                                                      , p_cdgo_rcdo_orgn_tpo => v_re_g_recaudos.cdgo_rcdo_orgn_tpo
                                                      , p_cdgo_sldo_fvor_tpo => v_cdgo_sldo_fvor_tpo
                                                      , p_vlor_sldo_fvor     => c_crtra.vlor_sldo_fvor
                                                      , p_obsrvcion          => 'Saldo a favor, declaracion #' || v_gi_g_declaraciones.nmro_cnsctvo || ' por valor de ' || to_char( c_crtra.vlor_sldo_fvor , 'FM$999G999G999G999G999G999G990')
                                                      , o_id_sldo_fvor       => o_id_sldo_fvor
                                                      , o_cdgo_rspsta        => o_cdgo_rspsta
                                                      , o_mnsje_rspsta       => o_mnsje_rspsta );

                    --Verifica si Hubo Error
                    if( o_cdgo_rspsta <> 0 ) then 
                        o_cdgo_rspsta  := 5;
                        o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                        return;
                    end if;  
                    
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'Registró SALDO A FAVOR: '||o_id_sldo_fvor, 1 );
                    continue;
                end if;

                --Up que Consulta si la Cartera esta Bloqueada
                pkg_gf_movimientos_financiero.prc_co_movimiento_bloqueada( p_cdgo_clnte           => p_cdgo_clnte
                                                                         , p_id_sjto_impsto       => v_gi_g_declaraciones.id_sjto_impsto
                                                                         , p_vgncia               => c_crtra.vgncia
                                                                         , p_id_prdo              => c_crtra.id_prdo
                                                                         , p_id_orgen             => c_crtra.id_orgen 
                                                                         , o_indcdor_mvmnto_blqdo => v_indcdor_mvmnto_blqdo
                                                                         , o_cdgo_trza_orgn       => v_cdgo_trza_orgn 
                                                                         , o_id_orgen             => v_id_orgen 
                                                                         , o_obsrvcion_blquo      => v_obsrvcion_blquo
                                                                         , o_cdgo_rspsta          => o_cdgo_rspsta 
                                                                         , o_mnsje_rspsta         => o_mnsje_rspsta );

                --Verifica si Hubo Error
                if( o_cdgo_rspsta <> 0 ) then 
                    o_cdgo_rspsta  := 6;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                         , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                    o_mnsje_rspsta := 'No fue posible consultar si la cartera del sujeto impuesto, se encuentra bloqueda.';
                    return;
                end if;

                --Verifica si la Cartera se Encuentra Bloqueada
                if( v_indcdor_mvmnto_blqdo = 'S' ) then
                    o_cdgo_rspsta  := 7;
                    o_mnsje_rspsta := 'No fue posible aplicar el recaudo, ya que el sujeto impuesto posee la vigencia ' || c_crtra.vgncia || ' bloqueada,' || lower(v_obsrvcion_blquo) || '.';
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                         , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                    return;
                end if;

                --Inserta los Movimientos Financiero
                begin
                    insert into gf_g_movimientos_detalle ( id_mvmnto_fncro , cdgo_mvmnto_orgn , id_orgen , cdgo_mvmnto_tpo , vgncia
                                                         , id_prdo , cdgo_prdcdad , fcha_mvmnto , id_cncpto , id_cncpto_csdo
                                                         , vlor_dbe , vlor_hber , actvo , gnra_intres_mra , fcha_vncmnto , id_impsto_acto_cncpto )
                                                  values ( c_crtra.id_mvmnto_fncro , g_cdgo_mvmnto_orgn , p_id_rcdo , c_crtra.cdgo_mvmnto_tpo , c_crtra.vgncia
                                                         , c_crtra.id_prdo , c_crtra.cdgo_prdcdad , systimestamp , c_crtra.id_cncpto , c_crtra.id_cncpto_csdo 
                                                         , c_crtra.vlor_dbe , c_crtra.vlor_hber , 'S' , c_crtra.gnra_intres_mra , c_crtra.fcha_vncmnto , c_crtra.id_impsto_acto_cncpto );  
                                                         
                                                         
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'id_cncpto: '||c_crtra.id_cncpto, 1 );
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'c_crtra.vlor_dbe: '||c_crtra.vlor_dbe|| ' - c_crtra.vlor_hber: '||c_crtra.vlor_hber, 1 );
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'id_cncpto: '||o_id_sldo_fvor, 1 );
                exception
                     when others then
                          o_cdgo_rspsta  := 8;
                          o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible crear el movimiento financiero para la declaracion.';
                          pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                               , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                          return;
                end;
            end;
        end loop;

        
        --Verifica el Valor del Recaudo contra El Valor Aplicado
        --if( v_re_g_recaudos.vlor <> v_vlor_aplcdo ) then 
        if ( (v_re_g_recaudos.vlor + p_vlor_sldo_fvor) <> v_vlor_aplcdo) then        
            o_cdgo_rspsta  := 9;
            o_mnsje_rspsta := 'No fue posible aplicar el recaudo, ya que el valor aplicado ' || to_char( v_vlor_aplcdo , 'FM$999G999G999G999G999G999G990') || ' no corresponde al del recaudo ' || to_char( v_re_g_recaudos.vlor , 'FM$999G999G999G999G999G999G990') || '.';
            return;
        end if;

        o_mnsje_rspsta := 'Fin del procedimiento ' || v_nmbre_up;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 1 );

        o_mnsje_rspsta := 'Declaracion aplicada con exito.';

    exception
         when others then
              o_cdgo_rspsta  := 10;
              o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible aplicar el recaudo #[' || p_id_rcdo || '] declaracion, intentelo mas tarde.'||sqlerrm;
              pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );     
    end prc_ap_declaracion;
