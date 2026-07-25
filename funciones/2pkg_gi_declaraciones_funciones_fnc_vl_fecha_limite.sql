 /*
        Función que valida si la fecha de presentación es extemporanea 
        para las declaraciones de delineación urbana
    */
   function fnc_vl_fecha_limite 	(	p_cdgo_clnte                    in  number,
                                        p_id_dclrcion_vgncia_frmlrio	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2,
										p_fcha_prsntcion 				in	varchar2,
                                        p_fcha_expdcion 				in	varchar2 default null,
										p_id_sjto_tpo					in 	number default null
                                        )
    return varchar2 ;

	
 /*
        Función que valida si la fecha de presentación es extemporanea 
        para las declaraciones de delineación urbana
    */
   function fnc_vl_fecha_limite 	(	p_cdgo_clnte                    in  number,
                                        p_id_dclrcion_vgncia_frmlrio	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2,
										p_fcha_prsntcion 				in	varchar2,
                                        p_fcha_expdcion 				in	varchar2 default null,
										p_id_sjto_tpo					in 	number default null) return varchar2 as

		v_fcha_lmte_dclrcion	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type;
		v_numero_meses_sancion	number;
        v_indcdor_dlneacion     varchar2(1);
        /*Variables para calcular la fecha limete de presentación de declaración delineación*/
        v_undad_drcion varchar2(10);
        v_dia_tpo      varchar2(10);
        v_drcion       number;
	begin
		
        
        --Calcula sí es delineación urbana 
        begin
        select  a.indcdor_dlneacion,
                a.undad_drcion, 
                a.drcion,
                a.dia_tpo
        into    v_indcdor_dlneacion,
                v_undad_drcion, 
                v_drcion, 
                v_dia_tpo
        from gi_d_dclrcnes_vgncias_frmlr a 
        where a.id_dclrcion_vgncia_frmlrio = p_id_dclrcion_vgncia_frmlrio;
        exception 
            when no_data_found then 
                null;
            when others then
                return 'N';
        end;
		--Se calcula la fecha limite de presentacion de la declaracion
        if v_indcdor_dlneacion = 'S' then
            begin
               v_fcha_lmte_dclrcion := pk_util_calendario.fnc_cl_fecha_final(p_cdgo_clnte    => p_cdgo_clnte, --consultar codigo cliente
                                                                             p_fecha_inicial => p_fcha_expdcion,
                                                                             p_undad_drcion  => v_undad_drcion,
                                                                             p_drcion        => v_drcion,
                                                                             p_dia_tpo       => v_dia_tpo);
            end;
        else 
             begin
                v_fcha_lmte_dclrcion := pkg_gi_declaraciones.fnc_co_fcha_lmte_dclrcion(p_id_dclrcion_vgncia_frmlrio	=>  p_id_dclrcion_vgncia_frmlrio,
                                                                                       p_id_sjto_tpo				=>	p_id_sjto_tpo,	
                                                                                       p_idntfccion					=>  p_idntfccion);
            end;
        end if;
        

        if ( p_fcha_prsntcion > v_fcha_lmte_dclrcion ) then
			return 'S';
		else 
			return 'N';
		end if;
    exception
        when others then
			return 'N';
	end fnc_vl_fecha_limite;
