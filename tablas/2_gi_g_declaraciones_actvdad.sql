create sequence sq_gi_g_declaraciones_actvdad;

create table gi_g_declaraciones_actvdad (
  id_dclrcion_actvdad 			number 		constraint gi_g_dcl_act_id_dclr_actv_pk 	primary key
											constraint gi_g_dcl_act_id_dclr_actv_nn 	not null, 
  id_dclrcion 					number		constraint gi_g_dcl_act_id_dclrcion_fk		references gi_g_declaraciones_v2(id_dclrcion)
											constraint gi_g_dcl_act_id_dclrcion_nn		not null, 
  id_dclrcns_esqma_trfa 		number, 
  trfa 							number		default 0,  
  vlor_igrsos_grvdos 			number		default 0
											constraint gi_g_dcl_act_vlr_igrs_grvds_nn	not null,
  vlor_ipsto 					number		default 0
											constraint gi_g_dcl_act_vlor_ipsto_nn		not null,
  fla 							number		constraint GI_G_DCL_ACT_FLA_NN				not null,
  dscrpcion 					varchar2(300),
  idntfccion_cntrtta 			varchar2(50),
  nmbre_cntrtta 				varchar2(50),
  fcha_incio 					varchar2(20),
  fcha_fnal				 		varchar2(20),
  idntfccion_cntrtta 			varchar2(50),
  nmbre_cntrtta 				varchar2(50)
);
COMMENT ON COLUMN GI_G_DECLARACIONES_ACTVDAD.fcha_incio IS 'Indica la fecha de inicio del contrato cuando la declaración presentado es de tipo ESTAMPILLA asociada al impuesto de RENTAS.';
COMMENT ON COLUMN GI_G_DECLARACIONES_ACTVDAD.fcha_fnal IS 'Indica la fecha de vencimiento del contrato cuando la declaración presentado es de tipo ESTAMPILLA asociada al impuesto de RENTAS.';
COMMENT ON COLUMN GI_G_DECLARACIONES_ACTVDAD.idntfccion_cntrtta IS 'Indica la indentificación del contratista cuando la declaración presentado es de tipo ESTAMPILLA asociada al impuesto de RENTAS.';
COMMENT ON COLUMN GI_G_DECLARACIONES_ACTVDAD.nmbre_cntrtta IS 'Indica el nombre del contratista cuando la declaración presentado es de tipo ESTAMPILLA asociada al impuesto de RENTAS.';

/

create or replace trigger gi_g_declaraciones_actvdad_iu
for insert or update on gi_g_declaraciones_actvdad 
compound trigger
					
	d number;

	before each row is
	begin
		if inserting then
			if :new.id_dclrcion_actvdad is null then

				d := sq_gi_g_declaraciones_actvdad.nextval;
				:new.id_dclrcion_actvdad := d;

			end if;
		end if;
	end before each row;

end;
/


create or replace view v_gi_g_declaraciones_actvdad as
select
  a.id_dclrcion_actvdad,
  a.id_dclrcion,
  a.id_dclrcns_esqma_trfa,
  b.cdgo_dclrcns_esqma_trfa,
  b.dscrpcion,
  a.trfa,
  a.vlor_igrsos_grvdos,
  a.vlor_ipsto
from gi_g_declaraciones_actvdad a
join gi_d_dclrcns_esqma_trfa b on b.id_dclrcns_esqma_trfa = a.id_dclrcns_esqma_trfa;
/