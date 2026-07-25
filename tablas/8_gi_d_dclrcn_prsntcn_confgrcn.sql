create sequence sq_gi_d_dclrcn_prsntcn_confgrcn ;

create table gi_d_dclrcn_prsntcn_confgrcn 
	(	
	id_dclrcn_prsntcn_confgrcn 	number 		default sq_gi_d_dclrcn_prsntcn_confgrcn.nextval 
											constraint gi_d_dcl_prs_con_id_dcl_prs_cnf_pk primary key
											constraint gi_d_dcl_prs_con_id_dcl_prs_cnf_nn not null, 
	cdgo_clnte 					number 		constraint gi_d_dcl_prs_con_cdgo_clnte_fk references df_s_clientes (cdgo_clnte)
											constraint gi_d_dcl_prs_con_cdgo_clnte_nn not null, 
	ind_prsntcion_dclrcion		varchar2(1) default 'R' 
											constraint gi_d_dcl_prs_con_ind_prs_dcl_ck check (ind_prsntcion_dclrcion in ('A','R'))
											constraint gi_d_dcl_prs_con_ind_prs_dcl_nn not null, 
	id_usrio_lqda 				number		constraint gi_d_dcl_prs_con_id_usr_lqd_fk references sg_g_usuarios (id_usrio)	
) ;

comment on column gi_d_dclrcn_prsntcn_confgrcn.ind_prsntcion_dclrcion is 
'A: la declaracion quedara presentada en el momento que se autorice, generando la cartera respectiva para la declaracion.
R: la declaracion quedara presentada en el momento que se registre el recaudo, generando la cartera respectiva para la declaracion.';

/

insert into gi_d_dclrcn_prsntcn_confgrcn (cdgo_clnte , ind_prsntcion_dclrcion , id_usrio_lqda) 
								   values(:CODIGO_CLIENTE, 'A' , :id_usrio_lqda); commit;
