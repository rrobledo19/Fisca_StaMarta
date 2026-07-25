	/********************** Procedimiento para retornar el valor minimo de la sancion  ***********************************************************************************************************/                                    
    
	procedure prc_cl_valor(	    		p_cdgo_sncion_tpo				in	gi_d_sanciones.cdgo_sncion_tpo%type,
										p_vgncia 				        in	gi_d_sanciones.vgncia%type,
										p_id_prdo                       in	gi_d_sanciones.id_prdo%type,
										p_cdgo_nmbre_vlor 				in  gi_d_sanciones_calculo_valor.cdgo_nmbre_vlor%type, --'SNCMIN';  (parametro para recivir que valor se va a calcular)
										o_vlor_clclo					out	number,--- devulve el valor de lo calculado
										o_cdgo_rspsta					out	number,
										o_mnsje_rspsta					out	varchar2) ;
	
	/********************** Procedimiento para retornar el valor minimo de la sancion  ***********************************************************************************************************/ 

    procedure prc_cl_valor				(p_cdgo_sncion_tpo				in	gi_d_sanciones.cdgo_sncion_tpo%type,
										p_vgncia 				        in	gi_d_sanciones.vgncia%type,
										p_id_prdo                       in	gi_d_sanciones.id_prdo%type,
									--	p_undad_vlor_sncion_mnmo		in	gi_d_sanciones.undad_vlor_sncion_mnmo%type, -- este campo no se necesitaria se rescata de la misma select
										p_cdgo_nmbre_vlor 				in gi_d_sanciones_calculo_valor.cdgo_nmbre_vlor%type, --'SNCMIN';  (parametro para recivir que valor se va a calcular)
									--	o_vlor_sncion_mnmo				out	gi_d_sanciones.undad_vlor_sncion_mnmo%type,
										o_vlor_clclo					out	number,--- devulve el valor de lo calculado
										o_cdgo_rspsta					out	number,
										o_mnsje_rspsta					out	varchar2) as
        v_vlor                  number;
		v_vlor_sncion_mnmo		number;
		v_id_indcdor_ecnmco		number;
		v_vlor_ind_economico	number;
        v_cdgo_indcdor_tpo      varchar2(5);
        v_indcdor_ecnmco_actual varchar2(1);
        v_undad_vlor            varchar2(50);
	begin
		o_cdgo_rspsta := 0;
		begin
		-- se consulta el indicador economico y el valor minimo de la sancion basado en ese indicador economico parametrizados para esa vigencia-periodo
		/*	select	id_indcdor_ecnmco,
					vlor_sncion_mnmo
			into	v_id_indcdor_ecnmco,
					v_vlor_sncion_mnmo
			from	gi_d_sanciones
			where	cdgo_sncion_tpo	=	p_cdgo_sncion_tpo
			and		vgncia 			=	p_vgncia
			and		id_prdo			=	p_id_prdo;
			*/

			select	b.cdgo_indcdor_tpo,
					b.vlor,
					b.undad_vlor,
                    b.indcdor_ecnmco_actual
			into	v_cdgo_indcdor_tpo,
					v_vlor,
					v_undad_vlor,
                    v_indcdor_ecnmco_actual
			from	gi_d_sanciones a
            join    gi_d_sanciones_calculo_valor b on a.id_sncion = b.id_sncion
			where	a.cdgo_sncion_tpo	= p_cdgo_sncion_tpo --	'EXT' --
			and		a.vgncia 			= p_vgncia	--2019
			and		a.id_prdo			= p_id_prdo --	149;
			and     b.cdgo_nmbre_vlor   = p_cdgo_nmbre_vlor; --'SNCMIN';  (parametro para recibir que valor se va a calcular)


		exception
			when others then
				o_cdgo_rspsta := 1;
				return;
		end;



		-- si la unidad de valor de sancion minimo es fijo el valor de la sancion minima es el v_vlor_sncion_mnmo
		if(v_undad_vlor = 'Fijo') then
			--o_vlor_sncion_mnmo := v_vlor_sncion_mnmo;
			o_vlor_clclo := v_vlor;
		-- si la unidad de valor de sancion minimo es un indicador economico se debe calcular el valor de la sancion minima basado en el valor del indicador economico y el v_vlor_sncion_mnmo v_vlor_sncion_mnmo
		elsif( v_undad_vlor = 'Indicador') then
			begin
			-- seleccion del valor del indicador economico para calcular el valor minimo de sancion
				select	vlor 
				into	v_vlor_ind_economico
				from	df_s_indicadores_economico
				where	cdgo_indcdor_tpo = v_cdgo_indcdor_tpo
                and case    
                        when  v_indcdor_ecnmco_actual = 'S' AND sysdate between fcha_dsde and fcha_hsta then 
                            1                                 
                        when  v_indcdor_ecnmco_actual = 'N' and to_char(sysdate,'dd/mm/')||p_vgncia between fcha_dsde and fcha_hsta  then 
                            1
                        else  0
                        end = 1 ;
			exception
				when others then
					o_cdgo_rspsta := 2;
					return;
			end;
			--calculo del valor de la sancion minima basado en un indicaro economico
			--o_vlor_sncion_mnmo := v_vlor_ind_economico * v_vlor_sncion_mnmo;
			o_vlor_clclo := v_vlor * v_vlor_ind_economico;
		end if;
	end prc_cl_valor;
 