--1
alter table	gi_g_declaraciones add fcha_autrzcion timestamp;
alter table	gi_g_declaraciones add CDGO_ORGN_TPO number DEFAULT 1;

//

--2
alter table gi_d_dclrcnes_vgncias_frmlr
add alias varchar2(200);
COMMENT ON COLUMN gi_d_dclrcnes_vgncias_frmlr.alias IS 'Alias de la pagina asociada a cada formulario de declaración';

alter table gi_d_dclrcnes_vgncias_frmlr 
add ind_aplca_dclrcion  varchar2(1) default 'R'
constraint gi_d_dcl_vgn_frm_ind_pl_dcl_ck check (ind_aplca_dclrcion in ('A','R'));

alter table gi_d_dclrcnes_vgncias_frmlr 
add indcdor_dlneacion varchar2(1) default 'N';
COMMENT ON COLUMN gi_d_dclrcnes_vgncias_frmlr.indcdor_dlneacion IS 'Indica sí el formulario asociado pertence al impuesto delineación urbana. Ejemplo: Sí => para indicar que pertenece a Delineación, No => Para indicar que no pertenece a Delineación';

alter table GI_D_DCLRCNES_VGNCIAS_FRMLR 
add UNDAD_DRCION varchar2(3) 
constraint  GI_D_DCL_VG_FR_UNDAD_DRCION_CK check (UNDAD_DRCION in ('MN','HR','DI','SM','MS')) ;
comment on column GI_D_DCLRCNES_VGNCIAS_FRMLR.UNDAD_DRCION is 'Indica el tipo de unidad de duración ejemplo: MN => MINUTOS, HR=> HORAS, DI => DÍAS, SM => SEMANAS, MS => MESES';

alter table gi_d_dclrcnes_vgncias_frmlr 
add drcion number(4,0) default 0;
comment on column gi_d_dclrcnes_vgncias_frmlr.drcion is 'Indica el número de duración.';

alter table gi_d_dclrcnes_vgncias_frmlr 
add  dia_tpo varchar2(1) 
constraint gi_d_dcl_vg_fr_dia_tpo_ck check (dia_tpo in ('H','C'));
COMMENT ON COLUMN gi_d_dclrcnes_vgncias_frmlr.dia_tpo IS 'Indica el tipo de día. Ejemplo H => días Habiles, C => días Calendario';

alter table gi_d_dclrcnes_vgncias_frmlr
add cdgo_tpo_autrzcion varchar2(5)
constraint gi_d_dcl_vg_fr_cdgo_tp_aut_fk references gi_d_dclrcn_vgnc_frmlr_aut_tpo(cdgo_tpo_autrzcion);
comment on column gi_d_dclrcnes_vgncias_frmlr.cdgo_tpo_autrzcion is 'Código del tipo de autorización que se llevará a cabo al Registrar una Declaración.';

alter table gi_d_dclrcnes_vgncias_frmlr
add    indcdor_adjntos varchar2(1) 
default 'N';
comment on column gi_d_dclrcnes_vgncias_frmlr.indcdor_adjntos is 'Indicador para el cargue de adjuntos en la declaración.';

//

--3
alter table gi_d_sanciones_calculo_valor
add 	sncion_prdtrmnda 		varchar2(1) 	default 'N' 
												--constraint gi_g_sn_clc_vlr_sncn_prdtr_nn not null
												constraint gi_g_sn_clc_vlr_sncn_prdtr_ck check (sncion_prdtrmnda in ('S','N'))
add 	indcdor_ecnmco_actual 	varchar2(1) 	default 'N' 
												--constraint gi_g_sn_clc_vlr_ind_emc_atl_nn not null
												constraint gi_g_sn_clc_vlr_ind_emc_atl_ck check (indcdor_ecnmco_actual in ('S','N')) 
add		cdgo_indcdor_tpo 		varchar2(6)		constraint gi_g_sn_clc_vlr_cdg_ind_tpo_fk references df_s_indicadores_tipo(cdgo_indcdor_tpo);

//

