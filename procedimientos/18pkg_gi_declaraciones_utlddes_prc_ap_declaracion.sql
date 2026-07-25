/*
  * @Descripción  : Aplicación de Declaración
  * @Creación     : 27/11/2019
  * @Modificación : 27/11/2019
  * @Modificación : 08/03/2019
  * @Modificación : 07/11/2024 Luis Ariza
  */

  procedure prc_ap_declaracion(p_cdgo_clnte     in df_s_clientes.cdgo_clnte%type,
                               p_id_usrio       in sg_g_usuarios.id_usrio%type default null,
                               p_id_dclrcion    in gi_g_declaraciones.id_dclrcion%type,
                               o_vlor_sldo_fvor out number, --Variable que contiene el saldo a favor generado por la aplicación de una corrección de declaración por menor valor.                              
                               o_cdgo_rspsta    out number,
                               o_mnsje_rspsta   out varchar2);

							   
	/*
  * @Descripción  : Aplicación de Declaración
  * @Creación     : 27/11/2019
  * @Modificación : 27/11/2019
  * modificación  : 01/08/2024
  * Luis Ariza
  */
    procedure prc_ap_declaracion( p_cdgo_clnte     in  df_s_clientes.cdgo_clnte%type
                                , p_id_usrio        in  sg_g_usuarios.id_usrio%type 
                                , p_id_dclrcion     in  gi_g_declaraciones.id_dclrcion%type
                                , o_vlor_sldo_fvor  out number--Variable que contiene el saldo a favor generado por la aplicación de una corrección de declaración por menor valor.
                                , o_cdgo_rspsta     out number
                                , o_mnsje_rspsta    out varchar2 ) as
        v_nvel                  number;
        v_nmbre_up              sg_d_configuraciones_log.nmbre_up%type := 'pkg_gi_declaraciones_utlddes.prc_ap_declaracion';
        v_gi_g_declaraciones    gi_g_declaraciones%rowtype;
        v_id_lqdcion            gi_g_liquidaciones.id_lqdcion%type;
        v_cdgo_mvmnto_orgn      gf_g_movimientos_financiero.cdgo_mvmnto_orgn%type := 'DL';
        v_vlor_sldo_cptal       number;
        v_vlor_dscnto_sncion    number;
		v_indcdor_dclrcion_fnal varchar2(1);
        v_id_hmlgcion           number;
        v_hmlgcion_prpdad		pkg_gi_declaraciones.t_hmlgcion_prpdad := pkg_gi_declaraciones.t_hmlgcion_prpdad();
        v_prpddes_items			pkg_gi_declaraciones.t_prpddes_items := pkg_gi_declaraciones.t_prpddes_items(); --Nuevo
        v_id_frmlrio            number;
        
        
        v_vlor_interes      number := 0;
        v_vlor_interes_aux      number := 0;
        v_id_cncpto_interes number ;
        v_vlor_dscnto_int   number := 0;
        v_id_cncpto_dscnto  number;
        v_indcdor_clcla_intres varchar2(1) := 'N';
        v_vlor_ttal_sldo_crgo varchar2(100);
        
  begin
  
		--Respuesta Exitosa
		o_cdgo_rspsta := 0;		
		
		--Determinamos el Nivel del Log de la UP
			v_nvel := pkg_sg_log.fnc_ca_nivel_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up );
		
		o_mnsje_rspsta := 'Inicio del procedimiento ' || v_nmbre_up;
		o_vlor_sldo_fvor := 0;
		--Verifica si la Declaracion Existe 
		pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
							  p_id_impsto  => null,
							  p_nmbre_up   => v_nmbre_up,
							  p_nvel_log   => v_nvel,
							  p_txto_log   => o_mnsje_rspsta,
							  p_nvel_txto  => 1);
		o_vlor_sldo_fvor := 0;    
		--Verifica si la Declaracion Existe 
		begin
			select /*+ RESULT_CACHE */
				a.*
			into v_gi_g_declaraciones
			from gi_g_declaraciones a
			where a.id_dclrcion = p_id_dclrcion
			and a.cdgo_dclrcion_estdo in ( 'PRS' , 'RLA' );
		exception
		 when no_data_found then
				o_cdgo_rspsta  := 1;
				o_mnsje_rspsta := o_cdgo_rspsta || '. La declaracion id[' || p_id_dclrcion || '], no existe en el sistema o no se encuentra presentada.';
				pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
								  p_id_impsto  => null,
								  p_nmbre_up   => v_nmbre_up,
								  p_nvel_log   => v_nvel,
								  p_txto_log   => o_mnsje_rspsta,
								  p_nvel_txto  => 3);
			return;
		end;
		begin
			select a.indcdor_dclrcion_fnal,
                   c.id_frmlrio
			into v_indcdor_dclrcion_fnal,
                v_id_frmlrio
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

        --Up Para Generar Liquidacion de Declaracion
        pkg_gi_declaraciones_utlddes.prc_ge_lqdcion_pntual_dclrcion( p_cdgo_clnte   => p_cdgo_clnte
                                                                   , p_id_usrio     => p_id_usrio
                                                                   , p_id_dclrcion  => p_id_dclrcion
                                                                   , o_id_lqdcion   => v_id_lqdcion
                                                                   , o_cdgo_rspsta  => o_cdgo_rspsta
                                                                   , o_mnsje_rspsta => o_mnsje_rspsta );


        --pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'Liq. creada: '||v_id_lqdcion , 1 );
                             
        --Verifica si Hubo Error
        if( o_cdgo_rspsta <> 0 ) then
            o_cdgo_rspsta  := 2;
            o_mnsje_rspsta := o_cdgo_rspsta || '. ' || o_mnsje_rspsta;
            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                 , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
            return;
        end if;

        --Up para Generar los Movimientos Financieros de Declaracion  
        pkg_gf_movimientos_financiero.prc_gn_paso_liquidacion_mvmnto( p_cdgo_clnte        => p_cdgo_clnte
                                                                    , p_id_lqdcion        => v_id_lqdcion 
                                                                    , p_cdgo_orgen_mvmnto => v_cdgo_mvmnto_orgn
                                                                    , p_id_orgen_mvmnto   => p_id_dclrcion
                                                                    , o_cdgo_rspsta       => o_cdgo_rspsta  
                                                                    , o_mnsje_rspsta      => o_mnsje_rspsta );

        --pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'Paso a cartera OK' , 1 );

       --Verifica si Hubo Error
		if (o_cdgo_rspsta <> 0) then
		  o_cdgo_rspsta  := 3;
		  o_mnsje_rspsta := o_cdgo_rspsta ||
							'. No fue posible generar el paso a movimientos financiero, ' ||
							o_mnsje_rspsta;
		  pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
								p_id_impsto  => null,
								p_nmbre_up   => v_nmbre_up,
								p_nvel_log   => v_nvel,
								p_txto_log   => o_mnsje_rspsta,
								p_nvel_txto  => 3);
		  return;
		end if;   

        --Cursor de los Movimientos Financieros Generado
        for c_mvmntos_fnncro in (
										select a.id_mvmnto_dtlle
                                           , a.id_impsto_acto_cncpto
                                        from gf_g_movimientos_detalle a
										where exists(
														select 1
														from gf_g_movimientos_financiero b
														where b.cdgo_clnte        = p_cdgo_clnte
														and b.id_impsto         = v_gi_g_declaraciones.id_impsto
														and b.id_impsto_sbmpsto = v_gi_g_declaraciones.id_impsto_sbmpsto 
														and b.id_sjto_impsto    = v_gi_g_declaraciones.id_sjto_impsto
														and b.vgncia            = v_gi_g_declaraciones.vgncia
														and b.id_prdo           = v_gi_g_declaraciones.id_prdo
														and b.cdgo_mvmnto_orgn  = v_cdgo_mvmnto_orgn
														and b.id_orgen          = p_id_dclrcion
														and b.id_mvmnto_fncro   = a.id_mvmnto_fncro
													)
                                ) loop

            --Actualiza los Movimientos Financieros a Declaracion MF
            update gi_g_dclrcnes_mvmnto_fnncro
               set id_mvmnto_dtlle       = c_mvmntos_fnncro.id_mvmnto_dtlle
             where id_dclrcion           = p_id_dclrcion
               and id_impsto_acto_cncpto = c_mvmntos_fnncro.id_impsto_acto_cncpto;    
            
            o_mnsje_rspsta := 'id_impsto_acto_cncpto => '||c_mvmntos_fnncro.id_impsto_acto_cncpto ||'- id_mvmnto_dtlle => '||c_mvmntos_fnncro.id_mvmnto_dtlle;
            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                 , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
        end loop;

        --pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'Saliendo del for update gi_g_dclrcnes_mvmnto_fnncro' , 1 );

		--Determina que la Declaracion es por Correccion
		pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                v_nmbre_up,
                                v_nvel,
                                'Antes de if   v_gi_g_declaraciones.id_dclrcion_crrccion is not null' || v_gi_g_declaraciones.id_dclrcion_crrccion,
                                1);
         --Condicional que determinar la aplicación de los anticipos registrados en una declaración
         --de PAGO FINAL - DELINEACIÓN URBANA
        if v_indcdor_dclrcion_fnal = 'N'  or v_gi_g_declaraciones.id_dclrcion_crrccion is  null then
               pkg_sg_log.prc_rg_log(p_cdgo_clnte,
								null,
								v_nmbre_up,
								v_nvel,
								'2 Antes de actualizar los anticipos p_id_dclrcion=>  ' ||p_id_dclrcion,1);
                
				begin
					update gi_g_declaraciones_anticipo a 
					set aplcdo = 'S' 
					where a.id_dclrcion = p_id_dclrcion;
				exception 
					when no_data_found then 
						null;
					when others then
					
					pkg_sg_log.prc_rg_log(p_cdgo_clnte,
									null,
									v_nmbre_up,
									v_nvel,
									'Error al intentar actualizar los anticipos',
									1);
				end;
                
                 o_mnsje_rspsta := 'Entro en proceso registrar anticipos ';
                
                begin
                    select	id_hmlgcion
                    into	v_id_hmlgcion
                    from	gi_d_homologaciones
                    where	cdgo_hmlgcion	= 'PRD';
                exception
                    when others then
                    o_cdgo_rspsta	:= 10;
                   
                    return;
                end;
                
                v_hmlgcion_prpdad := pkg_gi_declaraciones.fnc_co_id_hmlgcion_prpdad (p_id_hmlgcion		=>	v_id_hmlgcion,
																			 p_cdgo_prpdad		=>	'ANC');  
                                                                             
                v_prpddes_items := pkg_gi_declaraciones.fnc_co_hmlgcnes_prpddes_items ( p_id_hmlgcion_prpdad	=>	v_hmlgcion_prpdad.id_hmlgcion_prpdad,
                                                                                p_id_frmlrio			=>	v_id_frmlrio); 
                                                                                
                 pkg_gi_declaraciones.prc_ap_declaracion_anticipo_crrcion(   p_cdgo_clnte   => p_cdgo_clnte,
                                                                   p_id_dclrcion                => p_id_dclrcion,
                                                                   p_id_dclrcion_atrbto         => v_prpddes_items.id_frmlrio_rgion_atrbto,                                           
                                                                   o_cdgo_rspsta                => o_cdgo_rspsta,
                                                                   o_mnsje_rspsta               => o_mnsje_rspsta);
           end if;
           
        if( v_gi_g_declaraciones.id_dclrcion_crrccion is not null ) then 

			pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            v_nvel,
                            'id_dclrcion_crrccion: ' ||
                            v_gi_g_declaraciones.id_dclrcion_crrccion,
                            1);
                            
                        pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                            null,
                            v_nmbre_up,
                            v_nvel,
                            'v_indcdor_dclrcion_fnal: ' ||
                            v_indcdor_dclrcion_fnal,
                            1);
                            
        
           
      --Anula la Cartera Anterior
		if v_indcdor_dclrcion_fnal = 'S'  or v_gi_g_declaraciones.id_dclrcion_crrccion is not null then
			 pkg_sg_log.prc_rg_log(p_cdgo_clnte,
								null,
								v_nmbre_up,
								v_nvel,
								'Entro a anaular el movimiento financiero anterior: v_cdgo_mvmnto_orgn =>  ' ||
								v_cdgo_mvmnto_orgn,
								1);
				update gf_g_movimientos_financiero
				   set cdgo_mvnt_fncro_estdo = 'AN'
				 where cdgo_mvmnto_orgn = v_cdgo_mvmnto_orgn
				   and id_orgen = v_gi_g_declaraciones.id_dclrcion_crrccion;
		end if;
        
        
          pkg_sg_log.prc_rg_log(p_cdgo_clnte,
								null,
								v_nmbre_up,
								v_nvel,
								'2 Antes de p_id_dclrcion =>  ' ||p_id_dclrcion,1);
         
         
            --Busca los Datos de la Declaracion Anterior
            declare
                v_vlor_pago                 gi_g_declaraciones.vlor_pago%type := 0;
                v_json_crtra                clob;
                v_vlor_sldo_fvor            gf_g_saldos_favor.vlor_sldo_fvor%type := 0;
                v_vlor_sldo_fvor_sn         gf_g_saldos_favor.vlor_sldo_fvor%type := 0;
                v_cdgo_mvmnto_orgn_crrccion varchar2(2) := 'DC'; --Declaracion por Correccion
                v_fcha_vncmnto              date;
                v_json_dclrcion             clob;
                v_vlor_rcdo                 gi_g_declaraciones.vlor_pago%type;
                v_vlor_sldo_fvor_ant        number  :=0;
                v_ttal_vlor_sldo_fvor_ant   number  :=0;
                v_json_dscnto        		clob;
                v_json_indcdor_clcla_intres clob;
                v_json_object        		json_object_t;
                v_json               		clob;
            begin

				--Verifica si la Declaracion Existe       
				 pkg_sg_log.prc_rg_log(p_cdgo_clnte,
										null,
										v_nmbre_up,
										v_nvel,
										'Antes consultar si tiene pagos anteriores ' || v_gi_g_declaraciones.id_dclrcion_crrccion,
										1);
                begin                     
                     --> Req. 0024594. Se consultan todos los pagos realizados a la vigencia-periodo
                     v_fcha_vncmnto := null;
                     for c_pgos in (
                                     WITH Correcciones (id_dclrcion, id_dclrcion_crrccion,id_rcdo,vlor_pago,fcha_vncmnto) AS (
                                        SELECT id_dclrcion,
                                               id_dclrcion_crrccion,
                                               id_rcdo,
                                               vlor_pago,
                                               (case
                                                 when trunc(fcha_prsntcion) >
                                                      trunc(fcha_prsntcion_pryctda) then
                                                  trunc(fcha_prsntcion)
                                                 else
                                                  trunc(fcha_prsntcion_pryctda)
                                                end) fcha_vncmnto
                                        FROM gi_g_declaraciones
                                        WHERE id_dclrcion = v_gi_g_declaraciones.id_dclrcion_crrccion  -- El ID de la declaración que quieres buscar
                                        
                                        UNION ALL
                                        
                                        SELECT d.id_dclrcion, 
                                               d.id_dclrcion_crrccion,   
                                               d.id_rcdo,
                                               d.vlor_pago,
                                               (case
                                                 when trunc(fcha_prsntcion) >
                                                      trunc(fcha_prsntcion_pryctda) then
                                                  trunc(fcha_prsntcion)
                                                 else
                                                  trunc(fcha_prsntcion_pryctda)
                                                end) fcha_vncmnto
                                        FROM gi_g_declaraciones d
                                        INNER JOIN Correcciones c
                                        ON d.id_dclrcion = c.id_dclrcion_crrccion
                                       -- and d.cdgo_dclrcion_estdo in ( 'APL', 'RLA')
                                    )
                                    SELECT * 
                                    FROM Correcciones
                                    order by id_dclrcion
                                ) loop
            pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                v_nmbre_up,
                                v_nvel,
                                'c_pgos.id_dclrcion: ' || c_pgos.id_dclrcion,
                                1);
                select  sum(nvl(vlor_hber,0))
                into    v_vlor_rcdo
                from    v_gf_g_movimientos_detalle  a
                join    df_i_conceptos              b on a.id_cncpto = b.id_cncpto and b.sncion = 'N'
                where   id_orgen = c_pgos.id_dclrcion 
                and     cdgo_mvmnto_orgn_dtlle = 'RE'
                and     cdgo_mvmnto_tpo in ( 'PC' ,'PI'/*,'DI'*/ ) ;  
                
                 
                 begin
                    select /*+ RESULT_CACHE */ 
                       nvl(b.vlor_sldo_fvor,0)
                    into v_vlor_sldo_fvor_ant
                    from re_g_recaudos a
                    join gf_g_saldos_favor b on a.id_sldo_fvor = b.id_sldo_fvor
                    where a.id_orgen            = c_pgos.id_dclrcion
                    and a.cdgo_rcdo_estdo    = 'AP'
                    --and b.indcdor_rcncdo     = 'N'
                    and a.cdgo_rcdo_orgn_tpo = 'DL';
                 exception
                    when no_data_found  then
                        v_vlor_sldo_fvor_ant := 0;
                    when others     then
                      o_cdgo_rspsta  := 4;
                          o_mnsje_rspsta := o_cdgo_rspsta || 'Error al consultar el SAF de la declaracion id[' || v_gi_g_declaraciones.id_dclrcion_crrccion || ']';
                          pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                               , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                          return;  
                end;                       
						pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                v_nmbre_up,
                                v_nvel,
                                'c_pgos.id_dclrcion: ' || c_pgos.id_dclrcion|| '- v_vlor_rcdo: '||v_vlor_rcdo,
                                1);
						v_ttal_vlor_sldo_fvor_ant := v_ttal_vlor_sldo_fvor_ant + nvl(v_vlor_sldo_fvor_ant,0);
                        v_vlor_pago := v_vlor_pago + nvl(v_vlor_rcdo,0) ; 
                        if ( v_vlor_rcdo > 0 and v_fcha_vncmnto is null ) then
                            v_fcha_vncmnto := c_pgos.fcha_vncmnto ;
                        end if;
						
						pkg_sg_log.prc_rg_log(p_cdgo_clnte,
                                null,
                                v_nmbre_up,
                                v_nvel,
                                'v_vlor_pago: ' || v_vlor_pago,
                                1);
                    end loop; -- FIN cursor c_pgos
                    --------------------------------------------------------------------------- 
                    v_vlor_pago := v_vlor_pago - v_ttal_vlor_sldo_fvor_ant;
                    
                     pkg_sg_log.prc_rg_log(p_cdgo_clnte,
											null,
											v_nmbre_up,
											v_nvel,
											'Antes de if  v_ttal_vlor_sldo_fvor_ant => ' || v_ttal_vlor_sldo_fvor_ant,
											1);                    
					 pkg_sg_log.prc_rg_log(p_cdgo_clnte,
											null,
											v_nmbre_up,
											v_nvel,
											'Antes de if  v_fcha_vncmnto is null ' || v_fcha_vncmnto,
											1);                    
                    if v_fcha_vncmnto is null then
                        begin
                            select ( case when trunc(a.fcha_prsntcion) > trunc(a.fcha_prsntcion_pryctda) then
                                         trunc(a.fcha_prsntcion)
                                     else
                                         trunc(a.fcha_prsntcion_pryctda)
                                     end )
                              into  v_fcha_vncmnto
                              from gi_g_declaraciones a
                             where a.id_dclrcion = v_gi_g_declaraciones.id_dclrcion_crrccion;
                        exception
                             when no_data_found then
                                  o_cdgo_rspsta  := 4;
                                  o_mnsje_rspsta := o_cdgo_rspsta || '. La declaracion id[' || v_gi_g_declaraciones.id_dclrcion_crrccion || '],no existe en el sistema.';
                                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                                  return;
                        end;                    
                    end if;
                                
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'v_vlor_pago: '||v_vlor_pago||' - v_fcha_vncmnto: '||v_fcha_vncmnto , 1 );

                exception
                     when no_data_found then
                          o_cdgo_rspsta  := 4;
                          o_mnsje_rspsta := o_cdgo_rspsta || '. La declaracion id[' || v_gi_g_declaraciones.id_dclrcion_crrccion || '], no existe en el sistema.';
                          pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                               , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                          return;
                end;
                
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                     , p_nvel_log => v_nvel , p_txto_log => 'prc_ap_recaudo_prprcnal desde declaraciones prc_ap_declaracion: '||v_vlor_pago , p_nvel_txto => 1 );
               
                pkg_gi_declaraciones.prc_co_homologacion(  p_cdgo_clnte    => p_cdgo_clnte,
                                                           p_cdgo_hmlgcion => 'FSN',
                                                           p_cdgo_prpdad   => 'CIC',
                                                           p_id_dclrcion   => p_id_dclrcion,
                                                           o_vlor          => v_vlor_ttal_sldo_crgo,
                                                           o_cdgo_rspsta   => o_cdgo_rspsta,
                                                           o_mnsje_rspsta  => o_mnsje_rspsta);
                                                           
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                     , p_nvel_log => v_nvel , p_txto_log => 'v_vlor_ttal_sldo_crgo: '||v_vlor_ttal_sldo_crgo , p_nvel_txto => 1 );
                                                                          
            if (o_cdgo_rspsta <> 0) then
                o_cdgo_rspsta  := 1;
                o_mnsje_rspsta := 'Error al consultar el total saldo a cargo ' || o_cdgo_rspsta ;
                return;
            end if;         
               /*
                    Se actualizan los valores de interes y descuento de interes para los conceptos capital diferente de sanción.
                    con el fin de consultar los interes netos del capital que se registro en gi_g_dclrcnes_mvmnto_fnncr y su descuento 
                    de interes neto.
               */
                begin
                o_mnsje_rspsta := 'Antes de entrar al nuevo proceso';
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                                       
                    for c_dclrcnes_mvmnto_fnncr in (select a.* 
                                                    from gi_g_dclrcnes_mvmnto_fnncro a
                                                    join df_i_conceptos b  on a.id_cncpto = b.id_cncpto
                                                    where a.id_dclrcion = v_gi_g_declaraciones.id_dclrcion 
                                                    and a.vlor_dbe > 0
                                                    and a.cdgo_cncpto_tpo <> 'I' 
                                                    and b.sncion         <> 'S'
                                                    order by 1 asc ) loop
                         o_mnsje_rspsta := 'Entro al nuevo proceso c_dclrcnes_mvmnto_fnncr.id_cncpto => '||c_dclrcnes_mvmnto_fnncr.id_cncpto;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                        begin
                         
                            select pkg_gf_movimientos_financiero.fnc_cl_interes_mora(p_cdgo_clnte       => p_cdgo_clnte,
                                                                                    p_id_impsto         => v_gi_g_declaraciones.id_impsto,        
                                                                                    p_id_impsto_sbmpsto => v_gi_g_declaraciones.id_impsto_sbmpsto,
                                                                                    p_vgncia            => v_gi_g_declaraciones.vgncia ,          
                                                                                    p_id_prdo           => v_gi_g_declaraciones.id_prdo ,  
                                                                                    p_id_cncpto         => c_dclrcnes_mvmnto_fnncr.id_cncpto, --v_id_cncpto_cptal
                                                                                    p_vlor_cptal        => c_dclrcnes_mvmnto_fnncr.vlor_dbe,                                                                                                         
                                                                                    p_indcdor_clclo     => 'CLD',
                                                                                    p_cdgo_mvmnto_orgn  => 'DL',
                                                                                    p_id_orgen          => p_id_dclrcion, 
                                                                                    p_fcha_pryccion     => v_fcha_vncmnto)  as interes
                            into    v_vlor_interes
                            from dual;
                             o_mnsje_rspsta := 'id_cncpto => '||c_dclrcnes_mvmnto_fnncr.id_cncpto ||' v_vlor_interes => '||v_vlor_interes;
                             pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                    , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                            
                            /*
                                Esta función simula el calculo que hace el formulario de declaración, confirmando sí debe o no calcular intereses en la corrección
                                De esta forma podemos consulta si el valor  de v_vlor_interes_aux  es igual a cero 0, indica que no se debe tiene derecho a interes
                                Sí es mayor que cero si se debe calcular los intereses.
                            */
                           /* select pkg_gi_declaraciones_funciones.fnc_co_cncpto_intrs_vlddo_2(  p_cdgo_clnte                    => p_cdgo_clnte,
                                                                                                p_id_dclrcion_vgncia_frmlrio    => v_gi_g_declaraciones.id_dclrcion_vgncia_frmlrio,  
                                                                                                p_id_cncpto                     => c_dclrcnes_mvmnto_fnncr.id_cncpto, --v_id_cncpto_cptal
                                                                                                p_vlor_cncpto                   => c_dclrcnes_mvmnto_fnncr.vlor_dbe,                                                                                                         
                                                                                                p_id_dclrcion		            => p_id_dclrcion,
                                                                                                p_id_dclrcion_antrior			=> v_gi_g_declaraciones.id_dclrcion_crrccion,
                                                                                                p_fcha_vncmnto                  => v_fcha_vncmnto,
                                                                                                p_vlor_ttal                     =>to_number(v_vlor_ttal_sldo_crgo))  as interes
                            into    v_vlor_interes_aux
                            from dual;
                           
                           
                           /*
                            Condición que valida sí para una corrección se debe calcular o no intereses.
                                Ejemplo: Declaración inicial Dentro de la fecha limiete, y su corrección fue presentada por igual valor pero fuera
                                de la fecha limiete, es decir que no debe calcular intereses
                                
                                la variable v_indcdor_clcla_intres se añade al json_crtra que se envía a pkg_re_recaudos.prc_ap_recaudo_prprcnal
                                y sí la variable  v_indcdor_clcla_intres es igual a 'S' calcula interes de lo contrario no calcula intereses.
                           
                           
                           if v_vlor_interes_aux > 0 then
                                v_indcdor_clcla_intres := 'S';
                           else
                                v_indcdor_clcla_intres := 'N';
                           end if;*/
                            
                            o_mnsje_rspsta := 'v_indcdor_clcla_intres => '||v_indcdor_clcla_intres;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                    , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );  
                        exception
                            when    others   then
                                o_mnsje_rspsta := 'Error al calcular interes del id_concepto ['||c_dclrcnes_mvmnto_fnncr.id_cncpto||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                        end;  
                        
                        
                         o_mnsje_rspsta := 'Calculo interes v_vlor_interes => '||v_vlor_interes;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                        
                        --Se consulta el concepto de interes relacional de los conceptos capital 
                        begin
                            select  a.id_cncpto
                            into    v_id_cncpto_interes
                            from gi_g_dclrcnes_mvmnto_fnncro a  
                            where a.id_dclrcion = p_id_dclrcion 
                            and a.id_cncpto_rlcnal  = c_dclrcnes_mvmnto_fnncr.id_cncpto  
                            and a.cdgo_cncpto_tpo = 'I';
                         exception
                            when no_data_found  then
                                o_mnsje_rspsta := 'No sé encontró el concepto de interes para el id_concepto  ['||c_dclrcnes_mvmnto_fnncr.id_cncpto||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                            when    others   then
                                o_mnsje_rspsta := 'Error al calcular interes del id_concepto ['||c_dclrcnes_mvmnto_fnncr.id_cncpto||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                        end;  
                         o_mnsje_rspsta := 'Antes de actualizar intereses v_id_cncpto_interes => '||v_id_cncpto_interes;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                       
                        begin
                            update   gi_g_dclrcnes_mvmnto_fnncro a 
                            set      a.vlor_dbe =  v_vlor_interes 
                            where a.id_dclrcion = p_id_dclrcion
                            and a.id_cncpto = v_id_cncpto_interes
                            and a.cdgo_cncpto_tpo = 'I';
                         exception
                            
                            when    others   then
                                o_mnsje_rspsta := 'Error al actualizar interes del id_concepto ['||v_id_cncpto_interes||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                        end;  
                        o_mnsje_rspsta := 'Intereses actualizados   v_id_cncpto_interes => '||v_id_cncpto_interes;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                        --Se calcula el nuevo descuento del interes neto
                        begin
                            select  vlor_dscnto
                            into    v_vlor_dscnto_int
                            from    table(pkg_re_documentos.fnc_cl_descuento_x_vgncia_prdo(p_cdgo_clnte             => p_cdgo_clnte,
                                                                                           p_id_impsto              => v_gi_g_declaraciones.id_impsto,        
                                                                                           p_id_impsto_sbmpsto      => v_gi_g_declaraciones.id_impsto_sbmpsto,
                                                                                           p_vgncia                 => v_gi_g_declaraciones.vgncia ,          
                                                                                           p_id_prdo                => v_gi_g_declaraciones.id_prdo , 
                                                                                           p_id_cncpto              => v_id_cncpto_interes,
                                                                                           p_id_sjto_impsto         => v_gi_g_declaraciones.id_sjto_impsto ,
                                                                                           p_fcha_pryccion          => to_date(v_fcha_vncmnto, 'dd/mm/yyyy'),
                                                                                           p_vlor                   => v_vlor_interes,
                                                                                           p_cdna_vgncia_prdo_pgo   => '{}',
                                                                                           p_cdgo_orgen             => 'DCL'  ))  a; 
                           
                            o_mnsje_rspsta := 'v_id_cncpto_interes => '||v_id_cncpto_interes ||' v_vlor_dscnto_int => '||v_vlor_dscnto_int;
                             pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                                                                                                       
                         exception
                            when    others   then
                                o_mnsje_rspsta := 'Error al calcular descuento de interes del id_concepto ['||v_id_cncpto_interes||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                        end;  
                        o_mnsje_rspsta := 'Calculo descuentos v_vlor_dscnto_int => '||v_vlor_dscnto_int;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                        
                        begin                                                              
                            select a.id_cncpto
                            into   v_id_cncpto_dscnto
                            from gi_g_dclrcnes_mvmnto_fnncro a  
                            where a.id_dclrcion = p_id_dclrcion and
                            a.id_cncpto_rlcnal  = v_id_cncpto_interes
                            and a.cdgo_cncpto_tpo = 'D';     
                         exception
                             when no_data_found  then
                                o_mnsje_rspsta := 'No sé encontró el concepto de descuento para el id_concepto  ['||v_id_cncpto_interes||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                            when    others   then
                                o_mnsje_rspsta := 'Error al consultar el concepto de descuento para el id_concepto ['||v_id_cncpto_interes||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                        end;  
                         o_mnsje_rspsta := 'Antes de actualizar descuentos v_id_cncpto_dscnto => '||v_id_cncpto_dscnto;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                        begin               
                            update   gi_g_dclrcnes_mvmnto_fnncro a 
                            set      a.vlor_hber = v_vlor_dscnto_int
                            where a.id_dclrcion = p_id_dclrcion
                            and a.id_cncpto = v_id_cncpto_dscnto
                            and a.cdgo_cncpto_tpo = 'D';
                         exception
                            when    others   then
                                o_mnsje_rspsta := 'Error al actualizar descuento de interes  del id_concepto ['||v_id_cncpto_dscnto||']';
                                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                                continue;
                        end;  
                         o_mnsje_rspsta := 'Descuento actualizados   v_id_cncpto_dscnto => '||v_id_cncpto_dscnto;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 ); 
                    end loop;
                exception
                    when others then
                        o_cdgo_rspsta  := 4;
                        o_mnsje_rspsta := o_cdgo_rspsta || '.Error a intentar actualizar los movimientos financieros registrados de la declaracion id[' || v_gi_g_declaraciones.id_dclrcion_crrccion || ']';
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                               , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                        return;
                end;
                        o_mnsje_rspsta := 'Salio del nuevo proceso ';
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                
                --Json de Cartera de la Declaracion por Correccion (Sin Sancion)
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
                                                              , 'vlor_sldo_cptal' value a.vlor_sldo_cptal /*- (select d.vlor_dbe
                                                                                          from gi_g_dclrcnes_mvmnto_fnncro d                                       
                                                                                          where d.id_dclrcion = v_gi_g_declaraciones.id_dclrcion_crrccion--1547793 
                                                                                          and d.id_cncpto = a.id_cncpto ) )*/
                                                              , 'id_impsto_acto_cncpto' value a.id_impsto_acto_cncpto
                                                              , 'fcha_vncmnto' value a.fcha_vncmnto
                                                              , 'cdgo_mvmnto_orgn' value a.cdgo_mvmnto_orgn
                                                              , 'id_orgen' value a.id_orgen ) 
                                                      returning clob
                                                 )
                      absent on null
                      returning clob
                    ) as json
                 into v_json_crtra
                 from v_gf_g_cartera_x_concepto a
                 join df_i_conceptos b
                   on a.id_cncpto = b.id_cncpto
                where a.cdgo_clnte        = p_cdgo_clnte
                  and a.id_impsto         = v_gi_g_declaraciones.id_impsto
                  and a.id_impsto_sbmpsto = v_gi_g_declaraciones.id_impsto_sbmpsto
                  and a.id_sjto_impsto    = v_gi_g_declaraciones.id_sjto_impsto
                  and a.id_mvmnto_fncro  in (
                                                    select c.id_mvmnto_fncro
                                                      from gi_g_dclrcnes_mvmnto_fnncro b
                                                      join gf_g_movimientos_detalle c
                                                        on b.id_mvmnto_dtlle = c.id_mvmnto_dtlle 
                                                     where b.id_dclrcion     = v_gi_g_declaraciones.id_dclrcion
                                                       and b.id_mvmnto_dtlle is not null
                                                  group by c.id_mvmnto_fncro
                                            )
                  and a.vlor_sldo_cptal > 0
                  and b.sncion         <> 'S';
 
                o_mnsje_rspsta := 'v_json_crtra b.sncion  <> S id_dclrcion => '||v_json_crtra;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
         
          begin
            select case 
                when sum(a.vlor_dbe) > 0 then
                    'S'
                else 
                    'N'
                end  as aplca_intres
                into   v_indcdor_clcla_intres
            from   gi_g_dclrcnes_mvmnto_fnncro a 
            where a.id_dclrcion = v_gi_g_declaraciones.id_dclrcion_crrccion 
            and a.cdgo_cncpto_tpo = 'I' ;
        exception
            when    others      then
                o_cdgo_rspsta  := 4;
                o_mnsje_rspsta := o_cdgo_rspsta || '.Error a intentar consultar los movimientos financieros de interes registrados de la declaracion id[' || v_gi_g_declaraciones.id_dclrcion_crrccion || ']';
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
                return;
        end;
        
        
         o_mnsje_rspsta := o_cdgo_rspsta || 'v_indcdor_clcla_intres [ ' || v_indcdor_clcla_intres|| ' ]';
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
         --Json de indicador calcula interes: Según la validación de la función X devuelve si debe calcular o no intereses y se envía
         --en el json para determinar si debe calcular intereses o no.
         select json_object( 'indcdor_clcla_intres' value v_indcdor_clcla_intres                                                                   
                absent on null
                returning clob
             )  as json
          into v_json_indcdor_clcla_intres
          from dual a;         
        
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
             
             
      --  v_json_crtra := '{}';
        --Asigna el Json al Objeto
        v_json_object := json_object_t(v_json_crtra);
        --Merge de Json de Cartera Documento y Descuentos
       -- v_json_dscnto := '{}';
        v_json_object.mergepatch( json_object_t(v_json_dscnto));
        
        --v_json_indcdor_clcla_intres
         v_json_object.mergepatch( json_object_t(v_json_indcdor_clcla_intres));
        --Json de Aplicador
        v_json := v_json_object.to_clob();
        
          o_mnsje_rspsta := 'v_json  => '||v_json;
                pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                       , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                --Cursor de Cartera Aplicada (Sin Sancion)
                for c_crtra in (
                                    select a.*
                                        from table ( pkg_re_recaudos.prc_ap_recaudo_prprcnal( p_cdgo_clnte        => p_cdgo_clnte
                                     -- from table ( pkg_re_recaudos.prc_ap_recaudo_prprcnal_correccion2( p_cdgo_clnte        => p_cdgo_clnte
                                                                                                      , p_id_impsto         => v_gi_g_declaraciones.id_impsto
                                                                                                      , p_id_impsto_sbmpsto => v_gi_g_declaraciones.id_impsto_sbmpsto
                                                                                                      , p_fcha_vncmnto      => v_fcha_vncmnto
                                                                                                      , p_vlor_rcdo         => v_vlor_pago
                                                                                                      , p_json_crtra        => v_json --v_json_crtra 
                                                                                                      )) a
                                     where a.cdgo_mvmnto_tpo in ( 'SF' , 'PC' , 'PI' , 'IT', 'DI')
                               ) 
                loop 
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                         , p_nvel_log => v_nvel , p_txto_log => 'v_cdgo_mvmnto_orgn_crrccion: '||v_cdgo_mvmnto_orgn_crrccion  ||
                                                                                ' c_crtra.cdgo_mvmnto_tpo: '||c_crtra.cdgo_mvmnto_tpo  ||
                                                                                ' c_crtra.id_cncpto: '||c_crtra.id_cncpto  ||
                                                                                ' c_crtra.vlor_dbe: '||c_crtra.vlor_dbe  ||
                                                                                ' c_crtra.vlor_hber: '||c_crtra.vlor_hber  
                                         , p_nvel_txto => 1 );
                             
                    --Indicador de Saldo a Favor
                    if( c_crtra.cdgo_mvmnto_tpo = 'SF' ) then 
                        v_vlor_sldo_fvor := v_vlor_sldo_fvor + c_crtra.vlor_sldo_fvor;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'c_crtra.vlor_sldo_fvor: '||c_crtra.vlor_sldo_fvor , 1 );
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'v_vlor_sldo_fvor: '||v_vlor_sldo_fvor , 1 );
                        continue;
                    end if;

                    --Tipo de Movimiento
                    c_crtra.cdgo_mvmnto_tpo := ( case when c_crtra.cdgo_mvmnto_tpo = 'IT' then 'AD' else 'AC' end );
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'c_crtra.cdgo_mvmnto_tpo: '||c_crtra.cdgo_mvmnto_tpo , 1 );

                    o_mnsje_rspsta := 'Antes de insertar gf_g_movimientos_detalle v_vlor_pago => '||v_vlor_pago||' - concepto: '||c_crtra.id_cncpto;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                    
                     o_mnsje_rspsta := 'Antes de insertar gf_g_movimientos_detalle c_crtra.vlor_dbe: '||c_crtra.vlor_dbe;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );               
                                   
                    --Inserta los Movimientos Financiero
                    -- se quita del comentario
                    begin
                        insert into gf_g_movimientos_detalle
						  (id_mvmnto_fncro,
						   cdgo_mvmnto_orgn,
						   id_orgen,
						   cdgo_mvmnto_tpo,
						   vgncia,
						   id_prdo,
						   cdgo_prdcdad,
						   fcha_mvmnto,
						   id_cncpto,
						   id_cncpto_csdo,
						   vlor_dbe,
						   vlor_hber,
						   actvo,
						   gnra_intres_mra,
						   fcha_vncmnto,
						   id_impsto_acto_cncpto)
						values
						  (c_crtra.id_mvmnto_fncro,
						   v_cdgo_mvmnto_orgn_crrccion,
						   v_gi_g_declaraciones.id_dclrcion_crrccion,
						   c_crtra.cdgo_mvmnto_tpo,
						   c_crtra.vgncia,
						   c_crtra.id_prdo,
						   c_crtra.cdgo_prdcdad,
						   systimestamp,
						   c_crtra.id_cncpto,
						   c_crtra.id_cncpto_csdo,
						   c_crtra.vlor_dbe,
						   c_crtra.vlor_hber,
						   'S',
						   c_crtra.gnra_intres_mra,
						   c_crtra.fcha_vncmnto,
						   c_crtra.id_impsto_acto_cncpto);  
                    exception
                         when others then
                              o_cdgo_rspsta  := 5;
                              o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible crear el movimiento financiero para la declaracion por correccion.';
                              pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                   , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                              return;
                    end;
                    ---*/
                end loop; -- FIN Cursor de Cartera Aplicada (Sin Sancion)
                  
					begin
						select  sum(a.vlor_hber) as vlor_dscnto
						into v_vlor_dscnto_sncion
						from gi_g_dclrcnes_mvmnto_fnncro a
						join gf_g_movimientos_detalle b on a.id_mvmnto_dtlle = b.id_mvmnto_dtlle
						join df_i_conceptos c           on a.id_cncpto_rlcnal = c.id_cncpto
						where a.vlor_hber > 0
						and a.id_dclrcion = v_gi_g_declaraciones.id_dclrcion
						and a.cdgo_cncpto_tpo = 'D'
						and c.sncion         = 'S'                       
						group by b.id_mvmnto_fncro
						, b.id_impsto_acto_cncpto
						, a.id_cncpto_rlcnal;
					exception
						when no_data_found then
							 o_cdgo_rspsta  := 10;
								  o_mnsje_rspsta := o_cdgo_rspsta || '. No se encontró valor descuento sanción.';
								  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
													   , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
								  
						when others then
							 o_cdgo_rspsta  := 11;
								  o_mnsje_rspsta := o_cdgo_rspsta || '. Error al consultar el valor descuento sanción';
								  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
													   , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
								  return;
					end;
            

                 --Verifica si hay Saldo a Favor por Aplicar
                -- v_vlor_sldo_fvor := v_vlor_sldo_fvor + v_vlor_dscnto_sncion;
                if( v_vlor_sldo_fvor > 0 or v_vlor_dscnto_sncion > 0 ) then
                    o_mnsje_rspsta := 'Entro if  if( v_vlor_sldo_fvor > 0 ) => '||v_vlor_sldo_fvor;
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );

                    --Json de Cartera de la Declaracion por Correccion (Sancion)
                    select	json_object
                         (	'carteras' value 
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
                                                                  , 'id_orgen' value a.id_orgen ) 
                                                          returning clob
                                                     )
                          absent on null
                          returning clob
                        ) as json
                     into v_json_crtra
                     from v_gf_g_cartera_x_concepto a
                     join df_i_conceptos b
                       on a.id_cncpto = b.id_cncpto
                    where a.cdgo_clnte        = p_cdgo_clnte
                      and a.id_impsto         = v_gi_g_declaraciones.id_impsto
                      and a.id_impsto_sbmpsto = v_gi_g_declaraciones.id_impsto_sbmpsto
                      and a.id_sjto_impsto    = v_gi_g_declaraciones.id_sjto_impsto
                      and a.id_mvmnto_fncro  in (
                                                        select c.id_mvmnto_fncro
                                                          from gi_g_dclrcnes_mvmnto_fnncro b
                                                          join gf_g_movimientos_detalle c
                                                            on b.id_mvmnto_dtlle = c.id_mvmnto_dtlle 
                                                         where b.id_dclrcion     = v_gi_g_declaraciones.id_dclrcion
                                                           and b.id_mvmnto_dtlle is not null
                                                      group by c.id_mvmnto_fncro
                                                )
                      and a.vlor_sldo_cptal > 0
                      and b.sncion          = 'S';
          o_mnsje_rspsta := 'v_json_crtra = S id_dclrcion => ' ||
                            v_json_crtra;
          pkg_sg_log.prc_rg_log(p_cdgo_clnte => p_cdgo_clnte,
                                p_id_impsto  => null,
                                p_nmbre_up   => v_nmbre_up,
                                p_nvel_log   => v_nvel,
                                p_txto_log   => o_mnsje_rspsta,
                                p_nvel_txto  => 6);
								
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
                       join df_i_conceptos b      on a.id_cncpto_rlcnal = b.id_cncpto
                      where a.vlor_hber > 0
                        and a.id_dclrcion = v_gi_g_declaraciones.id_dclrcion
                        and a.cdgo_cncpto_tpo = 'D'
                        and b.sncion         = 'S'                       
                   group by b.id_mvmnto_fncro
                          , b.id_impsto_acto_cncpto
                          , a.id_cncpto_rlcnal
                 ) a;

        --Asigna el Json al Objeto
        v_json_object := json_object_t(v_json_crtra);
        --Merge de Json de Cartera Documento y Descuentos
       -- v_json_dscnto := '{}';
        v_json_object.mergepatch( json_object_t(v_json_dscnto));
        --Json de Aplicador
        v_json := v_json_object.to_clob();
                     o_mnsje_rspsta := 'v_json_crtra = S id_dclrcion => '||v_json_crtra;
                     pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                                           
                    --Cursor de Cartera Aplicada (Sancion)
                    for c_crtra in (
                                        select a.*
                                          from table ( pkg_re_recaudos.prc_ap_recaudo_prprcnal( p_cdgo_clnte        => p_cdgo_clnte
                                                                                              , p_id_impsto         => v_gi_g_declaraciones.id_impsto
                                                                                              , p_id_impsto_sbmpsto => v_gi_g_declaraciones.id_impsto_sbmpsto
                                                                                              , p_fcha_vncmnto      => v_fcha_vncmnto
                                                                                              , p_vlor_rcdo         => v_vlor_sldo_fvor
                                                                                              , p_json_crtra        => v_json )) a
                                         where a.cdgo_mvmnto_tpo in ( 'SF' , 'PC' , 'PI' , 'IT', 'DC','DI' )
                                   ) 
                    loop
                                   
                        --Indicador de Saldo a Favor
                        o_mnsje_rspsta := 'PROPORCIONALIDAD SANCION c_crtra.vlor_sldo_fvor => '||c_crtra.vlor_sldo_fvor;
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                        
                     pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , ' c_crtra.cdgo_mvmnto_tpo: '|| c_crtra.cdgo_mvmnto_tpo , 1 );

                        /*
                           Condicional que que valida si el cursor c_crtra que contiene los conceptos de tipo sanción, genero un saldo a favor.
                           Sí contiene un codgo movimiento tipo = SF realiza el acumulado del valor de saldo a favor y retorna o_vlor_sldo_fvor
                           para que se procese en el procedimiento de aplicador de aplicaciones del paquete de recaudo.
                        */
                        if( c_crtra.cdgo_mvmnto_tpo = 'SF' ) then
                            
                            v_vlor_sldo_fvor_sn := v_vlor_sldo_fvor_sn + c_crtra.vlor_sldo_fvor;
                            --o_vlor_sldo_fvor := v_vlor_sldo_fvor_sn;
                            o_vlor_sldo_fvor := 0;
                            o_mnsje_rspsta := 'v_vlor_sldo_fvor_sn => '||v_vlor_sldo_fvor_sn;
                            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 6 );
                            continue;
                        end if;
                            
                        --Tipo de Movimiento
                        c_crtra.cdgo_mvmnto_tpo := ( case when c_crtra.cdgo_mvmnto_tpo = 'IT' then 'AD' else 'AC' end );
                        
                        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'SANCION c_crtra.cdgo_mvmnto_tpo: '||c_crtra.cdgo_mvmnto_tpo , 1 );

                        --Inserta los Movimientos Financiero
                        begin
                            insert into gf_g_movimientos_detalle
								(id_mvmnto_fncro,
								 cdgo_mvmnto_orgn,
								 id_orgen,
								 cdgo_mvmnto_tpo,
								 vgncia,
								 id_prdo,
								 cdgo_prdcdad,
								 fcha_mvmnto,
								 id_cncpto,
								 id_cncpto_csdo,
								 vlor_dbe,
								 vlor_hber,
								 actvo,
								 gnra_intres_mra,
								 fcha_vncmnto,
								 id_impsto_acto_cncpto)
							  values
								(c_crtra.id_mvmnto_fncro,
								 v_cdgo_mvmnto_orgn_crrccion,
								 v_gi_g_declaraciones.id_dclrcion_crrccion,
								 c_crtra.cdgo_mvmnto_tpo,
								 c_crtra.vgncia,
								 c_crtra.id_prdo,
								 c_crtra.cdgo_prdcdad,
								 systimestamp,
								 c_crtra.id_cncpto,
								 c_crtra.id_cncpto_csdo,
								 c_crtra.vlor_dbe,
								 c_crtra.vlor_hber,
								 'S',
								 c_crtra.gnra_intres_mra,
								 c_crtra.fcha_vncmnto,
								 c_crtra.id_impsto_acto_cncpto); 
                        exception
                             when others then
                                  o_cdgo_rspsta  := 6;
                                  o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible crear el movimiento financiero para la declaracion por correccion.';
                                  pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                                       , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );
                                  return;
                        end;
                    end loop;  
                    
                    pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'FUERA EL FOR DE SANCION', 1 );
                end if;
            end;

            --Actualiza el Consolidado de la Cartera
            begin
                pkg_gf_movimientos_financiero.prc_ac_concepto_consolidado( p_cdgo_clnte     => p_cdgo_clnte
                                                                         , p_id_sjto_impsto => v_gi_g_declaraciones.id_sjto_impsto ); 
                pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'FUERA DEL CONSOLIDADO', 1 );
            exception
                 when others then
                      o_cdgo_rspsta  := 7;
                      pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                           , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || '.' || sqlerrm ) , p_nvel_txto => 3 );
                      o_mnsje_rspsta := 'No fue posible actualizar el consolidado del sujeto impuesto.';
                      return;
            end;                 
        end if;

        --Up Para Actualizar el Estado de la Declaracion - Aplicada
        pkg_gi_declaraciones.prc_ac_declaracion_estado( p_cdgo_clnte          => p_cdgo_clnte
                                                      , p_id_dclrcion         => p_id_dclrcion
                                                      , p_cdgo_dclrcion_estdo => 'APL'
                                                      , p_fcha                => systimestamp
                                                      , p_id_usrio_aplccion   => p_id_usrio
                                                      , o_cdgo_rspsta         => o_cdgo_rspsta
                                                      , o_mnsje_rspsta        => o_mnsje_rspsta );

        pkg_sg_log.prc_rg_log( p_cdgo_clnte , null , v_nmbre_up , v_nvel , 'MARCA p_cdgo_dclrcion_estdo => APL', 1 );
        --Verifica si Hubo Error
        if( o_cdgo_rspsta <> 0 ) then
            o_cdgo_rspsta  := 8;
            o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible actualizar el estado de la declaracion, ' || o_mnsje_rspsta;
            pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                 , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 3 );
            return;
        end if;

        o_mnsje_rspsta := 'Fin del procedimiento ' || v_nmbre_up;
        pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                             , p_nvel_log => v_nvel , p_txto_log => o_mnsje_rspsta , p_nvel_txto => 1 );

        o_mnsje_rspsta := 'Declaracion aplicada con exito.';  

    exception
         when others then
              o_cdgo_rspsta  := 9;
              o_mnsje_rspsta := o_cdgo_rspsta || '. No fue posible aplicar la declaracion #[' || p_id_dclrcion || '], intentelo mas tarde.';
              pkg_sg_log.prc_rg_log( p_cdgo_clnte => p_cdgo_clnte , p_id_impsto => null , p_nmbre_up => v_nmbre_up 
                                   , p_nvel_log => v_nvel , p_txto_log => ( o_mnsje_rspsta || ' Error: ' || sqlerrm ) , p_nvel_txto => 3 );  
    end prc_ap_declaracion;
