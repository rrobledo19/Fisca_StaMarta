/*
        Función que calcula la fecha limite de presentación  
        para las declaraciones de delineación urbana
    */
    function fnc_ca_fecha_limite 	(	p_cdgo_clnte                    in  number,
                                        p_id_dclrcion_vgncia_frmlrio	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2 default null,
										--p_fcha_prsntcion 				in	varchar2,
                                        p_fcha_expdcion 				in	varchar2 default null,
										p_id_sjto_tpo					in 	number default null
                                        )
    return timestamp ;
 
 /*
        Función que calcula la fecha limite de presentación  
        para las declaraciones de delineación urbana
	
  */
   function fnc_ca_fecha_limite 	(	p_cdgo_clnte                    in  number,
                                        p_id_dclrcion_vgncia_frmlrio	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2 default null,
										--p_fcha_prsntcion 				in	varchar2,
                                        p_fcha_expdcion 				in	varchar2 default null,
										p_id_sjto_tpo					in 	number default null) return timestamp as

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
                
                   v_fcha_lmte_dclrcion := pk_util_calendario.fnc_cl_fecha_final(p_cdgo_clnte    => p_cdgo_clnte, --consultar codigo cliente
                                                             p_fecha_inicial => p_fcha_expdcion,
                                                             p_undad_drcion  => v_undad_drcion,
                                                             p_drcion        => v_drcion,
                                                             p_dia_tpo       => v_dia_tpo);
            else
                    v_fcha_lmte_dclrcion := trunc(sysdate);
            end if;
        
        return v_fcha_lmte_dclrcion;
        
    exception
        when others then
			return sysdate;
	end fnc_ca_fecha_limite;
 