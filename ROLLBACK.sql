-- Rollback: eliminar objetos en orden inverso a su creación

DROP TRIGGER genesys.gi_g_declaraciones_v2_iu;

DROP SEQUENCE sq_gi_g_declaraciones_v2;

DROP TABLE gi_g_declaraciones_v2 CASCADE CONSTRAINTS;

-- Rollback: eliminar objetos de GI_G_DECLARACIONES_ACTVDAD en orden inverso

DROP VIEW v_gi_g_declaraciones_actvdad;

DROP TRIGGER gi_g_declaraciones_actvdad_iu;

DROP TABLE gi_g_declaraciones_actvdad CASCADE CONSTRAINTS;

DROP SEQUENCE sq_gi_g_declaraciones_actvdad;

-- Rollback: eliminar la tabla GI_G_DCLRCNES_CRGA_TRZA

DROP TABLE GI_G_DCLRCNES_CRGA_TRZA CASCADE CONSTRAINTS;

-- Rollback de las modificaciones de esquema y vista

-- 1. Eliminar la vista
DROP VIEW V_GI_D_DECLARACIONES_CONCEPTO;

-- 2. Eliminar columnas añadidas en gi_d_dclrcnes_acto_cncpto
ALTER TABLE gi_d_dclrcnes_acto_cncpto DROP COLUMN id_frmlrio_rgion_pgna;
ALTER TABLE gi_d_dclrcnes_acto_cncpto DROP COLUMN id_frmlrio_rgion_item_pgna;
ALTER TABLE gi_d_dclrcnes_acto_cncpto DROP COLUMN id_frmlrio_rgion_item;

-- 3. Eliminar columnas añadidas en gi_d_dclrcnes_cncpto_rlcnal
ALTER TABLE gi_d_dclrcnes_cncpto_rlcnal DROP COLUMN id_frmlrio_rgion_pgna;
ALTER TABLE gi_d_dclrcnes_cncpto_rlcnal DROP COLUMN id_frmlrio_rgion_item_pgna;
ALTER TABLE gi_d_dclrcnes_cncpto_rlcnal DROP COLUMN id_frmlrio_rgion_item;

-- Rollback de objetos de formulario homologación

DROP TRIGGER gi_d_formulario_hmlgcion_iu;

DROP TABLE gi_d_formulario_hmlgcion CASCADE CONSTRAINTS;

DROP SEQUENCE sq_gi_d_formulario_hmlgcion;

-- Rollback de objetos de formulario homologación detalle

DROP TRIGGER gi_d_formulario_hmlg_dtlle_iu;

DROP TABLE gi_d_formulario_hmlg_dtlle CASCADE CONSTRAINTS;

DROP SEQUENCE sq_gi_d_formulario_hmlg_dtlle;

-- Rollback de objetos de anticipos

-- 1. Eliminar vistas
DROP VIEW v_gi_g_declaraciones_anticipo_aplicados;
DROP VIEW V_GI_G_DECLARACIONES_ANTICIPO;

-- 2. Revertir alter table en GI_D_DECLARACIONES_TIPO
ALTER TABLE GI_D_DECLARACIONES_TIPO
  DROP COLUMN indcdor_dclrcion_fnal;

-- 3. Eliminar trigger
DROP TRIGGER gi_g_declaraciones_anticipo_iu;

-- 4. Eliminar tabla y sus constraints
DROP TABLE gi_g_declaraciones_anticipo CASCADE CONSTRAINTS;

-- 5. Eliminar secuencia
DROP SEQUENCE sq_gi_g_declaraciones_anticipo;

-- Rollback de configuración de presentación de declaración

DROP TABLE gi_d_dclrcn_prsntcn_confgrcn CASCADE CONSTRAINTS;

DROP SEQUENCE sq_gi_d_dclrcn_prsntcn_confgrcn;

COMMIT;





