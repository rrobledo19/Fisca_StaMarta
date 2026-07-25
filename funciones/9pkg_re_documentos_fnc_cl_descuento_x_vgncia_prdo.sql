function fnc_cl_descuento_x_vgncia_prdo(p_cdgo_clnte                  in number,
                                          p_id_impsto                   in number,
                                          p_id_impsto_sbmpsto           in number,
                                          p_vgncia                      in number,
                                          p_id_prdo                     in number,
                                          p_id_cncpto                   in number,
                                          p_id_orgen                    in number default null,
                                          p_id_sjto_impsto              in number default null,
                                          p_fcha_pryccion               in date,
                                          p_vlor                        in number,
                                          p_cdna_vgncia_prdo_pgo        in varchar2 default null,
                                          p_cdna_vgncia_prdo_ps         in varchar2 default null,
                                          p_fcha_incio_cnvnio           in date default null,
                                          p_id_cncpto_base              in number default null,
                                          p_cdgo_mvmnto_orgn            in varchar2 default null,
                                          p_vlor_cptal                  in number default null,
                                          p_indcdor_clclo               in varchar2 default null,
                                          p_indcdor_aplca_dscnto_cnvnio in varchar2 default null,
                                          p_cdgo_orgen                  in varchar2 default 'DNO'--Se agrega el parametro p_cdgo_orgen para definir si el calculo del concepto proviene de DOCUMENTOS  Ejemplo: DNO = DOCUMENTO ; DCL= DECLARACIONES  
                                          )
    return g_dtos_dscntos
    pipelined;
						   
	
 function fnc_cl_descuento_x_vgncia_prdo(p_cdgo_clnte                  in number,
                                          p_id_impsto                   in number,
                                          p_id_impsto_sbmpsto           in number,
                                          p_vgncia                      in number,
                                          p_id_prdo                     in number,
                                          p_id_cncpto                   in number,
                                          p_id_orgen                    in number default null,
                                          p_id_sjto_impsto              in number default null,
                                          p_fcha_pryccion               in date,
                                          p_vlor                        in number,
                                          p_cdna_vgncia_prdo_pgo        in varchar2 default null,
                                          p_cdna_vgncia_prdo_ps         in varchar2 default null,
                                          p_fcha_incio_cnvnio           in date default null,
                                          p_id_cncpto_base              in number default null,
                                          p_cdgo_mvmnto_orgn            in varchar2 default null,
                                          p_vlor_cptal                  in number default null,
                                          p_indcdor_clclo               in varchar2 default null,
                                          p_indcdor_aplca_dscnto_cnvnio in varchar2 default null,
                                          p_cdgo_orgen                  in varchar2 default 'DNO'--Se agrega el parametro p_cdgo_orgen para definir si el calculo del concepto proviene de DOCUMENTOS  Ejemplo: DNO = DOCUMENTO ; DCL= DECLARACIONES  
                                          )
    return g_dtos_dscntos
    pipelined is
  
    -- !! --------------------------------------------------------------------- !! -- 
    -- !! Funcion para calcular los descuentos. Retorna el porcentaje           !! --
    -- !! del decuento y el id la regla de decuento que corresponde             !! --
    -- !! --------------------------------------------------------------------- !! -- 
  
    v_nl                    number;
    v_prdo                  df_i_periodos.prdo%type;
    v_dtos_dscntos          t_dtos_dscntos;
    v_cntdad_cndcion        number := 0;
    v_json                  clob;
    v_indcdor_cmplio        varchar2(1);
    v_rspstas               pkg_gn_generalidades.g_rspstas;
    v_encntro_vgncia_prdo   number := 0;
    v_encntro_sldo          number := 0;
    v_indcdor_otrga_dscnto  varchar2(1) := 'N';
    v_indcdor_cmple_cndcion varchar2(1) := 'N';
    v_vlor_sldo             number := p_vlor;
    v_exprsion              varchar2(50);
    v_nmro_dcmles           number := -1; /*to_number( pkg_gn_generalidades.fnc_cl_defniciones_cliente( p_cdgo_clnte          => p_cdgo_clnte,  
                                                                                                                                                                                                      p_cdgo_dfncion_clnte_ctgria => 'GFN',  
                                                                                                                                                                                                      p_cdgo_dfncion_clnte      => 'RVD'));*/
  
    v_cdgo_rspsta  number;
    v_mnsje_rspsta varchar(4000);
  
  begin
    -- Determinamos el nivel del Log de la UPv
    v_nl := pkg_sg_log.fnc_ca_nivel_log(p_cdgo_clnte,
                                        null,
                                        'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo');
    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                          null,
                          'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                          v_nl,
                          'Entrando ' || systimestamp,
                          1);
  
    -- Si el convenio tiene parametrizado que no se le den descuentos
    if p_indcdor_aplca_dscnto_cnvnio = 'N' then
      return;
    end if;
  
    begin
      select vlor
        into v_exprsion
        from df_i_definiciones_impuesto
       where cdgo_clnte = p_cdgo_clnte
         and id_impsto = p_id_impsto
         and cdgo_dfncn_impsto = 'RVD';
    exception
      when others then
        v_exprsion := 'round(:valor,' || nvl(v_nmro_dcmles, -1) || ')';
    end;
  
    begin
      select prdo
        into v_prdo
        from df_i_periodos
       where cdgo_clnte = p_cdgo_clnte
         and id_impsto = p_id_impsto
         and id_prdo = p_id_prdo;
    exception
      when others then
        v_prdo := 1;
    end;
    v_mnsje_rspsta := '******* p_cdgo_clnte => ' || p_cdgo_clnte ||
                      ' p_id_impsto => ' || p_id_impsto ||
                      ' p_id_impsto_sbmpsto => ' || p_id_impsto_sbmpsto ||
                      ' p_vgncia => ' || p_vgncia || ' p_vlor => ' ||
                      p_vlor || ' v_prdo => ' || v_prdo ||
                      ' p_id_cncpto => ' || p_id_cncpto ||
                      ' p_fcha_pryccion => ' || p_fcha_pryccion ||
                      ' p_id_prdo => ' || p_id_prdo || ' p_id_orgen => ' ||
                      p_id_orgen || ' p_fcha_incio_cnvnio => ' ||
                      p_fcha_incio_cnvnio || ' p_id_cncpto_base => ' ||
                      p_id_cncpto_base || ' p_cdgo_mvmnto_orgn => ' ||
                      p_cdgo_mvmnto_orgn || ' p_vlor_cptal => ' ||
                      p_vlor_cptal || ' p_indcdor_clclo => ' ||
                      p_indcdor_clclo;
    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                          null,
                          'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                          v_nl,
                          v_mnsje_rspsta,
                          1);
  
    for c_rglas in (select *
                      from v_re_g_descuentos_regla a
                     where cdgo_clnte = p_cdgo_clnte
                       and id_impsto = p_id_impsto
                       and id_impsto_sbmpsto = p_id_impsto_sbmpsto
                       and (p_vgncia * 100) + v_prdo between
                           (vgncia_dsde * 100) + prdo_dsde and
                           (vgncia_hsta * 100) + prdo_hsta
                       and id_cncpto = p_id_cncpto
                          --and p_fcha_pryccion              between fcha_dsde and fcha_hsta
                          -- si el tipo del descuento extiende el tiempo. SOLO APLICA PARA CONVENIOS
                       and (case
                             when p_fcha_incio_cnvnio is null then --- NO ES UN CONVENIO
                              p_fcha_pryccion
                             else --- ES UN CONVENIO
                             --- 1. Aplica para convenio?
                             --- 2. Extiende el tiempo ?
                              (case
                                when ind_extnde_tmpo = 'N' and
                                     ind_aplca_cnvnio = 'S' then
                                 p_fcha_pryccion
                                when ind_extnde_tmpo = 'S' and
                                     ind_aplca_cnvnio = 'S' then
                                 trunc(p_fcha_incio_cnvnio)
                                else
                                 add_months(sysdate, 60)
                              end)
                           end) between fcha_dsde and fcha_hsta
                          -----------------------------------------------------------------------------
                       and actvo = 'S'
                     order by prcntje_dscnto asc) loop
    
      v_mnsje_rspsta := '------------------ id_dscnto_rgla => ' ||
                        c_rglas.id_dscnto_rgla || ' dscrpcion => ' ||
                        c_rglas.dscrpcion || ' tpo_intres_bncrio => ' ||
                        c_rglas.tpo_intres_bncrio;
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                            v_nl,
                            v_mnsje_rspsta,
                            1);
    
      begin
        select count(1)
          into v_cntdad_cndcion
          from re_g_descuentos_condicion
         where id_dscnto_rgla = c_rglas.id_dscnto_rgla
           and actvo = 'S';
      exception
        when others then
          v_cntdad_cndcion := 0;
      end;
      v_mnsje_rspsta := 'v_cntdad_cndcion => ' || v_cntdad_cndcion;
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                            v_nl,
                            v_mnsje_rspsta,
                            1);
    
      if v_cntdad_cndcion > 0 then
        for c_dscnto_cndcion in (select *
                                   from re_g_descuentos_condicion
                                  where id_dscnto_rgla =
                                        c_rglas.id_dscnto_rgla
                                    and actvo = 'S') loop
        
          v_mnsje_rspsta := 'id_dscnto_cndcion => ' ||
                            c_dscnto_cndcion.id_dscnto_cndcion ||
                            ' cdgo_dscnto_cndcion_tpo => ' ||
                            c_dscnto_cndcion.cdgo_dscnto_cndcion_tpo;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                v_nl,
                                v_mnsje_rspsta,
                                1);
        
          if c_dscnto_cndcion.cdgo_dscnto_cndcion_tpo = 'FNC' then
            for c_dscntos_fncion in (select *
                                       from re_g_descuentos_funcion
                                      where id_dscnto_rgla =
                                            c_rglas.id_dscnto_rgla
                                        and id_dscnto_cndcion =
                                            c_dscnto_cndcion.id_dscnto_cndcion
                                        and actvo = 'S') loop
            
              v_json := '{"P_CDGO_CLNTE" : "' || p_cdgo_clnte || '"' ||
                        ',"P_ID_IMPSTO" : "' || p_id_impsto || '"' ||
                        ',"P_ID_IMPSTO_SBMPSTO" :"' || p_id_impsto_sbmpsto || '"' ||
                        ',"P_ID_SJTO_IMPSTO" :"' || p_id_sjto_impsto || '"' ||
                        ',"P_VGNCIA" :"' || p_vgncia || '"' ||
                        ',"P_FCHA_PRYCCION" :"' || p_fcha_pryccion || '"' ||
                        ',"P_CDNA_VGNCIA_PRDO_PGO" :' ||
                        p_cdna_vgncia_prdo_pgo || '' || ',"VGNCIA_DSDE" :"' ||
                        c_rglas.vgncia_dsde || '"' || ',"P_ID_ORGEN" :"' ||
                        p_id_orgen || '"' || ',"VGNCIA_HSTA" :"' ||
                        c_rglas.vgncia_hsta || '"' || ',"P_ID_PRDO" :"' ||
                        p_id_prdo || '"' || ',"P_CDGO_MVMNTO_ORGN" :"' ||
                        p_cdgo_mvmnto_orgn || '"' ||
                        ',"P_ID_CNCPTO_BASE" :"' || p_id_cncpto_base || '"}';
            
              v_mnsje_rspsta := 'id_dscnto_fncion => ' ||
                                c_dscntos_fncion.id_dscnto_fncion ||
                                ' id_rgla_ngcio_clnte_fncion => ' ||
                                c_dscntos_fncion.dscrpcion ||
                                ' dscrpcion => ' ||
                                c_dscntos_fncion.dscrpcion || ' v_json => ' ||
                                v_json;
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                    v_nl,
                                    v_mnsje_rspsta,
                                    1);
            
              begin
                v_mnsje_rspsta := 'Entro al begin de pkg_gn_generalidades.prc_vl_reglas_negocio ';
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                      v_nl,
                                      v_mnsje_rspsta,
                                      1);
                pkg_gn_generalidades.prc_vl_reglas_negocio(p_id_rgla_ngcio_clnte_fncion => to_char(c_dscntos_fncion.id_rgla_ngcio_clnte_fncion),
                                                           p_xml                        => v_json,
                                                           o_indcdor_vldccion           => v_indcdor_cmplio,
                                                           o_rspstas                    => v_rspstas);
                v_mnsje_rspsta := 'v_rspstas.count => ' || v_rspstas.count ||
                                  ' v_indcdor_cmplio => ' ||
                                  v_indcdor_cmplio;
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                      v_nl,
                                      v_mnsje_rspsta,
                                      1);
              
              exception
                when others then
                  v_indcdor_cmple_cndcion := 'N';
                  -- exit;
                  v_cdgo_rspsta  := 1;
                  v_mnsje_rspsta := 'v_cdgo_rspsta: ' || v_cdgo_rspsta ||
                                    ' Problemas al ejecutar las reglas de negocio del sujeto no. v_json => ' ||
                                   --v_json || '. ' || 
                                    sqlcode || ' -- ' || sqlerrm;
                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                        null,
                                        'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                        v_nl,
                                        v_mnsje_rspsta,
                                        1);
              end;
            
              if v_rspstas.count = 0 then
                v_indcdor_cmple_cndcion := 'N';
                exit;
                v_cdgo_rspsta  := 2;
                v_mnsje_rspsta := 'v_cdgo_rspsta: ' || v_cdgo_rspsta ||
                                  ' Las validaciones por regla de negocio no arrojan resultados para v_json => ' ||
                                  v_json;
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                      v_nl,
                                      v_mnsje_rspsta,
                                      1);
              end if;
            
              if v_indcdor_cmplio = 'S' then
                v_indcdor_cmple_cndcion := 'S';
                v_indcdor_otrga_dscnto  := 'S';
              elsif v_indcdor_cmplio = 'N' then
                v_indcdor_cmple_cndcion := 'N';
                v_indcdor_otrga_dscnto  := 'N';
                exit;
              end if;
              v_mnsje_rspsta := 'v_indcdor_cmplio: ' || v_indcdor_cmplio ||
                                ' v_indcdor_cmple_cndcion=> ' ||
                                v_indcdor_cmple_cndcion ||
                                ' v_indcdor_otrga_dscnto=> ' ||
                                v_indcdor_otrga_dscnto;
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                    v_nl,
                                    v_mnsje_rspsta,
                                    1);
            
            end loop;
          
            if v_indcdor_cmple_cndcion = 'N' then
              exit;
            else
              continue;
            end if;
          
          elsif c_dscnto_cndcion.cdgo_dscnto_cndcion_tpo = 'DCM' then
            for c_vgncia_prdo_rgla in (select *
                                         from df_i_periodos
                                        where cdgo_clnte = p_cdgo_clnte
                                          and id_impsto = p_id_impsto
                                          and id_impsto_sbmpsto =
                                              p_id_impsto_sbmpsto
                                          and (vgncia * 100) + prdo between
                                              (c_rglas.vgncia_dsde * 100) +
                                              c_rglas.prdo_dsde and
                                              (c_rglas.vgncia_hsta * 100) +
                                              c_rglas.prdo_hsta) loop
            
              v_mnsje_rspsta := 'vgncia => ' || c_vgncia_prdo_rgla.vgncia ||
                                ' id_prdo => ' ||
                                c_vgncia_prdo_rgla.id_prdo || ' prdo => ' ||
                                c_vgncia_prdo_rgla.prdo;
              pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                    null,
                                    'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                    v_nl,
                                    v_mnsje_rspsta,
                                    1);
            
              begin
                select 1
                  into v_encntro_vgncia_prdo
                  from dual,
                       json_table(p_cdna_vgncia_prdo_pgo,
                                  '$.VGNCIA_PRDO[*]'
                                  columns(vgncia number path '$.vgncia',
                                          prdo number path '$.prdo',
                                          id_orgen number path '$.id_orgen')) as vgncia_prdo
                 where vgncia_prdo.vgncia = c_vgncia_prdo_rgla.vgncia
                   and vgncia_prdo.prdo = c_vgncia_prdo_rgla.prdo;
              
                v_mnsje_rspsta := 'v_encntro_vgncia_prdo => ' ||
                                  v_encntro_vgncia_prdo;
                pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                      null,
                                      'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                      v_nl,
                                      v_mnsje_rspsta,
                                      1);
              
                v_indcdor_otrga_dscnto := 'S';
              exception
                when no_data_found then
                  v_mnsje_rspsta := 'No encontro la vigencia ni en periodo en el json';
                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                        null,
                                        'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                        v_nl,
                                        v_mnsje_rspsta,
                                        1);
                
                  -- Se valida si el sujeto impuesto tiene saldo
                  begin
                    select 1
                      into v_encntro_sldo
                      from v_gf_g_cartera_x_vigencia
                     where id_sjto_impsto = p_id_sjto_impsto
                       and vgncia = c_vgncia_prdo_rgla.vgncia
                       and id_prdo = c_vgncia_prdo_rgla.prdo
                       and id_orgen = p_id_orgen
                       and vlor_sldo_cptal > 0;
                  exception
                    when others then
                      v_encntro_sldo := 0;
                      v_mnsje_rspsta := 'v_encntro_sldo => ' ||
                                        v_encntro_sldo || '. ' || sqlcode ||
                                        ' - ' || sqlerrm;
                      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                            null,
                                            'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                            v_nl,
                                            v_mnsje_rspsta,
                                            1);
                    
                  end;
                  v_mnsje_rspsta := 'v_encntro_sldo => ' || v_encntro_sldo;
                  pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                        null,
                                        'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                        v_nl,
                                        v_mnsje_rspsta,
                                        1);
                
                  if v_encntro_sldo > 1 then
                    v_indcdor_otrga_dscnto := 'N';
                    exit;
                  else
                    v_indcdor_otrga_dscnto := 'S';
                  end if;
                when others then
                  v_indcdor_otrga_dscnto := 'N';
                  exit;
              end;
            end loop;
          
            v_mnsje_rspsta := 'v_indcdor_otrga_dscnto => ' ||
                              v_indcdor_otrga_dscnto;
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                  v_nl,
                                  v_mnsje_rspsta,
                                  1);
          
            if v_indcdor_otrga_dscnto = 'S' then
              v_indcdor_otrga_dscnto := 'S';
            else
              v_indcdor_otrga_dscnto := 'N';
              exit;
            end if;
          end if;
        
        end loop;
        if v_indcdor_otrga_dscnto = 'S' then
          -- 03/11/2021. Se calcula el inter¿s bancario
          if (c_rglas.tpo_intres_bncrio = 'S') then
            v_dtos_dscntos.vlor_intres_bancario := pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
                                                                                                     p_id_impsto         => p_id_impsto,
                                                                                                     p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
                                                                                                     p_vgncia            => p_vgncia,
                                                                                                     p_id_prdo           => p_id_prdo,
                                                                                                     p_id_cncpto         => p_id_cncpto_base,
                                                                                                     p_cdgo_mvmnto_orgn  => p_cdgo_mvmnto_orgn,
                                                                                                     p_id_orgen          => p_id_orgen,
                                                                                                     p_vlor_cptal        => p_vlor_cptal,
                                                                                                     p_indcdor_clclo     => 'CLD',
                                                                                                     p_fcha_pryccion     => p_fcha_pryccion,
                                                                                                     p_tpo_intres        => 'B');
            v_vlor_sldo                         := v_dtos_dscntos.vlor_intres_bancario;
            v_mnsje_rspsta                      := 'v_vlor_intres_bancario ' ||
                                                   v_dtos_dscntos.vlor_intres_bancario;
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                  null,
                                  'pkg_re_documentos.fnc_gn_documento',
                                  v_nl,
                                  v_mnsje_rspsta,
                                  6);
            -----------------------------
          else
            v_vlor_sldo := p_vlor;
          end if;
        
          v_dtos_dscntos.id_dscnto_rgla := c_rglas.id_dscnto_rgla;
          v_dtos_dscntos.prcntje_dscnto := c_rglas.prcntje_dscnto;
          --v_dtos_dscntos.vlor_dscnto              := trunc(c_rglas.prcntje_dscnto * v_vlor_sldo);
          v_dtos_dscntos.vlor_dscnto := pkg_gn_generalidades.fnc_ca_expresion(p_vlor      => c_rglas.prcntje_dscnto *
                                                                                             v_vlor_sldo,
                                                                              p_expresion => v_exprsion); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles ); 
        
          v_mnsje_rspsta := '<------>  v_dtos_dscntos.vlor_dscnto ' ||
                            v_dtos_dscntos.vlor_dscnto;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                v_nl,
                                v_mnsje_rspsta,
                                6);
        
          v_dtos_dscntos.id_cncpto_dscnto      := c_rglas.id_cncpto_dscnto;
          v_dtos_dscntos.id_cncpto_dscnto_grpo := c_rglas.id_cncpto_dscnto_grpo;
          --v_vlor_sldo                             := v_vlor_sldo - pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion );  --round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
        else
          v_dtos_dscntos.id_dscnto_rgla        := null;
          v_dtos_dscntos.prcntje_dscnto        := null;
          v_dtos_dscntos.vlor_dscnto           := 0;
          v_dtos_dscntos.id_cncpto_dscnto      := null;
          v_dtos_dscntos.id_cncpto_dscnto_grpo := null;
        end if;
      
      else
        -- 03/11/2021. Se calcula el inter¿s bancario
        if (c_rglas.tpo_intres_bncrio = 'S') then
          v_dtos_dscntos.vlor_intres_bancario := pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte        => p_cdgo_clnte,
                                                                                                   p_id_impsto         => p_id_impsto,
                                                                                                   p_id_impsto_sbmpsto => p_id_impsto_sbmpsto,
                                                                                                   p_vgncia            => p_vgncia,
                                                                                                   p_id_prdo           => p_id_prdo,
                                                                                                   p_id_cncpto         => p_id_cncpto_base,
                                                                                                   p_cdgo_mvmnto_orgn  => p_cdgo_mvmnto_orgn,
                                                                                                   p_id_orgen          => p_id_orgen,
                                                                                                   p_vlor_cptal        => p_vlor_cptal,
                                                                                                   p_indcdor_clclo     => 'CLD',
                                                                                                   p_fcha_pryccion     => p_fcha_pryccion,
                                                                                                   p_tpo_intres        => 'B');
          v_vlor_sldo                         := v_dtos_dscntos.vlor_intres_bancario;
          v_mnsje_rspsta                      := 'v_vlor_intres_bancario ' ||
                                                 v_dtos_dscntos.vlor_intres_bancario;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                                v_nl,
                                v_mnsje_rspsta,
                                6);
          -----------------------------
        else
          v_vlor_sldo := p_vlor;
        end if;
        v_dtos_dscntos.id_dscnto_rgla := c_rglas.id_dscnto_rgla;
        v_dtos_dscntos.prcntje_dscnto := c_rglas.prcntje_dscnto;
        -- v_dtos_dscntos.vlor_dscnto              := trunc(c_rglas.prcntje_dscnto * v_vlor_sldo); -- pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion ); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
        v_dtos_dscntos.vlor_dscnto := pkg_gn_generalidades.fnc_ca_expresion(p_vlor      => c_rglas.prcntje_dscnto *
                                                                                           v_vlor_sldo,
                                                                            p_expresion => v_exprsion); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles ); 
        --pilas                                                                           
        v_mnsje_rspsta := '<*********>  v_dtos_dscntos.vlor_dscnto ' ||
                          v_dtos_dscntos.vlor_dscnto || 'v_vlor_sldo ' ||
                          v_vlor_sldo || 'c_rglas.prcntje_dscnto ' ||
                          c_rglas.prcntje_dscnto || ' v_exprsion ' ||
                          v_exprsion;
        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                              null,
                              'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                              v_nl,
                              v_mnsje_rspsta,
                              6);
      
        v_dtos_dscntos.id_cncpto_dscnto      := c_rglas.id_cncpto_dscnto;
        v_dtos_dscntos.id_cncpto_dscnto_grpo := c_rglas.id_cncpto_dscnto_grpo;
        --v_vlor_sldo                             := v_vlor_sldo - pkg_gn_generalidades.fnc_ca_expresion( p_vlor => c_rglas.prcntje_dscnto * v_vlor_sldo, p_expresion => v_exprsion ); -- round(c_rglas.prcntje_dscnto * v_vlor_sldo, v_nmro_dcmles );
      end if;
      v_dtos_dscntos.vlor_sldo       := v_vlor_sldo; -- Ley 2155. Saldo del inter¿s sobre el que se calcula el descuento - Convenios
      v_dtos_dscntos.ind_extnde_tmpo := c_rglas.ind_extnde_tmpo; -- Ley 2155. Fecha fin de la vigencia del descuento - Convenios
      v_dtos_dscntos.fcha_fin_dscnto := c_rglas.fcha_hsta; -- Ley 2155. Si el descuento extiende el tiempo de vignecia para las cuotas fuera de la vigencia inicial - Convenios
      /*      
      -- 3/11/2021 - SI EL DESCUENTO ES DE LA LEY 2155, SE RECALCULA
      if ( c_rglas.tpo_intres_bncrio = 'S' and v_dtos_dscntos.vlor_dscnto > 0 ) then
            v_dtos_dscntos.vlor_dscnto := p_vlor - ( v_dtos_dscntos.vlor_intres_bancario - v_dtos_dscntos.vlor_dscnto );
            v_mnsje_rspsta  := 'v_dtos_dscntos.vlor_dscnto tpo_intres_bncrio => ' || v_dtos_dscntos.vlor_dscnto;
            pkg_sg_log.prc_rg_log( p_cdgo_clnte, null, 'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',  v_nl, v_mnsje_rspsta, 1);
      end if;
      */
      -------------------------------------------------------------------------      
      v_mnsje_rspsta := 'id_dscnto_rgla => ' ||
                        v_dtos_dscntos.id_dscnto_rgla ||
                        ' prcntje_dscnto => ' ||
                        v_dtos_dscntos.prcntje_dscnto || ' vlor_dscnto => ' ||
                        v_dtos_dscntos.vlor_dscnto ||
                        ' id_cncpto_dscnto => ' ||
                        v_dtos_dscntos.id_cncpto_dscnto ||
                        ' id_cncpto_dscnto_grpo => ' ||
                        v_dtos_dscntos.id_cncpto_dscnto_grpo ||
                        ' v_vlor_sldo => ' || v_vlor_sldo;
      pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                            v_nl,
                            v_mnsje_rspsta,
                            1);
    
      pipe row(v_dtos_dscntos);
    end loop;
  
    /*if v_dtos_dscntos.count = 0 then
        v_dtos_dscntos.vlor_dscnto := 0;
    end if;*/
    pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                          null,
                          'pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo',
                          v_nl,
                          'Saliendo ' || systimestamp,
                          1);
  
  end;
