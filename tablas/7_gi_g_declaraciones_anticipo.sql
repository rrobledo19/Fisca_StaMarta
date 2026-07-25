create sequence sq_gi_g_declaraciones_anticipo;

create table 	gi_g_declaraciones_anticipo  (
    id_dclrcion_anticipo        number      constraint      gi_g_dclrcn_ant_id_dclr_ant_pk  primary key
                                            constraint      gi_g_dclrcn_ant_id_dclr_ant_nn  not null,                                        
    id_dclrcion                 number      constraint      gi_g_dclrcn_ant_id_dclrion_fk   references   gi_g_declaraciones(id_dclrcion)
                                            constraint      gi_g_dclrcn_ant_id_dclrion_nn   not null,
    /*id_dclrcion_vgncia_frmlrio  number      constraint      gi_g_dclrcn_ant_id_dcl_vg_f_fk  references   gi_d_dclrcnes_vgncias_frmlr(id_dclrcion_vgncia_frmlrio) 
                                            constraint      gi_g_dclrcn_ant_id_dcl_vg_f_nn  not null,*/
    dscrpcion                   varchar2(500),    
    vlro_pgo                    number,    
    aplcdo                      varchar2(1) constraint      gi_g_dclrcn_ant_aplcdo_ck check (aplcdo in ('S','N'))
                                            constraint      gi_g_dclrcn_ant_aplcdo_nn not null,
    fla                         number,
	ID_DCLRCION_RGSTRDA			number		constraint		gi_g_dclrcn_ant_id_dclrn_rg_fk   references   gi_g_declaraciones(id_dclrcion)
                                            constraint      gi_g_dclrcn_ant_id_dclrn_rg_nn   not null
);

create or replace trigger gi_g_declaraciones_anticipo_iu
for insert or update on gi_g_declaraciones_anticipo 
compound trigger
					
	d number;

	before each row is
	begin
		if inserting then
			if :new.id_dclrcion_anticipo is null then

				d := sq_gi_g_declaraciones_anticipo.nextval;
				:new.id_dclrcion_anticipo := d;

			end if;
		end if;
	end before each row;

end;
/

--Ejecutar el siguiente alter para agregar una nueva columna a la tabla GI_D_DECLARACIONES_TIPO.
alter table GI_D_DECLARACIONES_TIPO add indcdor_dclrcion_fnal varchar2(1) default 'S'
constraint GI_D_DCLRCN_TP_INDC_DCL_FNL_CK  CHECK  (indcdor_dclrcion_fnal IN ('S','N'))
constraint GI_D_DCLRCN_TP_INDC_DCL_FNL_NN  NOT NULL;
COMMENT ON COLUMN GI_D_DECLARACIONES_TIPO.indcdor_dclrcion_fnal IS 'Indica sí el tipo de declaración se acepta aplicar una sola declaración por periodos. Ejemplo: Marcar Sí => Sí, el tipo de declaración solo permite una declaración incial. Marca NO=> Sí el tipo de declaración permite aplicar más de una declaración el mismo periodo';

/
--Esta vista consulta todas las declaraciones de tipo ANTICIPO pagadas, pero no registradas en una declaración de pago final. 

CREATE OR REPLACE  VIEW V_GI_G_DECLARACIONES_ANTICIPO AS 
  select   a.id_dclrcion,
           a.id_dclrcion_vgncia_frmlrio,
           a.cdgo_clnte,
           a.id_sjto_impsto,
           a.id_impsto,
           a.id_impsto_sbmpsto,
           a.vgncia,
           a.id_prdo,
           a.nmro_cnsctvo,
           a.cdgo_dclrcion_estdo,
           a.vlor_pago,
           b.id_dclrcion_tpo_vgncia,
           d.dscrpcion,
           d.indcdor_dclrcion_fnal,
           d.cdgo_dclrcn_tpo,
           a.id_dclrcion_crrccion
    from gi_g_declaraciones a
    inner join gi_d_dclrcnes_vgncias_frmlr b on   b.id_dclrcion_vgncia_frmlrio = a.id_dclrcion_vgncia_frmlrio
    inner join gi_d_dclrcnes_tpos_vgncias  c on   c.id_dclrcion_tpo_vgncia = b.id_dclrcion_tpo_vgncia
    inner join gi_d_declaraciones_tipo     d on   c.id_dclrcn_tpo = d.id_dclrcn_tpo
    where -- a.id_sjto_impsto = 4291075 and
    a.cdgo_dclrcion_estdo = 'APL'
    and d.cdgo_dclrcn_tpo = 'ANT'
    and not exists (select e.id_dclrcion_rgstrda 
                    from gi_g_declaraciones_anticipo e 
                    where e.id_dclrcion_rgstrda = a.id_dclrcion                
                    and e.aplcdo = 'S'  );
/

--Esta vista consulta todas las declaraciones de tipo ANTICIPO pagadas y registradas en una declaración de pago final aplicada. 

CREATE OR REPLACE  VIEW v_gi_g_declaraciones_anticipo_aplicados AS 
  select   a.id_dclrcion,
           a.id_dclrcion_vgncia_frmlrio,
           a.cdgo_clnte,
           a.id_sjto_impsto,
           a.id_impsto,
           a.id_impsto_sbmpsto,
           a.vgncia,
           a.id_prdo,
           a.nmro_cnsctvo,
           a.cdgo_dclrcion_estdo,
           a.vlor_pago,
           b.id_dclrcion_tpo_vgncia,
           d.dscrpcion,
           d.indcdor_dclrcion_fnal,
           d.cdgo_dclrcn_tpo,
           e.id_dclrcion as id_dclrcion_crrccion
    from gi_g_declaraciones a
    inner join gi_d_dclrcnes_vgncias_frmlr b on   b.id_dclrcion_vgncia_frmlrio = a.id_dclrcion_vgncia_frmlrio
    inner join gi_d_dclrcnes_tpos_vgncias  c on   c.id_dclrcion_tpo_vgncia = b.id_dclrcion_tpo_vgncia
    inner join gi_d_declaraciones_tipo     d on   c.id_dclrcn_tpo = d.id_dclrcn_tpo
    inner join gi_g_declaraciones_anticipo e on   e.id_dclrcion_rgstrda = a.id_dclrcion 
    and e.aplcdo = 'S'
    where  --a.id_sjto_impsto = 4291075 and
    a.cdgo_dclrcion_estdo = 'APL'
    and d.cdgo_dclrcn_tpo = 'ANT';
	
	/
