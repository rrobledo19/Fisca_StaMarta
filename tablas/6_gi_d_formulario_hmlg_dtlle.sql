create sequence sq_gi_d_formulario_hmlg_dtlle; 


create table gi_d_formulario_hmlg_dtlle   (	
    id_frmlrio_hmlgcion_dtlle 		number 			constraint gi_d_frmlrio_hg_dt_id_f_h_d_pk primary key
													constraint gi_d_frmlrio_hg_dt_id_f_h_d_nn not null ,
	id_frmlrio_hmlgcion 			number			constraint gi_d_frmlrio_hg_dt_id_fr_hg_fk references gi_d_formulario_hmlgcion(id_frmlrio_hmlgcion)
													constraint gi_d_frmlrio_hg_dt_id_fr_hg_nn not null ,
															
	id_frmlrio_rgion_orgn 			number 			constraint gi_d_frmlrio_hg_dt_id_f_r_o_nn not null ,
	dscrpcion_rgion_orgn 			varchar2(4000),
	id_frmlrio_rgion_atrbto_orgn 	number  		constraint  gi_d_frmlrio_hg_dt_id_f_r_a_o_nn not null ,
	dscrpcion_atrbto_orgn 			varchar2(4000),
	id_frmlrio_rgion_pgna 		number,
	dscrpcion_rgion_pgna 			varchar2(4000),
	id_frmlrio_rgion_atrbto_pgna 	number,
	dscrpcion_atrbto_pgna 			varchar2(4000),
	fla 							number 			constraint  gi_d_frmlrio_hg_dt_fla_nn not null ,
	orden 							number,
	vlor 							clob,
	vlor_dsplay 					clob,
	constraint gi_d_frmlrio_hg_dt_ih_dr_ia_un unique (id_frmlrio_hmlgcion, id_frmlrio_rgion_orgn,id_frmlrio_rgion_atrbto_orgn,id_frmlrio_rgion_pgna,id_frmlrio_rgion_atrbto_pgna)
   );
   
   
  /
 create or replace trigger  gi_d_formulario_hmlg_dtlle_iu
	for insert or update on gi_d_formulario_hmlg_dtlle
	compound trigger
	d number;
    v_dscrpcion_rgion varchar2(1000);
    v_dscrpcion_atrbto varchar2(1000);

	before each row is
	begin
        begin
            select a.dscrpcion into v_dscrpcion_rgion
              from gi_d_formularios_region a
             where a.id_frmlrio_rgion = :new.id_frmlrio_rgion_orgn; 
        exception
            when others then
                 v_dscrpcion_rgion  := null;
        end;
        if v_dscrpcion_rgion is not null then
           begin
                select a.dscrpcion into v_dscrpcion_atrbto
                  from gi_d_frmlrios_rgion_atrbto a
                 where a.id_frmlrio_rgion = :new.id_frmlrio_rgion_orgn
                   and a.id_frmlrio_rgion_atrbto = :new.id_frmlrio_rgion_atrbto_orgn; 
            exception
                when others then
                     v_dscrpcion_atrbto  := null;
            end;  
        end if;
		if inserting then
			if :new.id_frmlrio_hmlgcion_dtlle is null then
				d := sq_gi_d_formulario_hmlg_dtlle.nextval();
				:new.id_frmlrio_hmlgcion_dtlle := d;
                :new.dscrpcion_rgion_orgn   := v_dscrpcion_rgion;
                :new.dscrpcion_atrbto_orgn  := v_dscrpcion_atrbto;
			end if;
        elsif updating then  
            :new.dscrpcion_rgion_orgn   := v_dscrpcion_rgion;
            :new.dscrpcion_atrbto_orgn  := v_dscrpcion_atrbto;
		end if;
	end before each row;
end;
/