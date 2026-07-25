/*
  * @Descripcion  : Aplicacion de Recaudo - Proporcional
  * @Creacion     : 01/08/2018
  * @Modificacion : 11/06/2019
  * @Modificacion2 : 22/07/2024 @Luis Ariza
    Se agrego el parametro p_cdgo_orgen para identificar cuando el origen del recaudo es del modulo de declaraciones.
    Permitiendo determinar la aplicación correcta del calculo de interes y descuentos de las declaraciones.
  */

 function prc_ap_recaudo_prprcnal(p_cdgo_clnte        in df_s_clientes.cdgo_clnte%type,
                                   p_id_impsto         in df_c_impuestos.id_impsto%type,
                                   p_id_impsto_sbmpsto in df_i_impuestos_subimpuesto.id_impsto_sbmpsto%type,
                                   p_fcha_vncmnto      in date,
                                   p_vlor_rcdo         in number,
                                   p_json_crtra        in clob,
                                   p_id_dcmnto         in number default null,
                                   p_cdgo_orgen        in varchar2 default null)
    return g_ap_rcdo
    pipelined;

/*
  * @Descripcion  : Aplicacion de Recaudo - Proporcional
  * @Creacion     : 01/08/2018
  * @Modificacion : 11/06/2019
  * @Modificacion2 : 22/07/2024 @Luis Ariza
    Se agrego el parametro p_cdgo_orgen para identificar cuando el origen del recaudo es del modulo de declaraciones.
    Permitiendo determinar la aplicación correcta del calculo de interes y descuentos de las declaraciones.
  */

    function prc_ap_recaudo_prprcnal(p_cdgo_clnte        in df_s_clientes.cdgo_clnte%type,
                                   p_id_impsto         in df_c_impuestos.id_impsto%type,
                                   p_id_impsto_sbmpsto in df_i_impuestos_subimpuesto.id_impsto_sbmpsto%type,
                                   p_fcha_vncmnto      in date,
                                   p_vlor_rcdo         in number,
                                   p_json_crtra        in clob,
                                   p_id_dcmnto         in number default null,
                                   p_cdgo_orgen        in varchar2 default null)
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
      vlor_sldo_cptal         number,
      vlor_intres             number,
      vlor_dscnto_cptal       number,
      id_cncpto_dscnto_cptal  df_i_conceptos.id_cncpto%type,
      vlor_dscnto_intres      number,
      id_cncpto_dscnto_intres df_i_conceptos.id_cncpto%type,
      cdgo_mvmnto_orgn        gf_g_movimientos_financiero.cdgo_mvmnto_orgn%type,
      id_orgen                gf_g_movimientos_financiero.id_orgen%type,
      vlor_ttal               number);

    type r_crtra is table of t_crtra;
        v_crtra                 r_crtra;
        r_ap_rcdo               g_ap_rcdo := g_ap_rcdo();
        v_vlor_rcdo             number := p_vlor_rcdo; --Valor de Recaudo
        v_indcdor_cnvnio        varchar2(3);
        v_indcdor_inslvncia     varchar2(1); --Insolvencia Acuerdos de Pago
        v_indcdor_clcla_intres  varchar2(1); --Insolvencia Acuerdos de Pago
        v_fcha_cngla_intres     date; --Insolvencia Acuerdos de Pago
    begin
	 pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Entrando prc_ap_rcdo_prprcnal p_json_crtra => ' || p_json_crtra,
                                6);								  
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

		
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'v_indcdor_clcla_intres => ' || v_indcdor_clcla_intres,
                                6);	
								
    --Almacena Coleccion de Cartera
   with w_a as (
                      select *
                        from json_table( nvl(p_json_crtra, '[]'),  '$.descuentos[*]'
										 
                                         columns (  id_mvmnto_fncro         number path '$.id_mvmnto_fncro',
													
                                                    id_impsto_acto_cncpto   number path '$.id_impsto_acto_cncpto',
														  
                                                    id_cncpto               number path '$.id_cncpto',
                                                    id_cncpto_rlcnal        number path '$.id_cncpto_rlcnal',
													 
                                                    vlor_dscnto             number path '$.vlor_dscnto',
                                                    indcdor_intres_bncrio   varchar2(3) path '$.indcdor_intres_bncrio',   --ley 2155 descuentos 16/11/2021
														  
                                                    vlor_intres_bncrio  number path '$.vlor_intres_bncrio'))              --ley 2155 descuentos 16/11/2021
                    )
        select a.*, 
               a.vlor_sldo_cptal + a.vlor_intres as vlor_ttal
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
                   a.vlor_intres           as crtra_vlor_intres
                   --Reconocimiento de los Descuento Capital
                  ,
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
                   end) as vlor_sldo_cptal,
                   --Reconocimiento de los Descuento Interes
                  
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
                   end) as vlor_intres,
                   --Valor de Descuento Capital
                  
                   (case
                     when a.vlor_sldo_cptal - nvl(b.vlor_dscnto, 0) < 0 then
                      a.vlor_sldo_cptal
                     else
                      nvl(b.vlor_dscnto, 0)
                   end) as vlor_dscnto_cptal,
                   b.id_cncpto as id_cncpto_dscnto_cptal,
                   --Valor de Descuento Interes
                  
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
								 --when (b.gnra_intres_mra = 'S' and trunc(a.fcha_vncmnto) < trunc(sysdate) and b.id_cncpto_intres_mra is not null) then
                                 --Req0025065 Para las rentas, si se proyectaba el documento con intereses y se pagaba antes de que se venciera la liquidacion
                                 --los intereses se van a saldo a favor,  ej: la deuda se vence el 24/05/2024 el documento se proyecta al 31/05/2024 con intereses
                                 --y se paga el documento el 21/05/2024, para este ejemplo, se va el interes a saldo a favor ya que la a.fcha_vncmnto no es menor al sysdate																				   
                              when (b.gnra_intres_mra = 'S' and v_indcdor_clcla_intres = 'S' and trunc(a.fcha_vncmnto) < trunc(p_fcha_vncmnto) and b.id_cncpto_intres_mra is not null) then --AGREGUE AND v_indcdor_clcla_intres
                                pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
																							p_id_impsto         => p_id_impsto,
																							p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
																							p_vgncia            => a.vgncia,
																							p_id_prdo           => a.id_prdo,
																							p_id_cncpto         => a.id_cncpto,
																							p_vlor_cptal        => --Se agrega case para determinar la aplicación del calculo de interes teniendo en cuenta
																												   --el valor final del concepto capital menos su descuento cuyo origen es de DECLARACIONES.
																												  case 
																													when p_cdgo_orgen = 'DCLL' then
																														(a.vlor_sldo_cptal - nvl(d.vlor_dscnto,0))
																													else  
																														a.vlor_sldo_cptal
																													end ,
																							p_indcdor_clclo     => 'CLD',
																							p_cdgo_mvmnto_orgn  => a.cdgo_mvmnto_orgn,
																							p_id_orgen          => a.id_orgen,
																							p_fcha_pryccion     => p_fcha_vncmnto,
																							p_id_dcmnto         => p_id_dcmnto)
                             else
                              0
                           end as vlor_intres,							  
                           a.cdgo_mvmnto_orgn,
                           a.id_orgen
						from json_table(nvl(p_json_crtra, '[]'), '$.carteras[*]'
                                          columns(vgncia                number      path '$.vgncia',
                                                  prdo                  number      path '$.prdo',
                                                  id_prdo               number      path '$.id_prdo',
                                                  cdgo_prdcdad          varchar2    path '$.cdgo_prdcdad',
                                                  id_cncpto             number      path '$.id_cncpto',
                                                  cdgo_cncpto           varchar2    path '$.cdgo_cncpto',
                                                  id_mvmnto_fncro       number      path '$.id_mvmnto_fncro',
                                                  vlor_sldo_cptal       number      path '$.vlor_sldo_cptal',
                                                  id_impsto_acto_cncpto number      path '$.id_impsto_acto_cncpto',
                                                  fcha_vncmnto          date        path '$.fcha_vncmnto',
                                                  cdgo_mvmnto_orgn      varchar2    path '$.cdgo_mvmnto_orgn',
                                                  id_orgen              varchar2    path '$.id_orgen')) a
				left join w_a  d                                 on a.id_mvmnto_fncro = d.id_mvmnto_fncro
                                                                               and a.id_impsto_acto_cncpto = d.id_impsto_acto_cncpto
                                                                               and a.id_cncpto = d.id_cncpto_rlcnal																													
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
    begin

      --Sumatorias de Carteras C y I
      for i in 1 .. v_crtra.count loop
        v_ttal_cptal        := v_ttal_cptal + v_crtra(i).vlor_sldo_cptal;
        v_ttal_intres       := v_ttal_intres + v_crtra(i).vlor_intres;
        v_vlor_ttal         := v_vlor_ttal + v_crtra(i).vlor_ttal;
        v_vlor_ttal_dcto    := v_vlor_ttal_dcto + v_crtra(i).vlor_dscnto_cptal;
        v_vlor_ttal_dcto_in := v_vlor_ttal_dcto_in + v_crtra(i).vlor_dscnto_intres;
       
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,   null,'pkg_re_recaudos.prc_ap_rcdo_prprcnal',6, 'v_crtra(i).vlor_sldo_cptal = ' || v_crtra(i).vlor_sldo_cptal,2);
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,   null,'pkg_re_recaudos.prc_ap_rcdo_prprcnal',6, 'v_crtra(i).vlor_intres = ' || v_crtra(i).vlor_intres,2);
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,   null,'pkg_re_recaudos.prc_ap_rcdo_prprcnal',6, 'v_crtra(i).vlor_dscnto_intres; = ' || v_crtra(i).vlor_dscnto_intres,2);
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,   null,'pkg_re_recaudos.prc_ap_rcdo_prprcnal',6, 'v_crtra(i).vlor_ttal; = ' || v_crtra(i).vlor_ttal,2);
	
       end loop;
      -- insert into muerto(v_001, v_002)
      --  values('val_dcto_rcdo', v_vlor_rcdo||','||v_vlor_ttal_dcto||','||v_ttal_intres||','||v_vlor_ttal);
      --Determina si Existe Saldo a Favor
      if (v_vlor_rcdo > v_vlor_ttal) then
        v_ap_rcdo.cdgo_mvmnto_tpo := 'SF';
        v_ap_rcdo.vlor_sldo_fvor  := (v_vlor_rcdo - v_vlor_ttal);
        v_vlor_rcdo               := v_vlor_ttal;
        --Guarda Fila 1 en Coleccion
        r_ap_rcdo.extend;
        r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
      end if;

      --Aplicacion de Recaudo Sobre Totales de Cartera C y I
      a_ttal_intres := (case
                         when v_vlor_ttal <> 0 and v_indcdor_cnvnio = 'S' then
                          trunc(((v_vlor_rcdo + v_vlor_ttal_dcto +
                                v_vlor_ttal_dcto_in) * v_ttal_intres) /
                                v_vlor_ttal)
                         when v_vlor_ttal <> 0 and v_indcdor_cnvnio = 'N' then
                         --when v_vlor_ttal <> 0 then
                          trunc((v_vlor_rcdo * v_ttal_intres) / v_vlor_ttal)
                         else
                          0
                       end);
      a_ttal_cptal  := (v_vlor_rcdo - a_ttal_intres);

      if v_indcdor_cnvnio = 'S' then
        a_ttal_cptal := ((v_vlor_rcdo + v_vlor_ttal_dcto +
                        v_vlor_ttal_dcto_in) - a_ttal_intres);
      end if;

      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Valor Recaudo = ' || v_vlor_rcdo,
                                2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Dcto Capital = ' || v_vlor_ttal_dcto,
                                2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Dcto Interes = ' || v_vlor_ttal_dcto_in,
                                2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Total Interes = ' || v_ttal_intres,
                                2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Total Cartera = ' || v_vlor_ttal,
                                2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Proporcion a_ttal_intres = ' || a_ttal_intres,
                                2);
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Proporcion a_ttal_cptal = ' || a_ttal_cptal,
                                2);
                                
             pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                6,
                                'Proporcion v_ttal_cptal = ' || v_ttal_cptal,
							
						  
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
		
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                      6,
                                      'CONCEPTO v_crtra(i).id_cncpto =>' || v_crtra(i).id_cncpto,
                                      2);
                                      
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                      6,
                                      'APLICACIÓN RECAUDO CONCEPTO  v_crtra(i).crtra_vlor_cptal =>' ||  v_crtra(i).crtra_vlor_cptal,
                                      2);
							  
                 pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_recaudos.prc_ap_rcdo_prprcnal',
                                      6,
                                      'APLICACIÓN RECAUDO CONCEPTO  v_crtra(i).crtra_vlor_intres =>' ||  v_crtra(i).crtra_vlor_intres,
                                      2);
        --Aplicacion de Recaudo Sobre Cartera C y I
        v_ap_cptal := (case when v_ttal_cptal <> 0 then
                         trunc((a_ttal_cptal * v_crtra(i).vlor_sldo_cptal) / v_ttal_cptal)
                        else
                         0
                      end);

        v_ap_intres := (case when v_ttal_intres <> 0 then
                          trunc((a_ttal_intres * v_crtra(i).vlor_intres) / v_ttal_intres)
                         else
                          0
                       end);

      /*  if v_indcdor_cnvnio = 'S' then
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
                              2);*/
                              
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            'pkg_re_recaudos.prc_ap_recaudo_prprcnal',
                            6,
                            'Antes if v_indcdor_cnvnio =  S v_ap_intres = ' || v_ap_intres || ' v_crtra(i).vlor_dscnto_intres ' || v_crtra(i).vlor_dscnto_intres ,
                            2);
                            
                            
                            
