--1.
Insert into GI_D_DECLARACIONES_ESTADO (CDGO_DCLRCION_ESTDO,CDGO_TPO_PRSNTCION,DSCRPCION_DCLRCION_ESTDO) values ('INE','O','INEFICAZ');

--2.
alter table gi_d_declaraciones_tipo
add actvo_infcaz		    varchar2(3)     constraint gi_d_d_t_l_i_actvo_infcaz_ck 	check (actvo_infcaz in ('S','N'))
add	vlor_mnmo               number
add cdgo_indcdor_tpo_mnmo   varchar2(5)     constraint gi_d_d_t_l_i_cd_in_tp_mnm_fk 	references df_s_indicadores_tipo (cdgo_indcdor_tpo)
add undad_drcion_mnmo       varchar2(3)     constraint gi_d_d_t_l_i_und_drcn_mnm_ck 	check (undad_drcion_mnmo in ('MN','HR','DI','SM','MS'))
add drcion_mnmo             number
add dia_tpo_mnmo            varchar2(1) 	constraint gi_d_d_t_l_i_dia_tp_mnm_ck		check (dia_tpo_mnmo in ('H','C'))
add	vlor_mxmo               number
add cdgo_indcdor_tpo_mxmo   varchar2(5)     constraint gi_d_d_t_l_i_cd_in_tp_mxm_fk 	references df_s_indicadores_tipo (cdgo_indcdor_tpo)
add undad_drcion_mxmo       varchar2(3)     constraint gi_d_d_t_l_i_und_drcn_mxm_ck 	check (undad_drcion_mxmo in ('MN','HR','DI','SM','MS'))
add drcion_mxmo             number
add dia_tpo_mxmo            varchar2(1) 	constraint gi_d_d_t_l_i_dia_tp_mxm_ck     	check (dia_tpo_mxmo in ('H','C'))
;

--3.
comment on column gi_d_declaraciones_tipo.actvo_infcaz is 'Indicador que valida si el Tipo de Declaración aplica para cambio de estad INEFICAZ.';

comment on column gi_d_declaraciones_tipo.vlor_mnmo is 'Valor para comparar si es menor al total a pagar.';
comment on column gi_d_declaraciones_tipo.cdgo_indcdor_tpo_mnmo is 'Tipo indicador del valor a comparar si es menor al total a pagar.';
comment on column gi_d_declaraciones_tipo.undad_drcion_mnmo is 'Unidad de tiempo para el vencimiento de la declaración cuando el total a pagar es menor al Valor Mínimo.';
comment on column gi_d_declaraciones_tipo.drcion_mnmo is 'Tiempo para el vencimiento de la declaración cuando el total a pagar es menor al Valor Mínimo.';
comment on column gi_d_declaraciones_tipo.dia_tpo_mnmo is 'Tipo de dia para el vencimiento de la declaración cuando el total a pagar es menor al Valor Mínimo.';

comment on column gi_d_declaraciones_tipo.vlor_mxmo is 'Valor para comparar si es mayor o igual al total a pagar.';
comment on column gi_d_declaraciones_tipo.cdgo_indcdor_tpo_mxmo is 'Tipo indicador del valor a comparar si es mayor o igual al total a pagar.';
comment on column gi_d_declaraciones_tipo.undad_drcion_mxmo is 'Unidad de tiempo para el vencimiento de la declaración cuando el total a pagar es mayor o igual al Valor Máximo.';
comment on column gi_d_declaraciones_tipo.drcion_mxmo is 'Tiempo para el vencimiento de la declaración cuando el total a pagar es mayor o igual al Valor Máximo.';
comment on column gi_d_declaraciones_tipo.dia_tpo_mxmo is 'Tipo de dia para el vencimiento de la declaración cuando el total a pagar es mayor o igual al Valor Máximo.';