--4
create table gi_d_dclrcn_vgnc_frmlr_aut_tpo    (
  cdgo_tpo_autrzcion        varchar2(5)                 constraint gi_d_dcvgfr_autp_cdg_tp_aut_pk   primary key
                                                        constraint gi_d_dcvgfr_autp_cdg_tp_aut_nn	not null,
  dscrpcion                 varchar2(100)            	constraint gi_d_dcvgfr_autp_dscrpcion_nn    not null,
  actvo                     varchar2(1)              	default 'S'
                                                        constraint gi_d_dcvgfr_autp_actvo_nn        not null
                                                        constraint gi_d_dcvgfr_autp_actvo_ck        check (actvo in ('S', 'N'))
);

comment on column gi_d_dclrcn_vgnc_frmlr_aut_tpo.cdgo_tpo_autrzcion is 'Código del tipo de autorización que se llevará a cabo al Registrar una Declaración.';
comment on column gi_d_dclrcn_vgnc_frmlr_aut_tpo.dscrpcion is 'Descripción del tipo de autorización.';
comment on column gi_d_dclrcn_vgnc_frmlr_aut_tpo.actvo is 'Estado del tipo de autorización. (S: Sí, N: No)';

insert into gi_d_dclrcn_vgnc_frmlr_aut_tpo (cdgo_tpo_autrzcion,dscrpcion,actvo) values ('AUTC','Autorizar mediante Correo.','S');
insert into gi_d_dclrcn_vgnc_frmlr_aut_tpo (cdgo_tpo_autrzcion,dscrpcion,actvo) values ('AUTI','Autorizar e Imprimir.','S');
insert into gi_d_dclrcn_vgnc_frmlr_aut_tpo (cdgo_tpo_autrzcion,dscrpcion,actvo) values ('AUTF','Autorizar con FIRMAPP.','S');

//

--5
create table si_d_slctd_asociado_impuesto (
  id_impsto     number		constraint si_d_slct_ascd_imp_id_impst_pk	primary key
                            constraint si_d_slct_ascd_imp_id_impst_nn   not null,
   actvo        varchar2(1) constraint si_d_slct_ascd_imp_actvo_nn      not null
                            constraint si_d_slct_ascd_imp_actvo_ck      check (actvo in ('S', 'N'))
);
comment on table  si_d_slctd_asociado_impuesto is 'Entidad almacena  si un impuesto estara activo para las solicitudes de asociacion';

//

--6
CREATE TABLE WS_D_TIPO_FIRMA (	
	CDGO_TPO_FRMA 	VARCHAR2(5) 	CONSTRAINT WS_D_TIPO_FIRMA_CDGO_TPO_FRMA_PK PRIMARY KEY
									CONSTRAINT WS_D_TIPO_FIRMA_CDGO_TPO_FRMA_NN NOT NULL, 
	DSCRPCION 		VARCHAR2(100) 	CONSTRAINT WS_D_TIPO_FIRMA_DSCRPION_NN NOT NULL
);

Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('RS','FRMA_RSPNSBLE_SPLNTE');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('LS','FRMA_RPRSNTNTE_LGAL_SPLNTE');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('RFS','FRMA_RVSR_FSCL_SPLNTE');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('COS','FRMA_CNTDR_SPLNTE');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('R','FRMA_RSPNSBLE');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('P','FRMA_PRPTRO');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('L','FRMA_RPRSNTNTE_LGAL');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('RF','FRMA_RVSR_FSCL');
Insert into WS_D_TIPO_FIRMA (CDGO_TPO_FRMA,DSCRPCION) values ('CO','FRMA_CNTDR');

//

--NOTA: SI AL MOMENTO DE APLICAR EL RECAUDO PRESENTA ERROR EN LA TABLA  gf_g_movimientos_detalle VALIDAR QUE TENGA EL TRIGGER 
create or replace  trigger GF_G_MOVIMIENTOS_DETALLE_IU 
for insert or update on gf_g_movimientos_detalle
compound trigger
d number;

    before each row is
    begin
        if inserting then
            if :new.id_mvmnto_dtlle is null then
                :new.id_mvmnto_dtlle := sq_gf_g_movimientos_detalle.nextval;
            end if;
        end if;
    end before each row;
end;