/*if v_indcdor_cnvnio =  S v_ap_cptal = 5391 v_ap_intres -1 a_ttal_cptal : 1138420
if v_indcdor_cnvnio =  S v_ap_intres = -1 v_crtra(i).vlor_dscnto_intres 4500
Antes if v_indcdor_cnvnio =  S v_ap_intres = 4499 v_crtra(i).vlor_dscnto_intres 4500

if v_indcdor_cnvnio =  S v_ap_cptal = 44913 v_ap_intres -1 a_ttal_cptal : 1138420
if v_indcdor_cnvnio =  S v_ap_intres = -1 v_crtra(i).vlor_dscnto_intres 37350
Antes if v_indcdor_cnvnio =  S v_ap_intres = 37349 v_crtra(i).vlor_dscnto_intres 37350*/


        if v_indcdor_cnvnio = 'S' then
          v_ap_cptal  := v_ap_cptal - v_crtra(i).vlor_dscnto_cptal;
          
          --Si el descuento es mayor al interes calculado, el interes a aplicar es cero
          --Este caso se da para las carteras NO redondeadas (migracion) y descuento del 100%
          if v_crtra(i).vlor_dscnto_intres > v_ap_intres then
             v_ap_intres := 0;
          else
             v_ap_intres := v_ap_intres - v_crtra(i).vlor_dscnto_intres;  --asi esta
          end if;
            /*
         if v_ap_intres between -100 and 100 then
            v_ap_intres := 0;
         end if;*/
   
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            'pkg_re_recaudos.prc_ap_recaudo_prprcnal',
                            6,
                            'if v_indcdor_cnvnio =  S v_ap_intres = ' || v_ap_intres || ' v_crtra(i).vlor_dscnto_intres ' || v_crtra(i).vlor_dscnto_intres ,
                            2);
                            
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            'pkg_re_recaudos.prc_ap_recaudo_prprcnal',
                            6,
                            'if v_indcdor_cnvnio =  S v_ap_cptal = ' || v_ap_cptal || ' v_ap_intres ' || v_ap_intres || ' a_ttal_cptal : '||a_ttal_cptal ,
                            2);
                            
        end if;

        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              'pkg_re_recaudos.prc_ap_recaudo_prprcnal',
                              6,
                              'v_ap_cptal(' || i || ') = ' || v_ap_cptal,
                              2);
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              'pkg_re_recaudos.prc_ap_recaudo_prprcnal',
                              6,
                              'v_ap_intres(' || i || ') = ' || v_ap_intres,
                              2);                      
                              

        --Valor Total Aplicado
        v_ttal := (v_ttal + v_ap_cptal + v_ap_intres);

        --Determina si es el Ultimo Movimiento
        if (i = v_crtra.count) then
          --Almacena el Saldo que no se Aplico
          v_sldo_na := (v_vlor_rcdo - v_ttal);
        end if;

        --Reconocimiento Descuento Capital
        if (v_crtra(i).vlor_dscnto_cptal > 0) then
          v_ap_rcdo.cdgo_mvmnto_tpo  := 'DC';
          v_ap_rcdo.id_cncpto_csdo   := v_crtra(i).id_cncpto_dscnto_cptal;
          v_ap_rcdo.id_cncpto_rlcnal := v_crtra(i).id_cncpto;
          v_ap_rcdo.vlor_hber        := v_crtra(i).vlor_dscnto_cptal;
          --Guarda Fila 2 en Coleccion
          r_ap_rcdo.extend;
          r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
          --Se Inicializa en Null
          v_ap_rcdo.id_cncpto_rlcnal := null;
        end if;

        --Verifica si Calculo C
        if (v_ap_cptal > 0) then
          --Valor Aplicado en C
          v_ap_rcdo.cdgo_mvmnto_tpo := 'PC';
          v_ap_rcdo.id_cncpto_csdo  := v_crtra(i).id_cncpto;
          v_ap_rcdo.vlor_hber       := v_ap_cptal;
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

          if (v_crtra(i).vlor_dscnto_intres = 0 and v_ap_intres > 0) then
            --Ingreso Interes
            v_ap_rcdo.vlor_dbe := v_ap_intres;
            --Guarda Fila 4 en Coleccion
            r_ap_rcdo.extend;
            r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;

            --Reconocimiento Descuento Interes
          elsif (v_crtra(i).vlor_dscnto_intres > 0) then
            --Ingreso Interes
            v_ap_rcdo.vlor_dbe := (v_ap_intres + v_crtra(i).vlor_dscnto_intres);

            --Guarda Fila 5 en Coleccion
            r_ap_rcdo.extend;
            r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;

            --Descuento Interes
            v_ap_rcdo.cdgo_mvmnto_tpo  := 'DI';
            v_ap_rcdo.id_cncpto_csdo   := v_crtra(i).id_cncpto_dscnto_intres;
            v_ap_rcdo.vlor_dbe         := 0;
            v_ap_rcdo.vlor_hber        := v_crtra(i).vlor_dscnto_intres;
            v_ap_rcdo.id_cncpto_rlcnal := v_crtra(i).id_cncpto_csdo;
            --Guarda Fila 6 en Coleccion
            r_ap_rcdo.extend;
            r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
          end if;
        end;

        --Verifica si Calculo I
        if (v_ap_intres > 0) then
          --Valor Aplicado en I
          v_ap_rcdo.id_cncpto_rlcnal := null;
          v_ap_rcdo.id_cncpto_csdo   := v_crtra(i).id_cncpto_csdo;
          v_ap_rcdo.cdgo_mvmnto_tpo  := 'PI';
          v_ap_rcdo.vlor_dbe         := 0;
          v_ap_rcdo.vlor_hber        := v_ap_intres;
          --Guarda Fila 7 en Coleccion
          r_ap_rcdo.extend;
          r_ap_rcdo(r_ap_rcdo.count) := v_ap_rcdo;
        end if;
      end loop;

      --Verifica si hay Saldo por Aplicar
      while (v_sldo_na > 0 and v_index <> r_ap_rcdo.count) loop
        --Incrementa el Indice
        v_index := v_index + 1;

        declare
          v_dfrncia number := 0;
        begin

          --Pago Capital
          if (r_ap_rcdo(v_index).cdgo_mvmnto_tpo = 'PC') then

            --Verifica si hay Movimiento de Descuento Capital
            if (v_index > 1 and r_ap_rcdo(v_index - 1).cdgo_mvmnto_tpo = 'DC') then
              --Diferencia Entre Valor Capital y Valor Aplicado en Capital + Valor Descuento Capital
              v_dfrncia := (r_ap_rcdo(v_index).vlor_sldo_cptal -
                            (r_ap_rcdo(v_index).vlor_hber + r_ap_rcdo(v_index - 1).vlor_hber));
            else
              --Diferencia Entre Valor Capital y Valor Aplicado en Capital
              v_dfrncia := (r_ap_rcdo(v_index).vlor_sldo_cptal - r_ap_rcdo(v_index).vlor_hber);
            end if;

            if (v_sldo_na >= v_dfrncia) then
              --El Valor Aplicado en Capital se le Suma la Diferencia
              r_ap_rcdo(v_index).vlor_hber := (r_ap_rcdo(v_index)
                                              .vlor_hber + v_dfrncia);
              --Se Resta en el Saldo la Diferencia
              v_sldo_na := (v_sldo_na - v_dfrncia);
            elsif (v_sldo_na > 0) then
              --El Valor Aplicado en Capital se le Suma el Disponible
              r_ap_rcdo(v_index).vlor_hber := (r_ap_rcdo(v_index)
                                              .vlor_hber + v_sldo_na);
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
                v_ingrso_i := (v_index - 2);
              else
                --Diferencia Entre Valor Interes y Valor Aplicado en Interes
                v_dfrncia  := (r_ap_rcdo(v_index).vlor_intres - r_ap_rcdo(v_index).vlor_hber);
                v_ingrso_i := (v_index - 1);
              end if;

              if (0 >= v_dfrncia) then
                --El Valor Aplicado en Interes se le Suma la Diferencia
                r_ap_rcdo(v_index).vlor_hber := (r_ap_rcdo(v_index)
                                                .vlor_hber + v_dfrncia);
                r_ap_rcdo(v_ingrso_i).vlor_dbe := (r_ap_rcdo(v_ingrso_i)
                                                  .vlor_dbe + v_dfrncia);
                --Se Resta en el Saldo la Diferencia
                v_sldo_na := (v_sldo_na - v_dfrncia);
              elsif (v_sldo_na > 0) then
                --El Valor Aplicado en Interes se le Suma el Disponible
                r_ap_rcdo(v_index).vlor_hber := (r_ap_rcdo(v_index)
                                                .vlor_hber + v_sldo_na);
                r_ap_rcdo(v_ingrso_i).vlor_dbe := (r_ap_rcdo(v_ingrso_i)
                                                  .vlor_dbe + v_sldo_na);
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
  end prc_ap_recaudo_prprcnal;
    