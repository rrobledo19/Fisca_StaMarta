	/********************** Procedimiento para retornar si la fecha de presentacion de la declaracion sobrepaso la fecha limite de presentacion y el numero de meses que se sobrepso  ******************************************************************************************************************/ 
	procedure prc_vl_fecha_limite 	(	p_id_dclrcion_vgncia_frmlrio	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2,
										p_fcha_prsntcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type,
                                        p_fcha_expdcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_incial%type default null, --PARAMETRO PARA CALCULAR LA FECHA LIMITE DE DELINEACION
										p_id_sjto_tpo					in 	number default null,
										o_sobrepaso_fecha_limite		out	varchar2,
										o_numero_meses_x_sancion		out	number,
										o_cdgo_rspsta					out	number,
										o_mnsje_rspsta					out	varchar2);
	

	
	/********************** Procedimiento para retornar si la fecha de presentacion de la declaracion sobrepaso la fecha limite de presentacion y el numero de meses que se sobrepso  ******************************************************************************************************************/
	procedure prc_vl_fecha_limite 	(	p_id_dclrcion_vgncia_frmlrio	in	gi_d_dclrcnes_vgncias_frmlr.id_dclrcion_vgncia_frmlrio%type,
										p_idntfccion					in	varchar2,
										p_fcha_prsntcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type,
                                        p_fcha_expdcion 				in	gi_d_dclrcnes_fcha_prsntcn.fcha_incial%type default null,--PARAMETRO PARA CALCULAR LA FECHA LIMITE DE DELINEACION
										p_id_sjto_tpo					in 	number default null,
										o_sobrepaso_fecha_limite		out	varchar2,
										o_numero_meses_x_sancion		out	number,
										o_cdgo_rspsta					out	number,
										o_mnsje_rspsta					out	varchar2) as

		v_fcha_lmte_dclrcion	gi_d_dclrcnes_fcha_prsntcn.fcha_fnal%type;
		v_numero_meses_sancion	number;
        v_indcdor_dlneacion     varchar2(1);
        /*Variables para calcular la fecha limete de presentación de declaración delineación*/
        v_undad_drcion varchar2(10);
        v_dia_tpo      varchar2(10);
        v_drcion       number;
        v_cdgo_clnte    number;
	begin
		o_cdgo_rspsta := 0;
        
        --Calcula sí es delineación urbana 
        begin
        select  b.cdgo_clnte,
                a.indcdor_dlneacion,
                a.undad_drcion, 
                a.drcion,
                a.dia_tpo
        into    v_cdgo_clnte,
                v_indcdor_dlneacion,
                v_undad_drcion, 
                v_drcion, 
                v_dia_tpo
        from gi_d_dclrcnes_vgncias_frmlr a 
        join  gi_d_dclrcnes_tpos_vgncias c on a.id_dclrcion_tpo_vgncia = c.id_dclrcion_tpo_vgncia 
        join  gi_d_declaraciones_tipo b on c.id_dclrcn_tpo = b.id_dclrcn_tpo    
        where a.id_dclrcion_vgncia_frmlrio = p_id_dclrcion_vgncia_frmlrio;
        exception 
            when no_data_found then 
                null;
            when others then
            o_cdgo_rspsta := 2;
            o_mnsje_rspsta := 'Error al calcular el indicador delineación urbana.';
        end;
		--Se calcula la fecha limite de presentacion de la declaracion
        if v_indcdor_dlneacion = 'S' then
            begin
               v_fcha_lmte_dclrcion := pk_util_calendario.fnc_cl_fecha_final(p_cdgo_clnte    => v_cdgo_clnte, --consultar codigo cliente
                                                         p_fecha_inicial => nvl(p_fcha_expdcion, p_fcha_prsntcion),
                                                         p_undad_drcion  => v_undad_drcion,
                                                         p_drcion        => v_drcion,
                                                         p_dia_tpo       => v_dia_tpo);
            end;
        else 
             begin
                --INSERT INTO MUERTO (V_001, D_001) VALUES ('Entró al ELSE', SYSDATE); COMMIT;
                --INSERT INTO MUERTO (V_001, D_001) VALUES ('p_id_dclrcion_vgncia_frmlrio: ' || p_id_dclrcion_vgncia_frmlrio, SYSDATE); COMMIT;
                --INSERT INTO MUERTO (V_001, D_001) VALUES ('p_id_sjto_tpo: ' || p_id_sjto_tpo, SYSDATE); COMMIT;
                --INSERT INTO MUERTO (V_001, D_001) VALUES ('p_idntfccion: ' || p_idntfccion, SYSDATE); COMMIT;
                v_fcha_lmte_dclrcion := pkg_gi_declaraciones.fnc_co_fcha_lmte_dclrcion(p_id_dclrcion_vgncia_frmlrio	=>  p_id_dclrcion_vgncia_frmlrio,
                                                                                       p_id_sjto_tpo				=>	p_id_sjto_tpo,	
                                                                                       p_idntfccion					=>  p_idntfccion);
                --INSERT INTO MUERTO (V_001, D_001) VALUES ('v_fcha_lmte_dclrcion: ' || v_fcha_lmte_dclrcion, SYSDATE); COMMIT;
            end;
        end if;
        
        --INSERT INTO MUERTO (V_001, D_001) VALUES ('p_fcha_prsntcion: ' || p_fcha_prsntcion, SYSDATE); COMMIT;
        --INSERT INTO MUERTO (V_001, D_001) VALUES ('v_fcha_lmte_dclrcion: ' || v_fcha_lmte_dclrcion, SYSDATE); COMMIT;
        
        if ( p_fcha_prsntcion > v_fcha_lmte_dclrcion ) then
		--calcular meses_fraccion
			o_numero_meses_x_sancion	:= ceil(months_between(p_fcha_prsntcion, v_fcha_lmte_dclrcion));
			o_sobrepaso_fecha_limite	:= 'S';
		else 
			o_numero_meses_x_sancion	:= 0;
			o_sobrepaso_fecha_limite	:= 'N';
		end if;
    exception
        when others then
			o_cdgo_rspsta := 1;
	end prc_vl_fecha_limite;
    