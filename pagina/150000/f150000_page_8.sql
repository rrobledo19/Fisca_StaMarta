prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
--
-- ORACLE Application Express (APEX) export file
--
-- You should run the script connected to SQL*Plus as the Oracle user
-- APEX_190100 or as the owner (parsing schema) of the application.
--
-- NOTE: Calls to apex_application_install override the defaults below.
--
--------------------------------------------------------------------------------
begin
wwv_flow_api.import_begin (
 p_version_yyyy_mm_dd=>'2019.03.31'
,p_release=>'19.1.0.00.15'
,p_default_workspace_id=>71778384177293184
,p_default_application_id=>150000
,p_default_owner=>'GENESYS'
);
end;
/
 
prompt APPLICATION 150000 - Portal
--
-- Application Export:
--   Application:     150000
--   Name:            Portal
--   Date and Time:   16:48 Tuesday March 25, 2025
--   Exported By:     BVILLEGAS
--   Flashback:       0
--   Export Type:     Page Export
--   Version:         19.1.0.00.15
--   Instance ID:     248394942130614
--

prompt --application/pages/delete_00008
begin
wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>8);
end;
/
prompt --application/pages/page_00008
begin
wwv_flow_api.create_page(
 p_id=>8
,p_user_interface_id=>wwv_flow_api.id(252212713032651535)
,p_name=>'Opciones'
,p_step_title=>'Opciones'
,p_warn_on_unsaved_changes=>'N'
,p_autocomplete_on_off=>'OFF'
,p_javascript_file_urls=>wwv_flow_string.join(wwv_flow_t_varchar2(
'#IMAGE_PREFIX#javascript/infortributos/Portal/js/app.js',
'#IMAGE_PREFIX#javascript/infortributos/Vendor/sweetalert2/sweetalert2.min.js',
'#IMAGE_PREFIX#javascript/infortributos/Vendor/tooltipster/dist/js/tooltipster.bundle.js',
'#IMAGE_PREFIX#javascript/infortributos/Portal/js/app.js',
'',
''))
,p_javascript_code_onload=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/*apex.jQuery(apex.gPageContext$).on("apexreadyend", function (e) { ',
'    portal.generarCombo(''#P8_ID_DCLRCN_TPO'', ''util/DeclaracionesTipo'', { ''cliente'': $v(`P${portal.pageid}_CDGO_CLNTE`), ''impuesto'': $v(`P${portal.pageid}_ID_IMPSTO`), ''subimpuesto'': $v(`P${portal.pageid}_ID_IMPSTO_SBMPSTO`) });',
'    var row = $(''#vigencias .container>.row>.col-10'').parent();',
'    var col = $(''<div class="col col-2"/>'');',
'  //  $(`<a href="/i/public/${$v(''P8_CDGO_CLNTE'')}/InstructivoDeclaraciones.pdf" target="_blank"> Ver Instructivo</a>`).appendTo(col);',
'    col.appendTo(row);',
'});*/'))
,p_css_file_urls=>wwv_flow_string.join(wwv_flow_t_varchar2(
'https://fonts.googleapis.com/css?family=Roboto:400,500,900,700,100italic,300italic,400italic,500italic,700italic,900italic,300,100',
'#IMAGE_PREFIX#javascript/infortributos/Portal/css/impuestos.css',
'#IMAGE_PREFIX#javascript/infortributos/Vendor/sweetalert2/sweetalert2.min.css'))
,p_page_template_options=>'#DEFAULT#'
,p_last_updated_by=>'BVILLEGAS'
,p_last_upd_yyyymmddhh24miss=>'20250325160102'
);
wwv_flow_api.create_page_plug(
 p_id=>wwv_flow_api.id(5217356699825101)
,p_plug_name=>unistr('VALIDACI\00D3N DE INFORMACI\00D3N DE REPRESENTANTE LEGAL, REVISOR FISCAL O CONTADOR.')
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_plug_template=>wwv_flow_api.id(252179169018651396)
,p_plug_display_sequence=>20
,p_plug_grid_column_span=>10
,p_plug_display_column=>2
,p_plug_display_point=>'BODY'
,p_plug_item_display_point=>'BELOW'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
unistr('Si desea validar y/o modificar la informaci\00F3n del  representante legal, revisor fiscal o contador registrada en nuestro sistema, ingresa el documento de identificaci\00F3n del declarante (empresa o persona jur\00EDdica) y haga clic en el bot\00F3n <b> Validar In')
||unistr('formaci\00F3n </b>, de lo contrario contin\00FAe con el proceso de registro de declaraci\00F3n en la secci\00F3n<b> Tipo de Declaraci\00F3n y Vigencia </b> :'),
'<br>'))
,p_plug_query_options=>'DERIVED_REPORT_COLUMNS'
,p_attribute_01=>'N'
,p_attribute_02=>'HTML'
);
wwv_flow_api.create_page_plug(
 p_id=>wwv_flow_api.id(112751239869605363)
,p_plug_name=>unistr(' Tipo de Declaraci\00F3n y Vigencia')
,p_region_name=>'vigencias'
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_plug_template=>wwv_flow_api.id(252179169018651396)
,p_plug_display_sequence=>30
,p_include_in_reg_disp_sel_yn=>'Y'
,p_plug_grid_column_span=>10
,p_plug_display_column=>2
,p_plug_display_point=>'BODY'
,p_plug_query_options=>'DERIVED_REPORT_COLUMNS'
,p_attribute_01=>'N'
,p_attribute_02=>'HTML'
);
wwv_flow_api.create_page_button(
 p_id=>wwv_flow_api.id(5217560645825103)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_api.id(5217356699825101)
,p_button_name=>'BTN_VLDAR_INFRMCION'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconRight'
,p_button_template_id=>wwv_flow_api.id(252202042199651469)
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Validar Informacion'
,p_button_position=>'BODY'
,p_icon_css_classes=>'fa-check'
,p_grid_new_grid=>false
,p_grid_new_row=>'N'
,p_grid_new_column=>'Y'
);
wwv_flow_api.create_page_button(
 p_id=>wwv_flow_api.id(3566101132032803)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_api.id(112751239869605363)
,p_button_name=>'btn_rgrsar'
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>wwv_flow_api.id(252202042199651469)
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Regresar'
,p_button_position=>'REGION_TEMPLATE_CLOSE'
,p_button_redirect_url=>'f?p=&APP_ID.:1:&SESSION.::&DEBUG.:RP,1:P1_ID_MNU:3'
,p_icon_css_classes=>'fa-arrow-left'
);
wwv_flow_api.create_page_button(
 p_id=>wwv_flow_api.id(57480317292899910)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_api.id(112751239869605363)
,p_button_name=>'btn_inciar'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconRight'
,p_button_template_id=>wwv_flow_api.id(252202042199651469)
,p_button_is_hot=>'Y'
,p_button_image_alt=>unistr('Iniciar Declaraci\00F3n')
,p_button_position=>'REGION_TEMPLATE_CREATE'
,p_icon_css_classes=>'fa-cog'
,p_grid_new_grid=>false
);
wwv_flow_api.create_page_branch(
 p_id=>wwv_flow_api.id(57480462576899911)
,p_branch_name=>'Go To Page 2'
,p_branch_action=>'f?p=&APP_ID.:2:&SESSION.::&DEBUG.:RP,2:P2_ID_DCLRCION_VGNCIA_FRMLRIO,P2_IDNTFCCION,P2_BRANCH:&P8_ID_DCLRCION_VGNCIA_FRMLRIO.,&P8_IDNTFCCION.,&APP_PAGE_ID.&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_api.id(57480317292899910)
,p_branch_sequence=>10
);
wwv_flow_api.create_page_branch(
 p_id=>wwv_flow_api.id(5219220127825120)
,p_branch_name=>'Go To Page 300'
,p_branch_action=>'f?p=&APP_ID.:300:&SESSION.::&DEBUG.:RP,300:P300_IDNTFCCION,P300_BRANCH,P300_ID_IMPSTO:&P8_IDNTFCCION.,&APP_PAGE_ID.,&P8_ID_IMPSTO.&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_api.id(5217560645825103)
,p_branch_sequence=>20
,p_branch_condition_type=>'ITEM_IS_NOT_NULL'
,p_branch_condition=>'P8_ID_SJTO_IMPSTO'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(5217485706825102)
,p_name=>'P8_IDNTFCCION'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_api.id(5217356699825101)
,p_prompt=>unistr('Identificaci\00F3n/NIT:')
,p_display_as=>'NATIVE_NUMBER_FIELD'
,p_cSize=>30
,p_colspan=>6
,p_grid_column=>2
,p_field_template=>wwv_flow_api.id(252201432664651457)
,p_item_template_options=>'#DEFAULT#'
,p_attribute_03=>'right'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(5218092290825108)
,p_name=>'P8_ID_SJTO_IMPSTO'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_api.id(5217356699825101)
,p_display_as=>'NATIVE_HIDDEN'
,p_attribute_01=>'Y'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(5219493273825122)
,p_name=>'P8_RSPSTA'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_api.id(5217356699825101)
,p_display_as=>'NATIVE_HIDDEN'
,p_attribute_01=>'Y'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(55483042024138624)
,p_name=>'P8_ID_IMPSTO_SBMPSTO'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_api.id(112751239869605363)
,p_display_as=>'NATIVE_HIDDEN'
,p_attribute_01=>'Y'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(55483252286138626)
,p_name=>'P8_ID_IMPSTO'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_api.id(112751239869605363)
,p_display_as=>'NATIVE_HIDDEN'
,p_attribute_01=>'Y'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(57269152210466752)
,p_name=>'P8_CDGO_CLNTE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_api.id(112751239869605363)
,p_item_default=>'F_CDGO_CLNTE'
,p_item_default_type=>'ITEM'
,p_display_as=>'NATIVE_HIDDEN'
,p_attribute_01=>'Y'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(57479826158899905)
,p_name=>'P8_ID_DCLRCN_TPO'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_api.id(112751239869605363)
,p_prompt=>unistr('Tipos de Declaraci\00F3n')
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'Select  a.dscrpcion as value',
'        , a.id_dclrcn_tpo as id',
'  from gi_d_declaraciones_tipo a ',
' where a.cdgo_clnte        = :F_CDGO_CLNTE',
'   and a.id_impsto         = :P8_ID_IMPSTO',
'   and a.id_impsto_sbmpsto = :P8_ID_IMPSTO_SBMPSTO',
'   and a.actvo             = ''S''',
'   and INDCDOR_PRSNTCION_WEB = ''S'';'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'Seleccione...'
,p_lov_cascade_parent_items=>'P8_CDGO_CLNTE,P8_ID_IMPSTO,P8_ID_IMPSTO_SBMPSTO'
,p_ajax_items_to_submit=>'P8_CDGO_CLNTE,,P8_ID_IMPSTO,P8_ID_IMPSTO_SBMPSTO'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_colspan=>10
,p_field_template=>wwv_flow_api.id(252201624512651457)
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attribute_01=>'NONE'
,p_attribute_02=>'N'
);
wwv_flow_api.create_page_item(
 p_id=>wwv_flow_api.id(57479980328899906)
,p_name=>'P8_ID_DCLRCION_VGNCIA_FRMLRIO'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_api.id(112751239869605363)
,p_prompt=>'Vigencia a Declarar'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select c.vgncia || '' - '' || c.prdo || '' '' || c.dscrpcion as value',
'       , a.id_dclrcion_vgncia_frmlrio as id',
'    from gi_d_dclrcnes_vgncias_frmlr a',
'    join gi_d_dclrcnes_tpos_vgncias  b on b.id_dclrcion_tpo_vgncia = a.id_dclrcion_tpo_vgncia',
'    join df_i_periodos               c on c.id_prdo                = b.id_prdo',
'   where b.id_dclrcn_tpo = :P8_ID_DCLRCN_TPO',
'     and a.actvo         = ''S''',
'     and b.actvo         = ''S''',
'order by c.vgncia desc',
'       , c.prdo'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'Seleccione...'
,p_lov_cascade_parent_items=>'P8_ID_DCLRCN_TPO'
,p_ajax_items_to_submit=>'P8_ID_DCLRCN_TPO'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>wwv_flow_api.id(252201624512651457)
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attribute_01=>'NONE'
,p_attribute_02=>'N'
);
wwv_flow_api.create_page_validation(
 p_id=>wwv_flow_api.id(5239416630988733)
,p_validation_name=>unistr('Tipo de Declaraci\00F3n no nulo')
,p_validation_sequence=>10
,p_validation=>'P8_ID_DCLRCN_TPO'
,p_validation_type=>'ITEM_NOT_NULL'
,p_error_message=>'#LABEL# No puede ser nulo'
,p_when_button_pressed=>wwv_flow_api.id(57480317292899910)
,p_associated_item=>wwv_flow_api.id(57479826158899905)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_api.create_page_validation(
 p_id=>wwv_flow_api.id(5239571000988734)
,p_validation_name=>'Formulario Vigencia no nulo'
,p_validation_sequence=>20
,p_validation=>'P8_ID_DCLRCN_TPO'
,p_validation_type=>'ITEM_NOT_NULL'
,p_error_message=>'#LABEL# No puede ser nulo'
,p_when_button_pressed=>wwv_flow_api.id(57480317292899910)
,p_associated_item=>wwv_flow_api.id(57479980328899906)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_api.create_page_da_event(
 p_id=>wwv_flow_api.id(57480039521899907)
,p_name=>'al hacer clic en el tipo de declaracion'
,p_event_sequence=>10
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P8_ID_DCLRCN_TPO'
,p_bind_type=>'bind'
,p_bind_event_type=>'change'
,p_display_when_type=>'NEVER'
);
wwv_flow_api.create_page_da_action(
 p_id=>wwv_flow_api.id(57480184590899908)
,p_event_id=>wwv_flow_api.id(57480039521899907)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attribute_01=>'portal.generarCombo(''#P8_ID_DCLRCION_VGNCIA_FRMLRIO'', ''util/VigenciaFormulario'', { ''tpodclrcion'': $v(`P${portal.pageid}_ID_DCLRCN_TPO`)});'
,p_stop_execution_on_error=>'Y'
);
wwv_flow_api.create_page_da_event(
 p_id=>wwv_flow_api.id(5218835005825116)
,p_name=>'Nuevo_1'
,p_event_sequence=>30
,p_bind_type=>'bind'
,p_bind_event_type=>'ready'
);
wwv_flow_api.create_page_da_action(
 p_id=>wwv_flow_api.id(5218972740825117)
,p_event_id=>wwv_flow_api.id(5218835005825116)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_action=>'NATIVE_REFRESH'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P8_IDNTFCCION'
,p_stop_execution_on_error=>'Y'
);
wwv_flow_api.create_page_da_event(
 p_id=>wwv_flow_api.id(4256892285896012)
,p_name=>'Alerta Banner'
,p_event_sequence=>40
,p_bind_type=>'bind'
,p_bind_event_type=>'ready'
,p_display_when_type=>'NEVER'
);
wwv_flow_api.create_page_da_action(
 p_id=>wwv_flow_api.id(4256940622896013)
,p_event_id=>wwv_flow_api.id(4256892285896012)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attribute_01=>wwv_flow_string.join(wwv_flow_t_varchar2(
'Swal.fire({',
'  //title: ''Sweet!'',',
' // text: ''Modal with a custom image.'',',
'  imageUrl: ''#APP_IMAGES#BANNERDELINEACION.jpg'',',
'  width: 1150,',
'  Height:287,',
' // imageAlt: ''Custom image''',
'    confirmButtonText: ''Aceptar Terminos''',
'});',
'',
'/*Swal.fire({',
'  //title: ''Sweet!'',',
'  //text: ''Modal with a custom image.'',',
'  imageUrl: ''#APP_IMAGES#MENSAJE_RAZON_SOCIAL.jpg'',',
'  width: 800,',
'  height:450,',
unistr('  imageAlt: ''Plazo de presentaci\00F3n de Declaraciones'','),
'  confirmButtonText: ''Aceptar''',
'',
'})*/',
''))
,p_stop_execution_on_error=>'Y'
);
wwv_flow_api.create_page_process(
 p_id=>wwv_flow_api.id(5217768763825105)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Validar_sujeto_tributo'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'				',
'    v_id_impsto				number;',
'    v_id_sjto_impsto		number;',
'    v_dfncion_sjto_impsto	varchar2(100);',
'    v_id_dclrcion			number;',
'    o_cdgo_prcso	        varchar2(5) := ''WDC1'';',
'    o_cdgo_rspsta           number := 0;',
'    o_mnsje_rspsta          varchar2(4000);',
'    v_error                 exception;',
'    begin',
'        begin',
'            --Se consulta el impuesto',
'            select      c.id_impsto',
'            into		v_id_impsto',
'            from        gi_d_dclrcnes_vgncias_frmlr a',
'            inner join  gi_d_dclrcnes_tpos_vgncias  b   on  b.id_dclrcion_tpo_vgncia    =   a.id_dclrcion_tpo_vgncia',
'            inner join  gi_d_declaraciones_tipo     c   on  c.id_dclrcn_tpo             =   b.id_dclrcn_tpo',
'            where       a.id_dclrcion_vgncia_frmlrio    =   :p_id_dclrcion_vgncia_frmlrio;',
'        exception',
'            when others then',
'                o_cdgo_rspsta	:= 1;',
'                o_mnsje_rspsta := ''<details>'' ||  ',
'                                        ''<summary>'' || ''No fue posible validar el tributo, '' ||',
'                                        ''por favor intente nuevamente.''||o_mnsje_rspsta || ''</summary>'' ||',
unistr('                                        ''<p>'' || ''Para mas informaci\00F3n consultar el c\00F3digo '' || o_cdgo_prcso || ''-'' || o_cdgo_rspsta || ''.</p>'' ||'),
'                                        ''<p>'' || sqlerrm || ''.</p>'' ||',
'                                  ''</details>'';',
'                raise v_error;',
'        end;',
'',
'        begin',
'            --Se consulta el sujeto impuesto',
'            select  id_sjto_impsto',
'            into    v_id_sjto_impsto',
'            from    v_si_i_sujetos_impuesto',
'            where   cdgo_clnte      =   :p_cdgo_clnte',
'            and     id_impsto       =   v_id_impsto',
'            and     idntfccion_sjto =   :p_idntfccion;',
'        exception',
'            when no_data_found then',
'                begin',
'                    --Consultamos la definicion ',
'                    v_dfncion_sjto_impsto := pkg_gn_generalidades.fnc_cl_defniciones_cliente(p_cdgo_clnte				=> :p_cdgo_clnte,',
'                                                                                             p_cdgo_dfncion_clnte_ctgria=> ''DCL'',',
'                                                                                             p_cdgo_dfncion_clnte		=> ''RST'');',
'',
'                    if (v_dfncion_sjto_impsto = ''-1'') then',
'                        o_cdgo_rspsta	:= 2;',
'                        raise v_error;',
'                    elsif(v_dfncion_sjto_impsto = ''N'')then',
'                        o_cdgo_rspsta	:= 3;',
'                        raise v_error;',
'                    else',
'                        apex_json.open_object;',
'                        apex_json.write(''o_cdgo_rspsta'', o_cdgo_rspsta);',
'                        apex_json.close_object;',
'                    end if;',
'                exception',
'                    when others then',
'                        select decode(o_cdgo_rspsta, 0, 4, o_cdgo_rspsta) into o_cdgo_rspsta from dual;',
'                        o_mnsje_rspsta := ''<details>'' ||  ',
unistr('                                                ''<summary>'' || ''No fue posible validar la identificaci\00F3n del declarante, '' ||'),
'                                                ''por favor intente nuevamente.''||o_mnsje_rspsta || ''</summary>'' ||',
unistr('                                                ''<p>'' || ''Para mas informaci\00F3n consultar el c\00F3digo '' || o_cdgo_prcso || ''-'' || o_cdgo_rspsta || ''.</p>'' ||'),
'                                                ''<p>'' || sqlerrm || ''.</p>'' ||',
'                                          ''</details>'';',
'                        raise v_error;',
'                end;',
'            when others then',
'                o_cdgo_rspsta	:= 5;',
'                o_mnsje_rspsta := ''<details>'' ||  ',
unistr('                                        ''<summary>'' || ''No fue posible validar la identificaci\00F3n del declarante, '' ||'),
'                                        ''por favor intente nuevamente.''||o_mnsje_rspsta || ''</summary>'' ||',
unistr('                                        ''<p>'' || ''Para mas informaci\00F3n consultar el c\00F3digo '' || o_cdgo_prcso || ''-'' || o_cdgo_rspsta || ''.</p>'' ||'),
'                                        ''<p>'' || sqlerrm || ''.</p>'' ||',
'                                  ''</details>'';',
'                raise v_error;',
'        end;',
'',
'end;              '))
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when_type=>'NEVER'
);
wwv_flow_api.create_page_process(
 p_id=>wwv_flow_api.id(5219313788825121)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Validar_sujeto_impuesto'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'begin',
'    select  id_sjto_impsto',
'    into    :P8_ID_SJTO_IMPSTO',
'    from    v_si_i_sujetos_impuesto',
'    where   cdgo_clnte      =   :F_CDGO_CLNTE',
'    and     id_impsto       =   :P8_ID_IMPSTO',
'    and     id_sjto_estdo   = 1',
'    and     idntfccion_sjto =   :P8_IDNTFCCION;',
'     :P8_RSPSTA := '''';',
'exception',
'    when no_data_found then',
'         :P8_ID_SJTO_IMPSTO := '''';',
unistr('         :P8_RSPSTA := '' No se encontraton datos, por favor verifique la identificaci\00F3n'';'),
'end;',
'',
'',
''))
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when_button_id=>wwv_flow_api.id(5217560645825103)
,p_process_success_message=>'&P8_RSPSTA.'
);
end;
/
begin
wwv_flow_api.import_end(p_auto_install_sup_obj => nvl(wwv_flow_application_install.get_auto_install_sup_obj, false));
commit;
end;
/
set verify on feedback on define on
prompt  ...done
