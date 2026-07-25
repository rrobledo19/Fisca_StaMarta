/*
  * @Descripcion  : Aplicacion de Recaudo - Proporcional
  * @Creacion     : 01/08/2018
  * @Modificacion : 11/06/2019 
  * @Modificación : ?????   @Nivis
  * @Modificacion2 : 15/08/2024 @Luis Ariza
    Se agrego el parametro p_cdgo_orgen para identificar cuando el origen del recaudo es del modulo de declaraciones.
    Permitiendo determinar la aplicación correcta del calculo de interes y descuentos de las declaraciones.
  */

	function prc_ap_recaudo_prprcnal_correccion(p_cdgo_clnte        in df_s_clientes.cdgo_clnte%type,
                                               p_id_impsto         in df_c_impuestos.id_impsto%type,
                                               p_id_impsto_sbmpsto in df_i_impuestos_subimpuesto.id_impsto_sbmpsto%type,
                                               p_fcha_vncmnto      in date,
                                               p_vlor_rcdo         in number,
                                               p_json_crtra        in clob,
											   p_id_dclrcion_crrccion in number default null,
                                               p_id_dcmnto         in number default null)
    return g_ap_rcdo pipelined ;                                                  
                                           
 
						   
	
    /*
	  * @Descripcion  : Aplicacion de Recaudo - Proporcional
	  * @Creacion     : 01/08/2018
	  * @Modificacion : 11/06/2019 
	  * @Modificación : ?????   @Nivis
	  * @Modificacion2 : 15/08/2024 @Luis Ariza
		Se agrego el parametro p_cdgo_orgen para identificar cuando el origen del recaudo es del modulo de declaraciones.
		Permitiendo determinar la aplicación correcta del calculo de interes y descuentos de las declaraciones.
    */
    
      function prc_ap_recaudo_prprcnal_correccion(p_cdgo_clnte        in df_s_clientes.cdgo_clnte%type,
                                               p_id_impsto         in df_c_impuestos.id_impsto%type,
                                               p_id_impsto_sbmpsto in df_i_impuestos_subimpuesto.id_impsto_sbmpsto%type,
                                               p_fcha_vncmnto      in date,
                                               p_vlor_rcdo         in number,
                                               p_json_crtra        in clob,
                                               p_id_dclrcion_crrccion in number default null,
                                               p_id_dcmnto         in number default null)
    return g_ap_rcdo
    pipelined is
    type t_crtra is record(
      vgncia                  df_s_vigencias.vgncia%type,
      prdo                    df_i_periodos.prdo%type,
      id_prdo                 df_i_periodos.id_prdo%type,
      cdgo_prdcdad            df_i_periodos.cdgo_prdcdad%type,
      id_cncpto               df_i_conceptos.id_cncpto%type,
      cdgo_cncpto             df_i_conceptos.cdgo_cncpto%type,
      id_mvmnto_fncro         gf_g_movimientos_financiero.id_mvmnto_fncro%type,
      id_impsto_acto_cncpto   df_i_impuestos_acto_concepto.id_impsto_acto_cncpto%type,
      fcha_vncmnto            gf_g_movimientos_detalle.fcha_mvmnto%type,
      id_cncpto_csdo          gf_g_movimientos_detalle.id_cncpto_csdo%type,
      gnra_intres_mra         gf_g_movimientos_detalle.gnra_intres_mra%type,
      crtra_vlor_cptal        number,
      crtra_vlor_intres       number,
      clclo_dscnto_intres     number, --NUEVO
      vlor_sldo_cptal         number,
      vlor_intres             number,
      vlor_dscnto_cptal       number,
      id_cncpto_dscnto_cptal  df_i_conceptos.id_cncpto%type,
      vlor_dscnto_intres      number,
      id_cncpto_dscnto_intres df_i_conceptos.id_cncpto%type,
      cdgo_mvmnto_orgn        gf_g_movimientos_financiero.cdgo_mvmnto_orgn%type,
      id_orgen                gf_g_movimientos_financiero.id_orgen%type,
      vlor_ttal               number,
      id_cncpto_intres_mra   number);

    type r_crtra is table of t_crtra;
    v_crtra          r_crtra;
    r_ap_rcdo        g_ap_rcdo := g_ap_rcdo();
    v_vlor_rcdo      number := p_vlor_rcdo; --Valor de Recaudo
    v_indcdor_cnvnio varchar2(3);

    v_indcdor_inslvncia    varchar2(1); --Insolvencia Acuerdos de Pago
    v_indcdor_clcla_intres varchar2(1); --Insolvencia Acuerdos de Pago
    v_fcha_cngla_intres    date; --Insolvencia Acuerdos de Pago
    v_nvel  number := 6;
    v_nmbre_up  varchar2(100) := 'pkg_re_recaudos.prc_ap_recaudo_prprcnal_correccion';
    
    v_aplca_dscnto varchar2(10);
  begin

    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                         , p_nvel_log => v_nvel , p_txto_log => 'json: '||substr(p_json_crtra,1, 3990) , p_nvel_txto => 1 );
                             
    --Insolvencia Acuerdos de Pago
    select nvl(json_value(p_json_crtra, '$.indcdor_cnvnio'), 'N'),
           nvl(json_value(p_json_crtra, '$.indcdor_inslvncia'), 'N'),
           nvl(json_value(p_json_crtra, '$.indcdor_clcla_intres'), 'S'),
           to_char(TO_TIMESTAMP_TZ(json_value(p_json_crtra,
                                              '$.fcha_cngla_intres'),
                                   'yyyy-mm-dd"T"hh24:mi:ss'),
                   'dd/mm/yyyy') --ojo
      into v_indcdor_cnvnio,
           v_indcdor_inslvncia,
           v_indcdor_clcla_intres,
           v_fcha_cngla_intres
      from dual;

    --DBMS_OUTPUT.PUT_LINE('p_json_crtra convenio = ' || p_json_crtra);

    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'p_cdgo_clnte: '||p_cdgo_clnte , p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'p_id_impsto: '|| p_id_impsto , p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'p_id_impsto_sbmpsto: '|| p_id_impsto_sbmpsto , p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'p_fcha_vncmnto: '|| p_fcha_vncmnto , p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'v_indcdor_cnvnio: '||  v_indcdor_cnvnio, p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'v_indcdor_inslvncia: '|| v_indcdor_inslvncia, p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'v_indcdor_clcla_intres: '|| v_indcdor_clcla_intres, p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'v_fcha_cngla_intres: '|| v_fcha_cngla_intres, p_nvel_txto => 1 );
    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'p_id_dcmnto: '||p_id_dcmnto , p_nvel_txto=> 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'p_json_crtra: '||p_json_crtra , p_nvel_txto=> 6 );

        
    --Almacena Coleccion de Cartera
    with w_a as
     (select *
        from json_table(nvl(p_json_crtra, '[]'),
                        '$.descuentos[*]'
                        columns(id_mvmnto_fncro number path '$.id_mvmnto_fncro',
                                id_impsto_acto_cncpto number path '$.id_impsto_acto_cncpto',
                                id_cncpto number path '$.id_cncpto',
                                id_cncpto_rlcnal number path '$.id_cncpto_rlcnal',
                                vlor_dscnto number path '$.vlor_dscnto',
                                indcdor_intres_bncrio varchar2(3) path '$.indcdor_intres_bncrio',
                                vlor_intres_bncrio number path '$.vlor_intres_bncrio')))
    select a.*, a.vlor_sldo_cptal + a.vlor_intres as vlor_ttal, a.id_cncpto_intres_mra
      bulk collect
      into v_crtra
      from (select a.vgncia,
                   a.prdo,
                   a.id_prdo,
                   a.cdgo_prdcdad,
                   a.id_cncpto,
                   a.cdgo_cncpto,
                   a.id_mvmnto_fncro,
                   a.id_impsto_acto_cncpto,
                   a.fcha_vncmnto,
                   a.id_cncpto_intres_mra,
                   a.gnra_intres_mra,
                   a.vlor_sldo_cptal       as crtra_vlor_cptal,
                   a.vlor_intres           as crtra_vlor_intres,
                   --Calculo Descuento Interes
                  ( select  z.vlor_dscnto
                            from    table(pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo(p_cdgo_clnte             => p_cdgo_clnte,
                                                                                           p_id_impsto              => p_id_impsto,
                                                                                           p_id_impsto_sbmpsto      => p_id_impsto_sbmpsto,
                                                                                           p_vgncia                 => a.vgncia,
                                                                                           p_id_prdo                => a.id_prdo,
                                                                                           p_id_cncpto              => a.id_cncpto_intres_mra,
                                                                                           p_id_sjto_impsto         => a.id_sjto_impsto,
                                                                                           p_fcha_pryccion          => to_date(p_fcha_vncmnto, 'dd/mm/yyyy'),
                                                                                           p_vlor                   => a.vlor_intres ,
                                                                                           p_cdna_vgncia_prdo_pgo   => '{}',
                                                                                           p_cdgo_orgen             => 'DCL'  ))  z
                                                                                           where   z.id_dscnto_rgla is not null) as clclo_dscnto_intres, --Se agrega la linea "where   z.id_dscnto_rgla is not null" para solo traer los registros de descuentos otorgados 
                  
                   (case
                     when a.vlor_sldo_cptal - nvl(b.vlor_dscnto, 0) <= 0 then
                      0
                     when a.vlor_sldo_cptal - nvl(b.vlor_dscnto, 0) > 0 and
                          v_indcdor_cnvnio = 'N' then
                     --else
                      (a.vlor_sldo_cptal - nvl(b.vlor_dscnto, 0))
                     when a.vlor_sldo_cptal - nvl(b.vlor_dscnto, 0) > 0 and
                          v_indcdor_cnvnio = 'S' then
                      a.vlor_sldo_cptal
                   end) as vlor_sldo_cptal
                   --Reconocimiento de los Descuento Interes
                  ,
                   (case
                     when a.vlor_intres - nvl(c.vlor_dscnto, 0) <= 0 then
                      0
                     when (a.vlor_intres - nvl(c.vlor_dscnto, 0) > 0 and
                          nvl(c.indcdor_intres_bncrio, 'M') = 'M' and
                          v_indcdor_cnvnio = 'N') then
                      (a.vlor_intres - nvl(c.vlor_dscnto, 0))
                     when (a.vlor_intres - nvl(c.vlor_dscnto, 0) > 0 and
                          nvl(c.indcdor_intres_bncrio, 'M') = 'M' and
                          v_indcdor_cnvnio = 'S') then
                      a.vlor_intres
                     when (a.vlor_intres - nvl(c.vlor_dscnto, 0) > 0 and
                          nvl(c.indcdor_intres_bncrio, 'M') = 'B' and
                          v_indcdor_cnvnio = 'S') then
                      c.vlor_intres_bncrio
                   end) as vlor_intres
                   --Valor de Descuento Capital
                  ,
                   (case
                     when a.vlor_sldo_cptal - nvl(b.vlor_dscnto, 0) < 0 then
                      a.vlor_sldo_cptal
                     else
                      nvl(b.vlor_dscnto, 0)
                   end) as vlor_dscnto_cptal,
                   b.id_cncpto as id_cncpto_dscnto_cptal
                   --Valor de Descuento Interes
                  ,
                   (case
                     when a.vlor_intres - nvl(c.vlor_dscnto, 0) < 0 then
                      a.vlor_intres
                     else
                      nvl(c.vlor_dscnto, 0)
                   end) as vlor_dscnto_intres,
                   c.id_cncpto as id_cncpto_dscnto_intres,
                   a.cdgo_mvmnto_orgn,
                   a.id_orgen
              from (select a.vgncia,
                           a.prdo,
                           a.id_prdo,
                           a.cdgo_prdcdad,
                           a.id_cncpto,
                           a.cdgo_cncpto,
                           a.id_mvmnto_fncro,
                           a.id_impsto_acto_cncpto,
                           a.fcha_vncmnto,
                           b.id_cncpto_intres_mra,
                           b.gnra_intres_mra,
                           a.vlor_sldo_cptal,                   
                           
                           case
                             when v_indcdor_cnvnio = 'S' and
                                  v_indcdor_inslvncia = 'S' and
                                  v_indcdor_clcla_intres = 'N' then --Insolvencia Acuerdos de Pago
                              0
                             when v_indcdor_cnvnio = 'S' and
                                  v_indcdor_inslvncia = 'S' and
                                  v_indcdor_clcla_intres = 'S' and
                                  v_fcha_cngla_intres is not null then --Insolvencia Acuerdos de Pago
                              pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
                                                                                p_id_impsto         => p_id_impsto,
                                                                                p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
                                                                                p_vgncia            => a.vgncia,
                                                                                p_id_prdo           => a.id_prdo,
                                                                                p_id_cncpto         => a.id_cncpto,
                                                                                p_vlor_cptal        => a.vlor_sldo_cptal,
                                                                                p_indcdor_clclo     => 'CLD',
                                                                                p_cdgo_mvmnto_orgn  => a.cdgo_mvmnto_orgn,
                                                                                p_id_orgen          => a.id_orgen,
                                                                                p_fcha_pryccion     => v_fcha_cngla_intres,
                                                                                p_id_dcmnto         => p_id_dcmnto)

                             when (b.gnra_intres_mra = 'S' and
                                  b.id_cncpto_intres_mra is not null) then
                              pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
                                                                                p_id_impsto         => p_id_impsto,
                                                                                p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
                                                                                p_vgncia            => a.vgncia,
                                                                                p_id_prdo           => a.id_prdo,
                                                                                p_id_cncpto         => a.id_cncpto,
                                                                                p_vlor_cptal        => a.vlor_sldo_cptal,
                                                                                p_indcdor_clclo     => 'CLD',
                                                                                p_cdgo_mvmnto_orgn  => a.cdgo_mvmnto_orgn,
                                                                                p_id_orgen          => a.id_orgen,
                                                                                p_fcha_pryccion     => p_fcha_vncmnto,
                                                                                p_id_dcmnto         => p_id_dcmnto)
                             else
                              0
                           end as vlor_intres,
                           a.cdgo_mvmnto_orgn,
                           a.id_orgen,
                           a.id_sjto_impsto
                      from json_table(nvl(p_json_crtra, '[]'),
                                      '$.carteras[*]'
                                      columns(vgncia number path '$.vgncia',
                                              prdo number path '$.prdo',
                                              id_prdo number path '$.id_prdo',
                                              cdgo_prdcdad varchar2 path
                                              '$.cdgo_prdcdad',
                                              id_cncpto number path
                                              '$.id_cncpto',
                                              cdgo_cncpto varchar2 path
                                              '$.cdgo_cncpto',
                                              id_mvmnto_fncro number path
                                              '$.id_mvmnto_fncro',
                                              vlor_sldo_cptal number path
                                              '$.vlor_sldo_cptal',
                                              id_impsto_acto_cncpto number path
                                              '$.id_impsto_acto_cncpto',
                                              fcha_vncmnto date path
                                              '$.fcha_vncmnto',
                                              cdgo_mvmnto_orgn varchar2 path
                                              '$.cdgo_mvmnto_orgn',
                                              id_orgen varchar2 path
                                              '$.id_orgen',
                                               id_sjto_impsto number path
                                              '$.id_sjto_impsto')) a
                      join df_i_impuestos_acto_concepto b
                        on a.id_impsto_acto_cncpto = b.id_impsto_acto_cncpto
                     where a.vlor_sldo_cptal > 0) a
              left join w_a b
                on a.id_mvmnto_fncro = b.id_mvmnto_fncro
               and a.id_impsto_acto_cncpto = b.id_impsto_acto_cncpto
               and a.id_cncpto = b.id_cncpto_rlcnal
              left join w_a c
                on a.id_mvmnto_fncro = c.id_mvmnto_fncro
               and a.id_impsto_acto_cncpto = c.id_impsto_acto_cncpto
               and a.id_cncpto_intres_mra = c.id_cncpto_rlcnal
             order by a.vgncia, a.prdo, a.cdgo_cncpto) a;
    declare
      v_ttal_cptal        number := 0;
      v_ttal_intres       number := 0;
      v_vlor_ttal         number := 0;
      a_ttal_cptal        number := 0;
      a_ttal_intres       number := 0;
      v_ttal              number := 0;
      v_ap_cptal          number := 0;
      v_ap_intres         number := 0;
      v_ap_rcdo           t_ap_rcdo := t_ap_rcdo();
      v_sldo_na           number := 0;
      v_index             number := 0;
      v_vlor_ttal_dcto    number := 0;
      v_vlor_ttal_dcto_in number := 0;
      v_cncpto_ica          number;
      v_dfrncia_ttal_rcdo   number := 0;
      v_dfrncia_ttal_rcdo_sf number := 0;
    begin


        select  id_cncpto into v_cncpto_ica 
        from    df_i_conceptos 
        where   id_impsto = ( select id_impsto from df_c_impuestos where cdgo_impsto = 'ICA' ) 
        and     cdgo_cncpto = '001';
        
      --Sumatorias de Carteras C y I
      for i in 1 .. v_crtra.count loop
      
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'concepto: '||v_crtra(i).id_cncpto , p_nvel_txto => 1 );
        
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'id_cncpto_intres_mra: '||v_crtra(i).id_cncpto_intres_mra , p_nvel_txto => 1 );
        
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'crtra_vlor_cptal: '||v_crtra(i).crtra_vlor_cptal , p_nvel_txto => 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'crtra_vlor_intres: '||v_crtra(i).crtra_vlor_intres , p_nvel_txto => 1 );
                
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'vlor_sldo_cptalXXXXXXXXX: '||v_crtra(i).vlor_sldo_cptal , p_nvel_txto => 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'vlor_intres: '||v_crtra(i).vlor_intres , p_nvel_txto => 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'clclo_dscnto_intres: '||v_crtra(i).clclo_dscnto_intres , p_nvel_txto => 1 );       
       
        begin
            select case 
                when count(*) > 0 then
                        'S'
                else 
                        'N'
                end  as aplca_dscnto
            into   v_aplca_dscnto
            from   gi_g_dclrcnes_mvmnto_fnncro a 
            WHERE a.id_dclrcion = p_id_dclrcion_crrccion 
            and a.id_cncpto_rlcnal = v_crtra(i).id_cncpto_intres_mra;
        exception
            when    no_data_found   then
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'No encontró descuentos para el concepto interes : '||v_crtra(i).id_cncpto_intres_mra , p_nvel_txto => 1 );       
       
            when    others          then
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'Error al consultar el descuentos para el concepto interes : '||v_crtra(i).id_cncpto_intres_mra , p_nvel_txto => 1 );       

        end;
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'v_aplca_dscnto: '||v_aplca_dscnto, p_nvel_txto => 1 );       

        if p_id_dclrcion_crrccion is not null then
           pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'ES DE CORRECION' , p_nvel_txto => 1 );       
       
            if  v_crtra(i).crtra_vlor_intres - nvl(v_crtra(i).clclo_dscnto_intres, 0)  <= 0 and v_aplca_dscnto = 'S' then
                    v_crtra(i).vlor_intres := 0;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'PUNTO_1' , p_nvel_txto => 1 ); 
            
            elsif (v_crtra(i).crtra_vlor_intres - nvl(v_crtra(i).clclo_dscnto_intres, 0) ) > 0 and  -- nvl(c.indcdor_intres_bncrio, 'M') = 'M' and
                  v_indcdor_cnvnio = 'N' and v_aplca_dscnto = 'S' then   
                  v_crtra(i).vlor_intres :=  (v_crtra(i).vlor_intres - nvl(v_crtra(i).clclo_dscnto_intres, 0));
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'PUNTO_3' , p_nvel_txto => 1 ); 
                  
            elsif (v_crtra(i).crtra_vlor_intres - nvl(v_crtra(i).clclo_dscnto_intres, 0) ) > 0 and
                  --nvl(c.indcdor_intres_bncrio, 'M') = 'M' and
                  v_indcdor_cnvnio = 'S' and v_aplca_dscnto = 'S' then
                  v_crtra(i).vlor_intres := v_crtra(i).vlor_intres; 
                  pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'PUNTO_4' , p_nvel_txto => 1 );        
            
            end if;
        end if;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel ,'vlor_intres nuevo: '||v_crtra(i).vlor_intres , p_nvel_txto => 1 );
                   
                   
        v_ttal_cptal        := v_ttal_cptal + v_crtra(i).vlor_sldo_cptal;
        v_ttal_intres       := v_ttal_intres + v_crtra(i).vlor_intres ;
        
        if p_id_dclrcion_crrccion is not null then
            v_vlor_ttal         := v_vlor_ttal + v_crtra(i).vlor_sldo_cptal + v_crtra(i).vlor_intres;
        else
            v_vlor_ttal         := v_vlor_ttal + v_crtra(i).vlor_ttal;
        end if;
        
        v_vlor_ttal_dcto    := v_vlor_ttal_dcto + v_crtra(i).vlor_dscnto_cptal;
        v_vlor_ttal_dcto_in := v_vlor_ttal_dcto_in + v_crtra(i).vlor_dscnto_intres;
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => 'v_ttal_cptal: '||v_ttal_cptal , p_nvel_txto => 1 );
                             
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => 'v_ttal_intres: '||v_ttal_intres , p_nvel_txto => 1 );
                             
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => 'v_vlor_ttal: '||v_vlor_ttal , p_nvel_txto => 1 );
                             
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                     , p_nvel_log => v_nvel , p_txto_log => 'v_vlor_rcdo: '||v_vlor_rcdo , p_nvel_txto => 1 );                                     
                                     
      end loop;

      -- insert into muerto(v_001, v_002)
      --  values('val_dcto_rcdo', v_vlor_rcdo||','||v_vlor_ttal_dcto||','||v_ttal_intres||','||v_vlor_ttal);
    
        v_dfrncia_ttal_rcdo := v_vlor_ttal - v_vlor_rcdo; 
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Diferencia: '||v_dfrncia_ttal_rcdo , 1 );
        
        if ( v_dfrncia_ttal_rcdo > 0 and v_dfrncia_ttal_rcdo <= 2500 ) then
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Diferencia: '||v_dfrncia_ttal_rcdo , 1 );
            v_ttal_intres := v_ttal_intres - v_dfrncia_ttal_rcdo ;
            v_vlor_ttal   := v_vlor_ttal - v_dfrncia_ttal_rcdo ;
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_ttal_intres Diferencia: '||v_ttal_intres , 1 );
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_vlor_ttal Diferencia: '||v_vlor_ttal , 1 );            
        end if;
    
    
    
    if v_dfrncia_ttal_rcdo < 0 then
        if (v_dfrncia_ttal_rcdo * (1-2) ) > 0 and (v_dfrncia_ttal_rcdo * (1-2) ) <= 2500 then
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro en else Diferencia: '||v_dfrncia_ttal_rcdo , 1 );
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Diferencia: '||v_dfrncia_ttal_rcdo , 1 );
            if v_ttal_intres >= 0 then
                v_ttal_intres := v_ttal_intres + (v_dfrncia_ttal_rcdo * (1-2) );
                v_vlor_ttal   := v_vlor_ttal +   (v_dfrncia_ttal_rcdo * (1-2) ) ;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_ttal_intres Diferencia: '||v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_vlor_ttal Diferencia: '||v_vlor_ttal , 1 );
            else
                v_ttal_cptal := v_ttal_cptal + (v_dfrncia_ttal_rcdo * (1-2) );
                v_vlor_ttal   := v_vlor_ttal +   (v_dfrncia_ttal_rcdo * (1-2) ) ;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_ttal_intres Diferencia: '||v_ttal_cptal , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_vlor_ttal Diferencia: '||v_vlor_ttal , 1 );
            
            end if;
            
          --Determina si Existe Saldo a Favor
           pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_vlor_rcdo =>  '||v_vlor_rcdo , 1 );
           pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_vlor_ttal =>  '||v_vlor_ttal , 1 );
       end if;
    end if;
      
     
     
     /* v_dfrncia_ttal_rcdo_sf :=  v_vlor_rcdo - v_vlor_ttal; 
      if (v_dfrncia_ttal_rcdo > 0 and v_dfrncia_ttal_rcdo <= 1000) then
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_dfrncia_ttal_rcdo_sf =>  '||v_dfrncia_ttal_rcdo_sf , 1 );
        
        v_dfrncia_ttal_rcdo_sf := v_vlor_rcdo - v_dfrncia_ttal_rcdo_sf ;
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Valor final recaudo =>  '||v_dfrncia_ttal_rcdo_sf , 1 );

      end if ; */
    
    
      if (v_vlor_rcdo > v_vlor_ttal) then
        v_ap_rcdo.cdgo_mvmnto_tpo := 'SF';
        v_ap_rcdo.vlor_sldo_fvor  := (v_vlor_rcdo - v_vlor_ttal);
        v_vlor_rcdo               := v_vlor_ttal;
        --Guarda Fila 1 en Coleccion
        r_ap_rcdo.extend;
        r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
        
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'SF v_vlor_rcdo: '||v_vlor_rcdo , 1 );
      end if;

     --DBMS_OUTPUT.PUT_LINE('v_ttal_intres convenio = ' || v_ttal_intres);
     --DBMS_OUTPUT.PUT_LINE('v_vlor_ttal convenio = ' || v_vlor_ttal);
      --Aplicacion de Recaudo Sobre Totales de Cartera C y I
      a_ttal_intres := (case
                         when v_vlor_ttal <> 0 and v_indcdor_cnvnio = 'S' then
                          trunc(((v_vlor_rcdo + v_vlor_ttal_dcto +
                                v_vlor_ttal_dcto_in) * v_ttal_intres) /  v_vlor_ttal)
                         when v_vlor_ttal <> 0 and v_indcdor_cnvnio = 'N' then
                         --when v_vlor_ttal <> 0 then
                          trunc((v_vlor_rcdo * v_ttal_intres ) / v_vlor_ttal)
                         else
                          0
                       end);
      a_ttal_cptal  := (v_vlor_rcdo - a_ttal_intres);

      if v_indcdor_cnvnio = 'S' then
        a_ttal_cptal := ((v_vlor_rcdo + v_vlor_ttal_dcto + v_vlor_ttal_dcto_in) - a_ttal_intres);
        --DBMS_OUTPUT.PUT_LINE('v_vlor_rcdo convenio = ' || v_vlor_rcdo);
        --DBMS_OUTPUT.PUT_LINE('v_vlor_ttal_dcto convenio = ' || v_vlor_ttal_dcto);
        --DBMS_OUTPUT.PUT_LINE('v_vlor_ttal_dcto_in convenio = ' || v_vlor_ttal_dcto_in);
        --DBMS_OUTPUT.PUT_LINE('a_ttal_intres convenio = ' || a_ttal_intres);
        --DBMS_OUTPUT.PUT_LINE('********** a_ttal_cptal convenio = ' || a_ttal_cptal);
      end if;

      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Valor Recaudo = ' || v_vlor_rcdo,
                            2);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Dcto Capital = ' || v_vlor_ttal_dcto,
                            2);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Dcto Interes = ' || v_vlor_ttal_dcto_in,
                            2);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Total Interes = ' || v_ttal_intres,
                            2);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Total Cartera = ' || v_vlor_ttal,
                            2);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Proporcion a_ttal_intres = ' || a_ttal_intres,
                            2);
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            6,
                            'Proporcion a_ttal_cptal = ' || a_ttal_cptal,
                            2);

      --Aplicacion Recaudo
      for i in 1 .. v_crtra.count loop

        --Inicializa el Objeto Recaudo
        v_ap_rcdo := t_ap_rcdo();

        --Datos a Mostrar
        v_ap_rcdo.vgncia                := v_crtra(i).vgncia;
        v_ap_rcdo.id_prdo               := v_crtra(i).id_prdo;
        v_ap_rcdo.id_mvmnto_fncro       := v_crtra(i).id_mvmnto_fncro;
        v_ap_rcdo.id_cncpto             := v_crtra(i).id_cncpto;
        v_ap_rcdo.vlor_sldo_cptal       := v_crtra(i).crtra_vlor_cptal;
        v_ap_rcdo.vlor_intres           := v_crtra(i).crtra_vlor_intres;
        v_ap_rcdo.cdgo_prdcdad          := v_crtra(i).cdgo_prdcdad;
        v_ap_rcdo.fcha_vncmnto          := v_crtra(i).fcha_vncmnto;
        v_ap_rcdo.id_impsto_acto_cncpto := v_crtra(i).id_impsto_acto_cncpto;
        v_ap_rcdo.cdgo_mvmnto_orgn      := v_crtra(i).cdgo_mvmnto_orgn;
        v_ap_rcdo.id_orgen              := v_crtra(i).id_orgen;

        --Aplicacion de Recaudo Sobre Cartera C y I
        v_ap_cptal := (case
                        when v_ttal_cptal <> 0 then
                         trunc((a_ttal_cptal * v_crtra(i).vlor_sldo_cptal) /
                               v_ttal_cptal)
                        else
                         0
                      end);
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '1. ANTES DE AJUSTE AL PESO =>  '||v_dfrncia_ttal_rcdo , 1 );

        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_crtra(i).vlor_sldo_cptal;=>  '||v_crtra(i).vlor_sldo_cptal , 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_crtra(i).id_impsto_acto_cncpto;=>  '||v_crtra(i).id_impsto_acto_cncpto , 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_crtra(i).id_cncpto =>  '||v_crtra(i).id_cncpto , 1 );
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_crtra(i).vlor_intres =>  '||v_crtra(i).vlor_intres , 1 );

            
            if ( v_dfrncia_ttal_rcdo > 0 and v_dfrncia_ttal_rcdo <= 2500 and v_crtra(i).id_cncpto = v_cncpto_ica) then 
             pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 1. REGISTRO HABER  v_dfrncia_ttal_rcdo =>  '||v_dfrncia_ttal_rcdo , 1 );
    
                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc(( a_ttal_intres * (v_crtra(i).vlor_intres-v_dfrncia_ttal_rcdo) ) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);
           /* else
                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * v_crtra(i).vlor_intres) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);*/  --habilitar  si no funciona
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Descuento interes ICA =>  '||(v_crtra(i).vlor_intres-v_dfrncia_ttal_rcdo) , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );
    
            end if;
        

             if  v_dfrncia_ttal_rcdo < 0 and  (v_dfrncia_ttal_rcdo * (1-2) ) > 0 and (v_dfrncia_ttal_rcdo * (1-2) ) <= 2500 and v_crtra(i).id_cncpto = v_cncpto_ica then 
                                   pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 2. en diferencia negativa  v_crtra(i).vlor_intres =>  '||v_crtra(i).vlor_intres , 1 );

                v_ap_intres := (case
                             when v_ttal_intres <> 0 then
                              trunc(( a_ttal_intres * (v_crtra(i).vlor_intres + (v_dfrncia_ttal_rcdo * (1-2) )) ) /
                                    v_ttal_intres)
                             else
                              0
                           end);
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );
            elsif  v_dfrncia_ttal_rcdo < 0 and  (v_dfrncia_ttal_rcdo * (1-2) ) > 0 and (v_dfrncia_ttal_rcdo * (1-2) ) <= 2500 
                  and v_crtra(i).id_cncpto != v_cncpto_ica and i = 1 and v_crtra(i).vlor_intres > 0 then
                     pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 3. en el primer concepto con interes mayor a cero posición =>  '|| i , 1 );
                     pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );

                      v_ap_intres := (case
                             when v_ttal_intres <> 0 then
                              trunc(( a_ttal_intres * (v_crtra(i).vlor_intres + (v_dfrncia_ttal_rcdo * (1-2) )) ) /
                                    v_ttal_intres)
                             else
                              0
                           end);
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );
                    
             elsif v_dfrncia_ttal_rcdo > 0 and v_dfrncia_ttal_rcdo <= 2500 and v_crtra(i).id_cncpto != v_cncpto_ica  
                    and  i = 1 and v_crtra(i).vlor_intres > 0 then
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 4. NUEVA CONDICIÓN en v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );

                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * (v_crtra(i).vlor_intres - v_dfrncia_ttal_rcdo)) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);  --habilitar  si no funciona
                               
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );             
             elsif v_crtra(i).id_cncpto != v_cncpto_ica and  v_crtra(i).vlor_intres > 0 then
            
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 9. en v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );

                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * (v_crtra(i).vlor_intres - v_dfrncia_ttal_rcdo)) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);  --habilitar  si no funciona
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '1. última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '2. última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '3. última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '4. última proporcion =>  '|| v_ap_intres , 1 );
                
            elsif v_crtra(i).id_cncpto != v_cncpto_ica and  v_crtra(i).vlor_intres = 0 then
            
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 5. en v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );

                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * v_crtra(i).vlor_intres) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);  --habilitar  si no funciona
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '1. última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '2. última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '3. última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , '4. última proporcion =>  '|| v_ap_intres , 1 );
                
            elsif  v_dfrncia_ttal_rcdo < 0 and  (v_dfrncia_ttal_rcdo * (1-2) ) > 0 and (v_dfrncia_ttal_rcdo * (1-2) ) >  2500 and v_crtra(i).id_cncpto = v_cncpto_ica then
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 6. en v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );

                     v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * v_crtra(i).vlor_intres) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);  --habilitar  si no funciona
                     pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );
                
            elsif v_dfrncia_ttal_rcdo = 0 and v_crtra(i).id_cncpto = v_cncpto_ica then
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 7. en v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );

                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * v_crtra(i).vlor_intres) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);  --habilitar  si no funciona
                 pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );
                
            elsif v_dfrncia_ttal_rcdo > 2500 and v_crtra(i).id_cncpto = v_cncpto_ica then
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ENTRO 8. en v_crtra(i).vlor_intres=>  '|| v_crtra(i).vlor_intres , 1 );
                v_ap_intres := (case
                                 when v_ttal_intres <> 0 then
                                  trunc((a_ttal_intres * v_crtra(i).vlor_intres) /
                                        v_ttal_intres)
                                 else
                                  0
                               end);  --habilitar  si no funciona
        
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| a_ttal_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_crtra(i).vlor_intres , 1 );
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'última proporcion =>  '|| v_ap_intres , 1 );                    
            
            end if;
        
     

        if v_indcdor_cnvnio = 'S' then
          v_ap_cptal  := v_ap_cptal - v_crtra(i).vlor_dscnto_cptal;
          v_ap_intres := v_ap_intres - v_crtra(i).vlor_dscnto_intres;
        end if;

        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                              6,
                              'v_ap_cptal(' || i || ') = ' || v_ap_cptal,
                              2);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                              6,
                              'v_ap_intres(' || i || ') = ' || v_ap_intres,
                              2);

        --Valor Total Aplicado
        v_ttal := (v_ttal + v_ap_cptal + v_ap_intres);

         pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_ttal =>  '|| v_ttal , 1 );

        --Determina si es el Ultimo Movimiento
        if (i = v_crtra.count) then       

          --Almacena el Saldo que no se Aplico
          v_sldo_na := (v_vlor_rcdo - v_ttal);
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro en if (i = v_crtra.count) v_sldo_na =>  '|| v_sldo_na , 1 );
        end if;

        --Reconocimiento Descuento Capital
        if (v_crtra(i).vlor_dscnto_cptal > 0) then
          v_ap_rcdo.cdgo_mvmnto_tpo  := 'DC';
          v_ap_rcdo.id_cncpto_csdo   := v_crtra(i).id_cncpto_dscnto_cptal;
          v_ap_rcdo.id_cncpto_rlcnal := v_crtra(i).id_cncpto;
          v_ap_rcdo.vlor_hber        := round(v_crtra(i).vlor_dscnto_cptal,0);--,-3);
          --Guarda Fila 2 en Coleccion
          r_ap_rcdo.extend;
          r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
          --Se Inicializa en Null
          v_ap_rcdo.id_cncpto_rlcnal := null;
        end if;

        --Verifica si Calculo C
        if (v_ap_cptal > 0) then
           pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro en if (v_ap_cptal > 0) v_ap_cptal =>  '|| v_ap_cptal , 1 );

          --Valor Aplicado en C
          v_ap_rcdo.cdgo_mvmnto_tpo := 'PC';
          v_ap_rcdo.id_cncpto_csdo  := v_crtra(i).id_cncpto;
          
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'PRIMER RESULTADO  (v_ap_cptal + v_sldo_na) '|| (v_ap_cptal + v_sldo_na) , 1 );
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'SEGUNDO RESULTADO  (v_ap_cptal - v_sldo_na)  '|| (v_ap_cptal - v_sldo_na) , 1 );
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'TERCER RESULTADO  v_ap_cptal '|| (v_ap_cptal ) , 1 );
          if (v_sldo_na <= 2500  and  v_sldo_na > 0  and i = v_crtra.count )then
             pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'NUEVO IF  v_sldo_na  '|| (v_ap_cptal + v_sldo_na) , 1 );
             v_ap_rcdo.vlor_hber  := round(v_ap_cptal + v_sldo_na ,0);--,-3);
             v_sldo_na := 0;
          /*elsif (v_sldo_na < 0  and  (v_sldo_na * (1-2)) <= 2500  and i = v_crtra.count )then
             pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'NUEVO IF  2 v_sldo_na  '|| (v_ap_cptal - (v_sldo_na * (1-2))) , 1 );
             v_ap_rcdo.vlor_hber  := round(v_ap_cptal + v_sldo_na,0);--,-3);
             v_sldo_na := 0;*/
          else
            v_ap_rcdo.vlor_hber       := round(v_ap_cptal,0);--,-3);
           -- v_ap_rcdo.vlor_hber  := round(v_ap_cptal + (v_sldo_na * (1-2)) ,0);--,-3);

          end if;
          --v_ap_rcdo.vlor_hber       := round(v_ap_cptal,0);--,-3);  --HABILITAR PARA PROCESO DE APLICACIÓN ANTERIOR.
          --Guarda Fila 3 en Coleccion
          r_ap_rcdo.extend;
          r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
        end if;

        --Valor Causado en I
        begin
          --Datos Iniciales de la Fila de Ingreso de Interes
          --Id del Concepto de Interes
          v_ap_rcdo.id_cncpto_csdo := v_crtra(i).id_cncpto_csdo;
          --Tipo Ingreso Interes
          v_ap_rcdo.cdgo_mvmnto_tpo := 'IT';
          --Valor Inicializado
          v_ap_rcdo.vlor_hber := 0;
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Antes de valor causado en I =>  '|| v_ap_intres , 1 );
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_crtra(i).vlor_dscnto_intres =>  '|| v_crtra(i).vlor_dscnto_intres , 1 );

          if (v_crtra(i).vlor_dscnto_intres = 0 and v_ap_intres > 0) then
             pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Ingreso descuento > 0  ' , 1 );

            --Ingreso Interes
            v_ap_rcdo.vlor_dbe := round(v_ap_intres,0);--,-3);
            --Guarda Fila 4 en Coleccion
            r_ap_rcdo.extend;
            r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;

            --Reconocimiento Descuento Interes
          elsif (v_crtra(i).vlor_dscnto_intres > 0) then
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Ingreso v_crtra(i).vlor_dscnto_intres > 0  ' , 1 );

            --Ingreso Interes
            v_ap_rcdo.vlor_dbe := round((v_ap_intres + v_crtra(i).vlor_dscnto_intres),0);--,-3);

            --Guarda Fila 5 en Coleccion
            r_ap_rcdo.extend;
            r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;

            --Descuento Interes
            v_ap_rcdo.cdgo_mvmnto_tpo  := 'DI';
            v_ap_rcdo.id_cncpto_csdo   := v_crtra(i).id_cncpto_dscnto_intres;
            v_ap_rcdo.vlor_dbe         := 0;
            v_ap_rcdo.vlor_hber        := round(v_crtra(i).vlor_dscnto_intres,0);--,-3);
            v_ap_rcdo.id_cncpto_rlcnal := v_crtra(i).id_cncpto_csdo;
            --Guarda Fila 6 en Coleccion
            r_ap_rcdo.extend;
            r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
          end if;
        end;

      pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Verifica  si calculo I  v_ap_intres => '|| v_ap_intres , 1 );

        --Verifica si Calculo I
        if (v_ap_intres > 0) then
          --Valor Aplicado en I
          pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro en Verifica  si calculo I  v_ap_intres => '|| v_ap_intres , 1 );

          v_ap_rcdo.id_cncpto_rlcnal := null;
          v_ap_rcdo.id_cncpto_csdo   := v_crtra(i).id_cncpto_csdo;
          v_ap_rcdo.cdgo_mvmnto_tpo  := 'PI';
          v_ap_rcdo.vlor_dbe         := 0;
          v_ap_rcdo.vlor_hber        := round(v_ap_intres,0);--,-3);
          --Guarda Fila 7 en Coleccion
          r_ap_rcdo.extend;
          r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
        end if;
      end loop;

      for i in 1 .. r_ap_rcdo.count loop  
      
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro en el nuevo for  => '|| r_ap_rcdo(i).vlor_hber , 1 );
      
      end loop;
        
          

      --Verifica si hay Saldo por Aplicar
      while (v_sldo_na > 0 and v_index <> r_ap_rcdo.count) loop
        --Incrementa el Indice
        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro while v_index => '|| v_index , 1 );

        v_index := v_index + 1;

        declare
          v_dfrncia number := 0;
        begin

          --Pago Capital
          if (r_ap_rcdo(v_index).cdgo_mvmnto_tpo = 'PC') then
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro cdgo_mvmnto_tpo = PC  '|| v_index , 1 );

            --Verifica si hay Movimiento de Descuento Capital
            if (v_index > 1 and r_ap_rcdo(v_index - 1).cdgo_mvmnto_tpo = 'DC') then
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_index > 1  '|| v_index , 1 );

              --Diferencia Entre Valor Capital y Valor Aplicado en Capital + Valor Descuento Capital
              v_dfrncia := (r_ap_rcdo(v_index).vlor_sldo_cptal -
                            (r_ap_rcdo(v_index).vlor_hber + r_ap_rcdo(v_index - 1).vlor_hber));
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'v_dfrncia =>  '|| v_dfrncia , 1 );

            else
             pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'VALOR CONCEPTO =>  '|| r_ap_rcdo(v_index).vlor_hber , 1 );

              --Diferencia Entre Valor Capital y Valor Aplicado en Capital
              v_dfrncia := (r_ap_rcdo(v_index).vlor_sldo_cptal - r_ap_rcdo(v_index).vlor_hber);
            pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'ELSE v_dfrncia =>  '|| v_dfrncia , 1 );

            end if;

            if (v_sldo_na >= v_dfrncia) then
            
            
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => 'hay diferencia capital: '||v_dfrncia , p_nvel_txto => 1 );
            
              --El Valor Aplicado en Capital se le Suma la Diferencia
              r_ap_rcdo(v_index).vlor_hber := round((r_ap_rcdo(v_index)
                                              .vlor_hber + v_dfrncia) , -3);
              --Se Resta en el Saldo la Diferencia
              v_sldo_na := (v_sldo_na - v_dfrncia);
            elsif (v_sldo_na > 0) then
              --El Valor Aplicado en Capital se le Suma el Disponible
              r_ap_rcdo(v_index).vlor_hber := round((r_ap_rcdo(v_index)
                                              .vlor_hber + v_sldo_na) , -3);
              --Reinicia el Saldo en 0
              v_sldo_na := 0;
            end if;
          end if;

          --Pago Interes
          if (r_ap_rcdo(v_index).cdgo_mvmnto_tpo = 'PI') then

            declare
              --Posicion de Movimiento de Ingreso de Interes
              v_ingrso_i number;
            begin
              --Verifica si hay Movimiento de Descuento Interes
              if (v_index > 1 and r_ap_rcdo(v_index - 1).cdgo_mvmnto_tpo = 'DI') then
                --Diferencia Entre Valor Interes y Valor Aplicado en Interes + Valor Descuento Interes
                v_dfrncia  := (r_ap_rcdo(v_index).vlor_intres -
                               (r_ap_rcdo(v_index).vlor_hber + r_ap_rcdo(v_index - 1).vlor_hber));
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'index > 1 v_dfrncia int =>  '|| v_dfrncia , 1 );

                v_ingrso_i := (v_index - 2);
              else
                --Diferencia Entre Valor Interes y Valor Aplicado en Interes
                v_dfrncia  := (r_ap_rcdo(v_index).vlor_intres - r_ap_rcdo(v_index).vlor_hber);
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'else index > 1 v_dfrncia int =>  '|| v_dfrncia , 1 );

                v_ingrso_i := (v_index - 1);
              end if;


        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => 'hay diferencia interes: '||v_dfrncia , p_nvel_txto => 1 );
                             
              if (0 >= v_dfrncia) then
               pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up, v_nvel , 'Entro en if (0 >= v_dfrncia) '|| v_dfrncia , 1 );

                --El Valor Aplicado en Interes se le Suma la Diferencia
                r_ap_rcdo(v_index).vlor_hber := round((r_ap_rcdo(v_index)
                                                .vlor_hber + v_dfrncia) , -3);
                r_ap_rcdo(v_ingrso_i).vlor_dbe := round((r_ap_rcdo(v_ingrso_i)
                                                  .vlor_dbe + v_dfrncia) , -3);
                --Se Resta en el Saldo la Diferencia
                v_sldo_na := (v_sldo_na - v_dfrncia);
              elsif (v_sldo_na > 0) then
                --El Valor Aplicado en Interes se le Suma el Disponible
                r_ap_rcdo(v_index).vlor_hber := round((r_ap_rcdo(v_index)
                                                .vlor_hber + v_sldo_na) , -3);
                r_ap_rcdo(v_ingrso_i).vlor_dbe := round((r_ap_rcdo(v_ingrso_i)
                                                  .vlor_dbe + v_sldo_na) , -3);
                --Reinicia el Saldo en 0
                v_sldo_na := 0;
              end if;
            end;
          end if;
        end;
      end loop;

      --Escribe las Filas del Pipelined
      for i in 1 .. r_ap_rcdo.count loop
        pipe row(r_ap_rcdo(i));
      end loop;
    end;
  end prc_ap_recaudo_prprcnal_correccion;