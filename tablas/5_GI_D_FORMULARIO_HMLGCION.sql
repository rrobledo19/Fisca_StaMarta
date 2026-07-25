create sequence sq_gi_d_formulario_hmlgcion; 

create table gi_d_formulario_hmlgcion(	
    id_frmlrio_hmlgcion 		number 			constraint gi_d_frmlrio_hg_id_frmio_hg_pk primary key
												constraint gi_d_frmlrio_hg_id_frmio_hg_nn not null ,
												
	id_frmlrio					number 			constraint gi_d_frmlrio_hg_id_frmlrio_fk references gi_d_formularios(id_frmlrio)  
												constraint gi_d_frmlrio_hg_id_frmlrio_nn not null ,
												
	id_page						number 			constraint gi_d_frmlrio_hg_id_page_nn not null ,
	
	dscrpcion 					varchar2(4000) 	constraint gi_d_frmlrio_hg_dscrpcion_nn not null,
	
	indcdor_actvo 				varchar2(1) 	constraint gi_d_frmlrio_hg_inddr_actv_nn not null,
	
	constraint gi_d_frmlrio_hg_i_fr_o_d_un unique (id_frmlrio,id_page) 
   );
   
create or replace trigger gi_d_formulario_hmlgcion_iu
    for insert or update on gi_d_formulario_hmlgcion 
        compound trigger
                            
        d number;
    
        before each row is
        begin
            if inserting then
                if :new.id_frmlrio_hmlgcion is null then
    
                    d := sq_gi_d_formulario_hmlgcion.nextval;
                    :new.id_frmlrio_hmlgcion := d;
    
                end if;
            end if;
	end before each row;

end;
/