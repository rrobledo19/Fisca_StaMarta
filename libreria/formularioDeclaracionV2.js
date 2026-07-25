//MONTERÍA
var pageId = document.getElementById('pFlowStepId').value; // Extrae el número de la pagina.
//Función para redondear los valores del items al mil más cercado.
function redondeoMilMasCercano(itemId){
    var item = apex.item(itemId);
    var valor = item.getValue();
    var valor2 = redondearAlMultiploDeMil(valor);
    // Asegúrate de que el valor sea numérico antes de redondearlo
    if (!isNaN(valor) && valor.trim() !== '' && valor != valor2) {
        item.setValue(valor2);
    }
};

function redondeoMilMasArriba(itemId){
    var item = apex.item(itemId);
    var valor = item.getValue();
    var valor2 = redondearAlMultiploDeMil(valor);
    // Asegúrate de que el valor sea numérico antes de redondearlo
    if (!isNaN(valor) && valor.trim() !== '' && valor != valor2) {
        item.setValue(valor2);
    }
};

//Función que retorna un valor númerico redondeado al mil más cercano
function redondearAlMultiploDeMil(numero) {
    // Redondeo al múltiplo de mil más cercano
    var resultado = Math.round(numero / 1000) * 1000;
    return resultado;
};

function redondearAlMultiploDeMilSuperior(numero) {
    // Redondeo al múltiplo de mil superior más cercano
    var resultado = Math.ceil(numero / 1000) * 1000;
    return resultado;
};

//Función que interactua con la información ingresada en el IG y realiza las operaciones de calculo
//como: tarifa * ingresos gravados.
function calculoActividadesGravadas() {
    var region = apex.region('actividad');
    if (region) {
        var view      = region.widget().interactiveGrid("getViews", "grid");
        var model     = view.model;
        var records   = model._data;
        var trfa = 0;
        var vlor_igrsos_grvdos = 0;
        var vlor_impuesto = 0;
        // Obtenemos un json con los datos seleccionados que no han sido procesados
        var json = records.map( (record) => {
            return {
                "TRFA": model.getValue(record, "TRFA"),
                "VLOR_IGRSOS_GRVDOS": model.getValue(record, "VLOR_IGRSOS_GRVDOS")
            };
        });//.filter(function (f) { return f.TRFA !== ''});
        if (json.length > 0) {
            const promises = records.map((data) => {               
                trfa = model.getValue(data, "TRFA").replace(/\,/g, '.'); //jga
                vlor_igrsos_grvdos = model.getValue(data, "VLOR_IGRSOS_GRVDOS");
                //vlor_impuesto = (trfa * vlor_igrsos_grvdos) / 1000;
               // return model.setValue(data, "VLOR_IPSTO", redondearAlMultiploDeMil(vlor_impuesto));
            });
            Promise.all(promises).then(() => {
            }).catch((error) => {
                console.error("Error al actualizar valores de impuesto:", error);
            });
        }
		calculoTotalActividades();
        buildJsonActividades();
    }
};

function buildJsonActividades() {
    var region = apex.region('actividad');
    if(region) {
        var view      = region.widget().interactiveGrid("getViews", "grid");
        var model     = view.model;
        var records   = model._data;

        let contadorFLA = 0; // Inicialización del contador para FLA
        var jsonactividad = records.map((actividad) => {
            contadorFLA++; // Incrementar el contador para cada actividad
            return {"ID_DCLRCNS_ESQMA_TRFA" : model.getValue(actividad, "ID_DCLRCNS_ESQMA_TRFA"),
					"DSCRPCION" : model.getValue(actividad, "DSCRPCION"),
                    "TRFA" : model.getValue(actividad, "TRFA"),
                    "VLOR_IGRSOS_GRVDOS" : model.getValue(actividad, "VLOR_IGRSOS_GRVDOS") || 0,
                    "VLOR_IPSTO" : model.getValue(actividad, "VLOR_IPSTO") || 0,
                    "FLA" : contadorFLA
                   };
        }).filter(function (f) { return f.TRFA !== '' || f.TRFA > '0' });

        $s('P'+pageId+'_JSON_ACTVDDES', JSON.stringify(jsonactividad));
		var jsonString = JSON.stringify(jsonactividad); // Convierte el JSON a una cadena JSON
		localStorage.setItem('JSON_ACTVIDADES', jsonString); // Guarda el JSON en el localStorage con la clave 'miJSON'
    }
};
async function validarSujetoTributo(){
    let $waitPopup = apex.widget.waitPopup();
    try{
        await apex.server.process ( "ajax_validarSujetoTributo", {
            pageItems: "#P"+pageId+"_ID_DCLRCION_VGNCIA_FRMLRIO,#P"+pageId+"_IDNTFCCION"
        }, {
            success: function( pData ){
                if (pData.o_cdgo_rspsta != 0){
                    apex.message.clearErrors();
                    apex.message.showErrors ([
                        {
                            type:       "error",
                            location:   "page",
                            message:    pData.o_mnsje_rspsta,
                            unsafe:     false
                        }
                    ]);
                }else{
                    apex.item( 'P'+pageId+'_ID_SJTO_IMPSTO' ).setValue( pData.o_mnsje_rspsta );
                    apex.item( 'P'+pageId+'_MSTRAR_FRMLRIO').setValue( "S" );
                    apex.submit();
                }
            }
        })
    }catch(e){
        console.log(e);
    }finally{
        $waitPopup.remove();
    }
};


function crearJSON() {
  //var item1 = apex.item('P'+pageId+'_CONCEPTO_INDUSTRIA_COMERCIO').getValue(); 
  var item1 = apex.item('P'+pageId+'_VALOR_PAGO_INDUSTRIA_COMERCIO').getValue(); 
  //var valor3 = apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_INTRIA_CRCIO').getValue();
  //P310_CLCLO_CNCPTO_ANT_INTRIA_CRCIO //CLCLO_CNCPTO_ANTRIOR_INDS_CCIO
  //var item2 = apex.item('P'+pageId+'_CONCEPTO_AVISOS_TABLEROS').getValue(); 
  var item2 = apex.item('P'+pageId+'_VLR_PAGO_AVISOS_TABLEROS').getValue();   
  //var item3 = apex.item('P'+pageId+'_CNCPTO_SBRTSA_BMBRL').getValue();   
  var item3 = apex.item('P'+pageId+'_CLCLO_VLR_PGO_STSA_BMRL').getValue(); 
  var item4 = apex.item('P'+pageId+'_CALCULO_PGO_ANTICIPO').getValue(); 

  var json = {
    items: [
      { nmbreItem1: 'CONCEPTO_INDUSTRIA_COMERCIO',     item1:  'TTL_IMPSTO_INDSTRIA_CMRCIO',    valor1: item1,   orden1:1,
        nmbreItem2: 'CALCULO_INTRSS_INTRIA_CMRCIO',    item2:  'CALCULO_INTRSS_INTRIA_CMRCIO',  valor2: 0,       orden2:1,
        nmbreItem3: 'CLCLO_CNCPTO_ANTRIOR_INDS_CCIO',  item3:  'CLCLO_CNCPTO_ANTRIOR_INDS_CCIO',valor3: 0,  	orden3:1,
        nmbreItem4: 'CLCLO_DSCNTO_INT_INTRIA_CRCIO',   item4:  'CLCLO_DSCNTO_INT_INTRIA_CRCIO', valor4: 0,       orden4:1 },

      { nmbreItem1: 'CONCEPTO_AVISOS_TABLEROS',        item1:  'IMPUESTO_AVISOS_TABLEROS',      valor1: item2,   orden1:2,
        nmbreItem2: 'CLCLO_INTRSS_AVSS_TBLRS',         item2:  'CLCLO_INTRSS_AVSS_TBLRS',       valor2: 0,       orden2:2,
        nmbreItem3: 'CLCLO_DSCNTO_AVSS_TBLRS',         item3:  'CLCLO_DSCNTO_AVSS_TBLRS',       valor3: 0,       orden3:2,
        nmbreItem4: 'CLCLO_DSCNTO_INT_AVSS_TBS',       item4:  'CLCLO_DSCNTO_INT_AVSS_TBS',     valor4: 0,       orden4:2},

      { nmbreItem1: 'CNCPTO_SBRTSA_BMBRL',             item1:  'SOBRETASA_BOMBERIL',            valor1: item3,   orden1:3,
        nmbreItem2: 'CLCLO_INTRSES_STSA_BMRL',         item2:  'CLCLO_INTRSES_STSA_BMRL',       valor2: 0,       orden2:3,
        nmbreItem3: 'CLCLO_DSCNTO_STSA_BMRL',          item3:  'CLCLO_DSCNTO_STSA_BMRL',        valor3: 0,       orden3:3,
        nmbreItem4: 'CLCLO_DSCNTO_INT_STSA_BMRL',      item4:  'CLCLO_DSCNTO_INT_STSA_BMRL',    valor4: 0,       orden4:3},

      { nmbreItem1: 'VALOR_CONCEPTO_ANTICIPO',         item1:  'ANTICIPO_ANIO_SIGUIENTE',       valor1: item4,   orden1:4,
        nmbreItem2: 'CALCULO_INTERES_ANTICIPO',        item2:  'CALCULO_INTERES_ANTICIPO',      valor2: 0,       orden2:4,
        nmbreItem3: '-',                               item3:  '-',                             valor3: 0,       orden3:4,
        nmbreItem4: 'CLCLO_DSCNTO_INT_ANTICIPO',       item4:  'CLCLO_DSCNTO_INT_ANTICIPO',     valor4: 0,       orden4:4}
    ]
  };

  var jsonString = JSON.stringify(json); // Convierte el JSON a una cadena JSON
  apex.item('P'+pageId+'_JSON_ITEM').setValue(jsonString);
  localStorage.setItem('JSON_ITEMS_CONCEPTOS', jsonString); // Guarda el JSON en el localStorage con la clave 'miJSON'
};

function crearJSONSANCION() {

  //var valor = apex.item('P'+pageId+'_SANCION_SUGERIDA').getValue();
 var item25 =   apex.item('P'+pageId+'_TOTAL_IMPUESTO_CARGO').getValue();
 var item10 =   apex.item('P'+pageId+'_TTL_INGRS_ORIOS_EXTRS_MNCPIO').getValue();
 var item33 =   apex.item('P'+pageId+'_CALCULO_TOTAL_SALDO_CARGO').getValue() ?? 0;
 //var SLDO_FVR_CNCPTO_STSA_SGRD =  parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_STSA_SGRD').getValue()) ?? 0;
 //var CLCLO_SLDO_FVR_PGO_STSA_SGRD =  parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_SGRD').getValue()) ?? 0;
 //var vlorsancion =  parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_STSA_SGRD').getValue()) ?? 0;
 var vlorsancion =  parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_ANTCPO').getValue()) ?? 0;
 var vlro_sncion_ant = parseFloat(apex.item('P'+pageId+'_SANCION_SELECCIONADA').getValue()) ?? 0; 
//var vlorsancion = (SLDO_FVR_CNCPTO_STSA_SGRD + CLCLO_SLDO_FVR_PGO_STSA_SGRD ) ?? 0;

    if (vlorsancion >= 0) { //condición para validar si hay saldo a favor por aplicar en el concepto de SANCIÓN
        vlorsancion = vlorsancion ; //(1-2) * item33;
    }else{
        vlorsancion = 0;
    }
 
 var valor_manual = apex.item('P'+pageId+'_SANCION_MANUAL').getValue() ?? 0;
 var item2 = (valor_manual !== null && valor_manual !== undefined) ? valor_manual : 0;
 
  var json = {
    sancion: [{
        nmbreItem1: 'VALOR_CONCEPTO_SANCION',         item1: 'SANCION_SUGERIDA',                valor1: 0,          orden1:1,
        nmbreItem2: 'CLCLO_DESCUENTO_SANCION',        item2: 'CLCLO_DESCUENTO_SANCION',         valor2: 0,          orden2:1,
        nmbreItem3: 'TTL_INGRS_ORIOS_EXTRS_MNCPIO',   item3: 'TTL_INGRS_ORIOS_EXTRS_MNCPIO',    valor3: item10,     orden3:1,
        nmbreItem4: 'TOTAL_IMPUESTO_CARGO',           item4: 'TOTAL_IMPUESTO_CARGO',            valor4: item25,     orden4:1,
        nmbreItem5: 'CALCULO_TOTAL_SALDO_CARGO',      item5: 'CALCULO_TOTAL_SALDO_CARGO',       valor5: vlorsancion,orden5:1,
        nmbreItem6: 'CLCLO_NETO_SANCION',             item6: 'CLCLO_NETO_SANCION',              valor6: 0,			orden6:1
      },
		
      {
        nmbreItem1: 'VALOR_CONCEPTO_SANCION',         item1: 'SANCION_MANUAL',                  valor1: valor_manual,     	orden1:2,
        nmbreItem2: 'CLCLO_DESCUENTO_SANCION',        item2: 'CLCLO_DESCUENTO_SANCION',         valor2: 0,          		orden2:2,
        nmbreItem3: '-',                              item3: '-',                               valor3: 0,          		orden3:2,
        nmbreItem4: '-',                              item4: '-',                               valor4: 0,          		orden4:2,
        nmbreItem5: 'CALCULO_TOTAL_SALDO_CARGO',      item5: 'CALCULO_TOTAL_SALDO_CARGO',       valor5: vlorsancion,    	orden5:2,
        nmbreItem6: 'CLCLO_NETO_SANCION',             item6: 'CLCLO_NETO_SANCION',              valor6: 0,    				orden6:2

      }

    ]
  };

  var jsonString = JSON.stringify(json); // Convierte el JSON a una cadena JSON
  localStorage.setItem('JSON_ITEMSSANCION', jsonString); // Guarda el JSON en el localStorage con la clave 'miJSON'
};


function extraerItem (p_json){
var jsonString = p_json;
var jsonObject = JSON.parse(jsonString);
var valor_sancion_sugerida =0;
// Acceder al array "CONCEPTO"
var    conceptos  = jsonObject.CONCEPTO;
// Recorrer cada objeto en el array
    for (var i = 0; i < conceptos.length; i++) {
      var concepto = conceptos[i];
      // Acceder a las propiedades de cada objeto
          var item1 = concepto.item1, valor1 = concepto.valor1,orden1 = concepto.orden1;
          var item2 = concepto.item2, valor2 = concepto.valor2, orden2 = concepto.orden2;
          var item3 = concepto.item3, valor3 = concepto.valor3, orden3 = concepto.orden3;
          var item4 = concepto.item4, valor4=  concepto.valor4, orden4 = concepto.orden4;
        // apex.item('P'+pageId+'_'+item1).setValue(valor1);
        apex.item('P'+pageId+'_'+item2).setValue(valor2);
        apex.item('P'+pageId+'_'+item3).setValue(valor3);
        apex.item('P'+pageId+'_'+item4).setValue(valor4);
     }
};

function extraerItem2 (p_json){
    var jsonString = p_json;
    var jsonObject = JSON.parse(jsonString);

// Acceder al array "CONCEPTO"
var    sanciones  = jsonObject.SANCION;
var    tipo_sancion = apex.item('P'+pageId+'_TIPO_CALCULO_SANCION').getValue();
var    sldo_fvor_sncion = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_SNCION').getValue()) ?? 0;
var    valor_sancion_sugerida =0;
var	   valor_manual =0;
// Recorrer cada objeto en el array
    for (var i = 0; i < sanciones.length; i++) {
      var sancion = sanciones[i];
      // Acceder a las propiedades de cada objeto
      var item1  = sancion.item1,valor1 = sancion.valor1,orden1 = sancion.orden1;
      var item2  = sancion.item2,valor2 = sancion.valor2,orden2 = sancion.orden2;
      var item3  = sancion.item3, valor3 = sancion.valor3, orden3 = sancion.orden3;
      /*var item4  = sancion.item4,  valor4 = sancion.valor4, orden4 = sancion.orden4;*/
         if (item1 === 'SANCION_SUGERIDA'){
             //apex.item('P'+pageId+'_'+item1).setValue(valor1 || 0);
			 apex.item('P'+pageId+'_'+item1).setValue(valor1 || 0);
			 valor_sancion_sugerida = valor1;
         }

        if (tipo_sancion ==='S' && item1 === 'SANCION_SUGERIDA'){
		   //apex.item('P'+pageId+'_SANCION_MANUAL').setValue(0);		
           apex.item('P'+pageId +'_CLCLO_NETO_SANCION').setValue(valor3);
           apex.item('P'+pageId+'_'+item2).setValue(valor2);

        } else if ( tipo_sancion === 'M' && item1 === 'SANCION_MANUAL') {
           //  apex.item('P'+pageId+'_'+item1).setValue(valor1);		   
		   if ( valor_sancion_sugerida > 0  ){
				   apex.item( 'P' + pageId + '_SANCION_MANUAL').enable();
				   //COMENTADO LINEA DEL if (valor3 < 498000) POR BVM 14/04/2025 LA SANCION MANUAL ES LIBRE Y DIGITADA
				   /*if (valor3 < 498000){
					  apex.item('P'+pageId+'_'+item1).setValue(498000);
					  //apex.item('P'+pageId+'_CLCLO_NETO_SANCION').setValue(471000 || 0 );
					  //apex.item('P'+pageId+'_'+item2).setValue(valor2);		
					   return;
				   }*/
			  apex.item('P'+pageId+'_CLCLO_NETO_SANCION').setValue(valor3 || 0 );
			  apex.item('P'+pageId+'_'+item2).setValue(valor2);			   
		   }else{
				valor_manual = parseFloat(apex.item('P'+pageId+'_SANCION_MANUAL').getValue()) || 0;
				//apex.item( 'P' + pageId + '_SANCION_MANUAL').disable();//COMENTADO POR BVM 14/04/2025 LA SANCION MANUAL ES LIBRE Y DIGITADA
				if (valor_manual !== 0 ){
						apex.item('P'+pageId+'_'+item1).setValue(0);
						apex.item('P'+pageId+'_'+item2).setValue(0);
						apex.item('P'+pageId+'_CLCLO_NETO_SANCION').setValue(0 || 0 );					    	
					   return;
				};				
				if (sldo_fvor_sncion > 0 || valor_sancion_sugerida === 0 ){
					apex.item('P'+pageId+'_'+item2).setValue(0);	
					apex.item('P'+pageId+'_CLCLO_NETO_SANCION').setValue(0 || 0 );							
				}else{
						apex.item('P'+pageId+'_'+item2).setValue(0);
						apex.item('P'+pageId+'_CLCLO_NETO_SANCION').setValue(valor3 || 0 );
								
				}
			  
		   };
		   
        } else  if (tipo_sancion === '' || tipo_sancion === 'N' || tipo_sancion === null || tipo_sancion === undefined ){
			//  apex.item('P'+pageId+'_'+item1).setValue(valor1);
		   apex.item('P'+pageId+'_'+item2).setValue(0);
           apex.item('P'+pageId+'_CLCLO_NETO_SANCION').setValue(0 || 0 );
          
			
		}
    }

    //calculoItem21();
    //calculoItem33();
};

async function calculo_item() {
  try {
	var    vlro_concepto_sancion = apex.item('P'+pageId+'_VALOR_CONCEPTO_SANCION').getValue();

    var json = window.localStorage.JSON_FORMULARIO;
	var tipo_declaracion  = apex.item('P'+pageId+'_OPCION_DE_USO').getValue(); // Se consulta el tipo de declaración DIN = INICIAL / DCO= CORRECCIÓN
	var TTAL_IMPSTO_CRGO  =  0;

	if (tipo_declaracion ==='DIN') {
		TTAL_IMPSTO_CRGO = apex.item('P'+pageId+'_TOTAL_IMPUESTO_CARGO').getValue() ?? 0; 
	}else if (tipo_declaracion ==='DCO'){
		TTAL_IMPSTO_CRGO = apex.item('P'+pageId+'_CALCULO_TOTAL_SALDO_CARGO').getValue() ?? 0;
	}else{
		TTAL_IMPSTO_CRGO = 0;
	}
	
	//var TTAL_IMPSTO_CRGO 	 = apex.item('P'+pageId+'_CALCULO_TOTAL_SALDO_CARGO').getValue() ?? 0;
	var TTAL_SLDO_FVOR		 = apex.item('P'+pageId+'_TOTAL_SALDO_FAVOR').getValue() ?? 0;
    var pData = await apex.server.process("ajax_calculo_item", {
      f01: json,
	  x01: TTAL_IMPSTO_CRGO,
	  x02: TTAL_SLDO_FVOR
    });
	
    if (pData.o_cdgo_rspsta != 0) {
      apex.message.clearErrors();
      apex.message.showErrors([
        {
          type: "error",
          location: "page",
          message: pData.o_mnsje_rspsta,
          unsafe: false
        }
      ]);
    } else {
        var jsonStringItem = JSON.stringify(pData.o_json);
        localStorage.setItem('JSON_CALCULO', jsonStringItem); // Guarda el JSON en el localStorage con la clave 'JSON_CALCULO'
        extraerItem (pData.o_json);
        apex.item('P'+pageId+'_JSON_VALORES').setValue(pData.o_json);
        extraerItem2 (pData.o_json);
    }
  } catch (e) {
    console.log(e);
  }
};


function combinarJson(){
var JSON_ITEMS = JSON.parse(localStorage.getItem('JSON_ITEMS_CONCEPTOS'));
var JSON_ITEMSSANCION = JSON.parse(localStorage.getItem('JSON_ITEMSSANCION'));
var JSON_FORMULARIO = Object.assign({}, JSON_ITEMS ,JSON_ITEMSSANCION);
localStorage.setItem('JSON_FORMULARIO', JSON.stringify(JSON_FORMULARIO));
};


//Item que contiene el calulo real del concepto de avisos y tablero ( Calculo neto concepto IMPUESTO INDUSTRIA Y COMERCIO )
function CONCEPTO_AVISOS_TABLEROS(){
    var SLDO_FVR_CNCPTO_INTRIA_CMRCIO    = parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_INTRIA_CMRCIO').getValue()) ?? 0;
    var IMPUESTO_AVISOS_TABLEROS         = parseFloat(apex.item('P'+pageId+'_IMPUESTO_AVISOS_TABLEROS').getValue()) ?? 0;
    var DIFERENCIA_AVISOS_TABLEROS  = ( IMPUESTO_AVISOS_TABLEROS  - SLDO_FVR_CNCPTO_INTRIA_CMRCIO);
	
    var ANTICIPO_ANIO_SIGUIENTE  = parseFloat(apex.item('P'+pageId+'_ANTICIPO_ANIO_SIGUIENTE').getValue()) ?? 0; 
    var CLCLO_PRCNTJE_ANTCIPO_SGNTE  = 0; 
    var indicador_avisostablero      = apex.item('P'+pageId+'_AVISOS_TABLEROS').getValue(); // Consulta el valor del items ¿Avisos y tableros?
    
    /*if (indicador_avisostablero ==='S') {
        CLCLO_PRCNTJE_ANTCIPO_SGNTE = redondearAlMultiploDeMil((parseFloat(ANTICIPO_ANIO_SIGUIENTE) * 15 ) / 100);
    }else{
        CLCLO_PRCNTJE_ANTCIPO_SGNTE = redondearAlMultiploDeMil(parseFloat(0));
    } */ 
	
	DIFERENCIA_AVISOS_TABLEROS = DIFERENCIA_AVISOS_TABLEROS;// + CLCLO_PRCNTJE_ANTCIPO_SGNTE;

    if (DIFERENCIA_AVISOS_TABLEROS < 0) { //Condición que valida el valor del concepto AVISOS Y TABLEROS y el saldo a favor del concepto ICA
        //SETEAR
         apex.item('P'+pageId+'_CONCEPTO_AVISOS_TABLEROS').setValue(0 || 0);
         apex.item('P'+pageId+'_SALDO_FAVOR_AVISOS_TABLEROS').setValue((1 - 2) * DIFERENCIA_AVISOS_TABLEROS || 0);
         apex.item('P'+pageId+'_DIFERENCIA_AVISOS_TABLEROS').setValue(DIFERENCIA_AVISOS_TABLEROS || 0);
    }else{
         apex.item('P'+pageId+'_CONCEPTO_AVISOS_TABLEROS').setValue(DIFERENCIA_AVISOS_TABLEROS || 0);
         apex.item('P'+pageId+'_DIFERENCIA_AVISOS_TABLEROS').setValue(DIFERENCIA_AVISOS_TABLEROS|| 0);
         apex.item('P'+pageId+'_SALDO_FAVOR_AVISOS_TABLEROS').setValue(0 || 0);
    }

};
//Item que contiene el calulo real del concepto de sobretasa bomberil
function CNCPTO_SBRTSA_BMBRL (){
    var SALDO_FAVOR_AVISOS_TABLEROS    = parseFloat(apex.item('P'+pageId+'_SALDO_FAVOR_AVISOS_TABLEROS').getValue()) ?? 0;
    var SOBRETASA_BOMBERIL         = parseFloat(apex.item('P'+pageId+'_SOBRETASA_BOMBERIL').getValue()) ?? 0;
    var DFRNCIA_CNCPTO_SBTSA_BMRL  = ( SOBRETASA_BOMBERIL  - SALDO_FAVOR_AVISOS_TABLEROS);
	
    var ANTICIPO_ANIO_SIGUIENTE  = parseFloat(apex.item('P'+pageId+'_ANTICIPO_ANIO_SIGUIENTE').getValue()) ?? 0; 
    var CLCLO_PRCNTJE_ANTCIPO_SGNTE  = 0;
    /*var indicador_avisostablero      = apex.item('P'+pageId+'_AVISOS_TABLEROS').getValue(); // Consulta el valor del items ¿Avisos y tableros?
    
    if (indicador_avisostablero === 'S') {
        CLCLO_PRCNTJE_ANTCIPO_SGNTE = redondearAlMultiploDeMil((parseFloat(ANTICIPO_ANIO_SIGUIENTE) * 7 ) / 100);
    }else{
        CLCLO_PRCNTJE_ANTCIPO_SGNTE = redondearAlMultiploDeMil(parseFloat(0));
    }*/
	
	//CLCLO_PRCNTJE_ANTCIPO_SGNTE = redondearAlMultiploDeMil((parseFloat(ANTICIPO_ANIO_SIGUIENTE) * 7 ) / 100);
	
	DFRNCIA_CNCPTO_SBTSA_BMRL = DFRNCIA_CNCPTO_SBTSA_BMRL ;//+ CLCLO_PRCNTJE_ANTCIPO_SGNTE;

    if (DFRNCIA_CNCPTO_SBTSA_BMRL < 0) { //Condición que valida el valor del concepto SOBRETASA BOMBERIL y el saldo a favor del concepto AVISOS Y TABLEROS
        //SETEAR
         apex.item('P'+pageId+'_CNCPTO_SBRTSA_BMBRL').setValue(0 || 0);
         apex.item('P'+pageId+'_SLDO_FVR_CNPTO_SBTSA_BMRL').setValue((1 - 2) * DFRNCIA_CNCPTO_SBTSA_BMRL || 0);
         apex.item('P'+pageId+'_DFRNCIA_CNCPTO_SBTSA_BMRL').setValue(DFRNCIA_CNCPTO_SBTSA_BMRL || 0);
    }else{
         apex.item('P'+pageId+'_CNCPTO_SBRTSA_BMBRL').setValue(DFRNCIA_CNCPTO_SBTSA_BMRL || 0);
         apex.item('P'+pageId+'_SLDO_FVR_CNPTO_SBTSA_BMRL').setValue( 0|| 0);
         apex.item('P'+pageId+'_DFRNCIA_CNCPTO_SBTSA_BMRL').setValue(DFRNCIA_CNCPTO_SBTSA_BMRL || 0);
    }
};
//Item que contiene el calulo real del concepto de sobretasa bomberil
function CNCPTO_SBRTSA_SGRDD (){
    var SLDO_FVR_CNPTO_SBTSA_BMRL    = parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNPTO_SBTSA_BMRL').getValue()) ?? 0;
    var SOBRETASA_SEGURIDAD         = parseFloat(apex.item('P'+pageId+'_SOBRETASA_SEGURIDAD').getValue()) ?? 0;
    var DFRNCIA_CNCPTO_STSA_SGRD  = ( SOBRETASA_SEGURIDAD  - SLDO_FVR_CNPTO_SBTSA_BMRL);

    if (DFRNCIA_CNCPTO_STSA_SGRD < 0) { //Condición que valida el valor del concepto SOBRETASA DE SEGURIDAD y el saldo a favor del concepto SOBRETASA DE SEGURIDAD
        //SETEAR
         apex.item('P'+pageId+'_CNCPTO_SBRTSA_SGRDD').setValue(0 || 0);
         apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_STSA_SGRD').setValue((1 - 2) * DFRNCIA_CNCPTO_STSA_SGRD || 0);
         apex.item('P'+pageId+'_DFRNCIA_CNCPTO_STSA_SGRD').setValue(DFRNCIA_CNCPTO_STSA_SGRD || 0);
    }else{
         apex.item('P'+pageId+'_CNCPTO_SBRTSA_SGRDD').setValue(DFRNCIA_CNCPTO_STSA_SGRD || 0);
         apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_STSA_SGRD').setValue( 0|| 0);
         apex.item('P'+pageId+'_DFRNCIA_CNCPTO_STSA_SGRD').setValue(DFRNCIA_CNCPTO_STSA_SGRD || 0);
    }

};

//Item que contiene el calulo real del concepto de anticipo del año siguiente
function CNCPTO_ANTICIPO_ANIO_SIGUIENTE (){
	//Si se requiere que el descuento de saldo a favor de sobretasa de seguridad no se reste al anticipo, 
	//comentar la variable SLDO_FVR_CNCPTO_STSA_SGRD o asginarle valor CERO 0
    var SLDO_FVR_CNCPTO_STSA_SGRD    = parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_STSA_SGRD').getValue()) ?? 0; 
    var ANTICIPO_ANIO_SIGUIENTE      = parseFloat(apex.item('P'+pageId+'_ANTICIPO_ANIO_SIGUIENTE').getValue()) ?? 0;

    var DFRNCIA_CNCPTO_ANTCPO  = ( ANTICIPO_ANIO_SIGUIENTE - SLDO_FVR_CNCPTO_STSA_SGRD);

    if (DFRNCIA_CNCPTO_ANTCPO < 0) { //Condición que valida el valor del concepto SOBRETASA DE SEGURIDAD y el saldo a favor del concepto SOBRETASA DE SEGURIDAD
        //SETEAR
         apex.item('P'+pageId+'_VALOR_CONCEPTO_ANTICIPO').setValue(0 || 0);
         apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_ANTCPO').setValue((1 - 2) * DFRNCIA_CNCPTO_ANTCPO || 0);
         apex.item('P'+pageId+'_DFRNCIA_CNCPTO_ANTCPO').setValue(DFRNCIA_CNCPTO_ANTCPO || 0);
    }else{
         apex.item('P'+pageId+'_VALOR_CONCEPTO_ANTICIPO').setValue(DFRNCIA_CNCPTO_ANTCPO || 0);
         apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_ANTCPO').setValue( 0 || 0);
         apex.item('P'+pageId+'_DFRNCIA_CNCPTO_ANTCPO').setValue(DFRNCIA_CNCPTO_ANTCPO || 0);
    }

};

//Item que contiene el calulo real del concepto de sobretasa bomberil
function CNCPTO_DIFERENCIA_CNCPTO_SNCION (){ 
	//Si se requiere que el descuento de saldo a favor de sobretasa de seguridad no se reste a la sanción y aplique el de anticipo,
	//comentar la variable SLDO_FVR_CNCPTO_STSA_SGRD y habilitar la linea de la variable SLDO_FVR_CNCPTO_ANTCPO
	
    var SLDO_FVR_CNCPTO_ANTCPO    = parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_ANTCPO').getValue()) ?? 0;
	//var SLDO_FVR_CNCPTO_STSA_SGRD    = parseFloat(apex.item('P'+pageId+'_SLDO_FVR_CNCPTO_STSA_SGRD').getValue()) ?? 0;
    var CLCLO_NETO_SANCION      = parseFloat(apex.item('P'+pageId+'_CLCLO_NETO_SANCION').getValue()) ?? 0;
    var DIFERENCIA_CNCPTO_SNCION  = (CLCLO_NETO_SANCION  - SLDO_FVR_CNCPTO_ANTCPO);
	//var DIFERENCIA_CNCPTO_SNCION  = (CLCLO_NETO_SANCION  - SLDO_FVR_CNCPTO_STSA_SGRD);

    apex.item('P'+pageId+'_DIFERENCIA_CNCPTO_SNCION').setValue(DIFERENCIA_CNCPTO_SNCION || 0);
    if (DIFERENCIA_CNCPTO_SNCION < 0) { //Condición que valida el valor del concepto SOBRETASA DE SEGURIDAD y el saldo a favor del concepto SOBRETASA DE SEGURIDAD
        apex.item('P'+pageId+'_SANCION_SELECCIONADA').setValue(0 || 0);
    }else{
        apex.item('P'+pageId+'_SANCION_SELECCIONADA').setValue(DIFERENCIA_CNCPTO_SNCION || 0);    
    }

	CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO();
};


//Función que define el item del valor a pagar en banco
function validarValorBanco() {
    var clasificacion = parseFloat(apex.item('P' + pageId + '_CLASIFICACION').getValue()) ?? 0;
	
    var ttal_vlor_pgar = parseFloat(apex.item('P' + pageId + '_TOTAL_PAGAR_PAGO_VOLUNTARIO').getValue()) ?? 0;
    var vlro_pgar_bncos = 0; 
    if ([361, 363, 364, 365].includes(clasificacion)) {
        //apex.item('P' + pageId + '_CALCULO_VALOR_PAGAR_BANCOS')?.hide();
        apex.item('P' + pageId + '_VALOR_PAGAR_BANCOS').show();
		apex.item('P' + pageId + '_VALOR_PAGAR_BANCOS').setValue(ttal_vlor_pgar ?? 0);
		vlro_pgar_bncos = parseFloat(apex.item('P' + pageId + '_VALOR_PAGAR_BANCOS').getValue()) ?? 0;
		apex.item('P' + pageId + '_CALCULO_VALOR_PAGAR_BANCOS').setValue(vlro_pgar_bncos ?? 0);
    } else {
        //apex.item('P' + pageId + '_CALCULO_VALOR_PAGAR_BANCOS')?.hide();
        apex.item('P' + pageId + '_VALOR_PAGAR_BANCOS').hide();
        apex.item('P' + pageId + '_CALCULO_VALOR_PAGAR_BANCOS').setValue(ttal_vlor_pgar ?? 0);
    }
};

//Función para calular el valor del impuesto 
function calcularImpuesto() {    	
    apex.item('P'+pageId+'_VLOR_IPSTO').enable();
    var trfa = parseFloat(apex.item('P' + pageId + '_TARIFA').getValue().replace(',', '.')) || 0;
	var ingresosGravados = parseFloat(apex.item('P'+pageId+'_INGRESOS_GRAVADOS').getValue()) ?? 0;
    var calculoImpuesto = (trfa * ingresosGravados) / 1000;    
    apex.item('P'+pageId+'_VLOR_IPSTO').setValue(redondearAlMultiploDeMil(parseFloat(calculoImpuesto))|| 0); 
    apex.item('P'+pageId+'_VLOR_IPSTO').disable(); 
};
//Calculo diferencia pago IMPUESTO INDUSTRIA Y COMERCIO (Diferencia del concepto actual y el concepto anterior.)
//Valida la diferencia del pago entre el concepto actual y el concepto anterior
function CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO (){ //4777 - CÁLCULO CONCEPTO INDUSTRIA COMERCIO   
	
    var VALOR_CNCPTO_ANT_ICA         = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_INTRIA_CRCIO').getValue()) ?? 0;        //244.000
	var VLOR_CONCEPTO_ANT_AVS0S_TBLROS    = parseFloat(apex.item('P'+pageId+'_CLCLO_ANTERIOR_AVISOS_TBLRS').getValue()) ?? 0;
	var VLOR_CONCEPTO_ANT_STSA_BMRL       = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_STSA_BMRL').getValue()) ?? 0;
    var VLOR_CONCEPTO_ANT_SBRTSA_SGRDD       = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_STSA_SGRD').getValue()) ?? 0;
	var VLOR_CONCEPTO_ANT_ANTICIPO       = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_ANTICIPO').getValue()) ?? 0;


    var VALOR_CNCPTO_ICA             = parseFloat(apex.item('P'+pageId+'_CONCEPTO_INDUSTRIA_COMERCIO').getValue()) ?? 0;        //244.000
	var DIFERENCIA_CNCPTO_SNCION     = parseFloat(apex.item('P'+pageId+'_DIFERENCIA_CNCPTO_SNCION').getValue()) ?? 0;
	var CLCLO_SLDO_FVR_CNCPTO_SNCION = 0;
	var CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO = 0;
	var VLOR_CONCEPTO_ANT_AVS0S_TBLROS    = parseFloat(apex.item('P'+pageId+'_CLCLO_ANTERIOR_AVISOS_TBLRS').getValue()) ?? 0;
	var indicador_avisostablero      = apex.item('P'+pageId+'_AVISOS_TABLEROS').getValue(); // Consulta el valor del items ¿Avisos y tableros?
	
	var ttal_cncpto_antrior = VALOR_CNCPTO_ANT_ICA + VLOR_CONCEPTO_ANT_AVS0S_TBLROS + VLOR_CONCEPTO_ANT_STSA_BMRL 
							+ VLOR_CONCEPTO_ANT_SBRTSA_SGRDD + VLOR_CONCEPTO_ANT_ANTICIPO;
	
	if (DIFERENCIA_CNCPTO_SNCION < 0 ){
		CLCLO_SLDO_FVR_CNCPTO_SNCION = 	DIFERENCIA_CNCPTO_SNCION * (1 - 2);
	};
	
	//LINEA 618-623 COMENTADA POR MODIFICACION 29/03/2025
	/*if (indicador_avisostablero ==='S') {
        CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO  = (   VALOR_CNCPTO_ICA    -  VALOR_CNCPTO_ANT_ICA - CLCLO_SLDO_FVR_CNCPTO_SNCION);	
	}else{
		CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO  = (   VALOR_CNCPTO_ICA    -  VALOR_CNCPTO_ANT_ICA - CLCLO_SLDO_FVR_CNCPTO_SNCION - VLOR_CONCEPTO_ANT_AVS0S_TBLROS );
	}
    apex.item('P'+pageId+'_CLCLO_DFCIA_PGO_INTRIA_CMRCIO').setValue(CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO || 0);*/

	
    CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO  = (   VALOR_CNCPTO_ICA    -  ttal_cncpto_antrior );	
	
	
	if (CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO > 0 ){
		CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO  =  CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO - CLCLO_SLDO_FVR_CNCPTO_SNCION;
	}else{
		if (CLCLO_SLDO_FVR_CNCPTO_SNCION > 0) {			
			CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO = CLCLO_SLDO_FVR_CNCPTO_SNCION * (1 - 2);
		}
	}
	
	apex.item('P'+pageId+'_CLCLO_DFCIA_PGO_INTRIA_CMRCIO').setValue(CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO || 0);
    if (CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO < 0) { //Condicion que valida el valor del concepto ICA y el saldo a favor del concepto ICA
        //SETEAR         
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_INTRIA_CCIO').setValue((1 - 2) * CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO || 0);
         apex.item('P'+pageId+'_VALOR_PAGO_INDUSTRIA_COMERCIO').setValue(0 || 0); 
    }else{        
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_INTRIA_CCIO').setValue(0 || 0);
         apex.item('P'+pageId+'_VALOR_PAGO_INDUSTRIA_COMERCIO').setValue(CLCLO_DFRNCIA_PGO_INDSTRIA_CMRCIO || 0); 
    }
	
	CLCLO_DFRNCIA_PGO_AVISOS_TABLEROS();	
};
   

//Item que contiene el calulo real del concepto de avisos y tablero ( Calculo neto concepto IMPUESTO INDUSTRIA Y COMERCIO )
function CLCLO_DFRNCIA_PGO_AVISOS_TABLEROS(){
    var VLOR_CONCEPTO_ANT_AVS0S_TBLROS    = parseFloat(apex.item('P'+pageId+'_CLCLO_ANTERIOR_AVISOS_TBLRS').getValue()) ?? 0;
    var VLOR_CNCPTO_AVSOS_TBLROS          = parseFloat(apex.item('P'+pageId+'_CONCEPTO_AVISOS_TABLEROS').getValue()) ?? 0;
	var CLCLO_SLDO_FVR_PGO_INTRIA_CCIO    = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_INTRIA_CCIO').getValue()) ?? 0;
	var indicador_avisostablero      = apex.item('P'+pageId+'_AVISOS_TABLEROS').getValue(); // Consulta el valor del items ¿Avisos y tableros?
	var	DFRNCIA_PGO_AVISOS_TABLEROS	 = 0;
																																   
	//console.log("CALCULO DIFERENCIA PAGO AVISOS Y TABLEROS => " + DFRNCIA_PGO_AVISOS_TABLEROS );
	
	//LINEA 665-670 COMENTADA POR MODIFICACION 29/03/2025
	/*if (indicador_avisostablero ==='S') {
		DFRNCIA_PGO_AVISOS_TABLEROS  = ( VLOR_CNCPTO_AVSOS_TBLROS  - VLOR_CONCEPTO_ANT_AVS0S_TBLROS - CLCLO_SLDO_FVR_PGO_INTRIA_CCIO);
	}else{
		DFRNCIA_PGO_AVISOS_TABLEROS  = ( VLOR_CNCPTO_AVSOS_TBLROS  - CLCLO_SLDO_FVR_PGO_INTRIA_CCIO);
	}
    apex.item('P'+pageId+'_CLCLO_DFCIA_PGO_AVSS_TBLRS').setValue(DFRNCIA_PGO_AVISOS_TABLEROS || 0); */
	
	if (indicador_avisostablero ==='S') {
		DFRNCIA_PGO_AVISOS_TABLEROS  =  VLOR_CNCPTO_AVSOS_TBLROS ;
	}
	
	if (DFRNCIA_PGO_AVISOS_TABLEROS > 0 ){
		DFRNCIA_PGO_AVISOS_TABLEROS  =  DFRNCIA_PGO_AVISOS_TABLEROS - CLCLO_SLDO_FVR_PGO_INTRIA_CCIO;
	}else{
		DFRNCIA_PGO_AVISOS_TABLEROS  = CLCLO_SLDO_FVR_PGO_INTRIA_CCIO * (1 - 2);
	}
	
	apex.item('P'+pageId+'_CLCLO_DFCIA_PGO_AVSS_TBLRS').setValue(DFRNCIA_PGO_AVISOS_TABLEROS || 0); 
	
    if (DFRNCIA_PGO_AVISOS_TABLEROS < 0) { //Condición que valida el valor del concepto AVISOS Y TABLEROS y el saldo a favor del concepto ICA
        //SETEAR
         apex.item('P'+pageId+'_VLR_PAGO_AVISOS_TABLEROS').setValue(0 || 0);
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_AVSS_TBS').setValue((1 - 2) * DFRNCIA_PGO_AVISOS_TABLEROS || 0);
    }else{
         apex.item('P'+pageId+'_VLR_PAGO_AVISOS_TABLEROS').setValue( DFRNCIA_PGO_AVISOS_TABLEROS || 0); 
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_AVSS_TBS').setValue(0 || 0);
    }
	
	CLCLO_DFRNCIA_PGO_STSA_BMRL();
};



//Item que contiene el calulo real del concepto de avisos y tablero ( Calculo neto concepto IMPUESTO INDUSTRIA Y COMERCIO )
function CLCLO_DFRNCIA_PGO_STSA_BMRL(){
    var VLOR_CONCEPTO_ANT_STSA_BMRL       = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_STSA_BMRL').getValue()) ?? 0;
    var VLOR_CNCPTO_STSA_BMRL             = parseFloat(apex.item('P'+pageId+'_CNCPTO_SBRTSA_BMBRL').getValue()) ?? 0;
    var CLCLO_SLDO_FVR_PGO_AVSS_TBS       = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_AVSS_TBS').getValue()) ?? 0;
	
	//LINEA 708-709 COMENTADA POR MODIFICACION 29/03/2025
	//var CLCLO_DFRNCIA_PGO_STSA_BMRL       = ( VLOR_CNCPTO_STSA_BMRL  - VLOR_CONCEPTO_ANT_STSA_BMRL - CLCLO_SLDO_FVR_PGO_AVSS_TBS);
    
	var CLCLO_DFRNCIA_PGO_STSA_BMRL       = ( VLOR_CNCPTO_STSA_BMRL );
	
	if (CLCLO_DFRNCIA_PGO_STSA_BMRL > 0 ){
		CLCLO_DFRNCIA_PGO_STSA_BMRL  =  CLCLO_DFRNCIA_PGO_STSA_BMRL - CLCLO_SLDO_FVR_PGO_AVSS_TBS;
	}else{
		CLCLO_DFRNCIA_PGO_STSA_BMRL  = CLCLO_SLDO_FVR_PGO_AVSS_TBS * (1 - 2);
	}
	apex.item('P'+pageId+'_CLCLO_DIF_PGO_STSA_BMRL').setValue(CLCLO_DFRNCIA_PGO_STSA_BMRL || 0);
	

    if (CLCLO_DFRNCIA_PGO_STSA_BMRL < 0) { //Condición que valida el valor del concepto AVISOS Y TABLEROS y el saldo a favor del concepto ICA
        //SETEAR
         apex.item('P'+pageId+'_CLCLO_VLR_PGO_STSA_BMRL').setValue(0 || 0);
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_BMRL').setValue((1 - 2) * CLCLO_DFRNCIA_PGO_STSA_BMRL || 0);
    }else{
         apex.item('P'+pageId+'_CLCLO_VLR_PGO_STSA_BMRL').setValue( CLCLO_DFRNCIA_PGO_STSA_BMRL || 0); 
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_BMRL').setValue(0 || 0);
    }
	
	CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD();
};

function CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD(){
    var VLOR_CONCEPTO_ANT_SBRTSA_SGRDD       = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_STSA_SGRD').getValue()) ?? 0;
    var VLOR_CNCPTO_SBRTSA_SGRDD             = parseFloat(apex.item('P'+pageId+'_CNCPTO_SBRTSA_SGRDD').getValue()) ?? 0;
    var CLCLO_SLDO_FVR_PGO_STSA_BMRL      = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_BMRL').getValue()) ?? 0;

	//LINEA 741-742 COMENTADA POR MODIFICACION 29/03/2025
	//var CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD       = ( VLOR_CNCPTO_SBRTSA_SGRDD  - VLOR_CONCEPTO_ANT_SBRTSA_SGRDD - CLCLO_SLDO_FVR_PGO_STSA_BMRL);
    
	var CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD       = ( VLOR_CNCPTO_SBRTSA_SGRDD  );
	
	if (CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD > 0 ){
		CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD  =  CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD - CLCLO_SLDO_FVR_PGO_STSA_BMRL;
	}else{
		CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD  = CLCLO_SLDO_FVR_PGO_STSA_BMRL * (1 - 2);
	}
	
	apex.item('P'+pageId+'_CLCLO_DIF_PGO_STSA_SGRD').setValue(CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD || 0);
	
    if (CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD < 0) { //Condición que valida el valor del concepto AVISOS Y TABLEROS y el saldo a favor del concepto ICA
        //SETEAR
         apex.item('P'+pageId+'_CALCULO_PGO_STSA_SGRD').setValue(0 || 0);
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_SGRD').setValue((1 - 2) * CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD || 0);
    }else{
         apex.item('P'+pageId+'_CALCULO_PGO_STSA_SGRD').setValue( CLCLO_DFRNCIA_PGO_SBRTSA_SGRDD || 0); 
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_SGRD').setValue(0 || 0);
    }
	 /*Sí requerie calcular el valor pago de sanción y aplicar el saldo a favor de sobreta seguridad a la sanción habilitela 
	 función CLCLO_DFRNCIA_PGO_SNCION y desahbilite la funcion CLCLO_DFRNCIA_PGO_ANTICIPO*/
	//CLCLO_DFRNCIA_PGO_SNCION();
	
	/*Sí requerie calcular el valor pago de sanción y aplicar el saldo a favor de sobreta seguridad a la sanción habilitela 
	 función CLCLO_DFRNCIA_PGO_ANTICIPO y desahbilite la funcion CLCLO_DFRNCIA_PGO_SNCION*/
	CLCLO_DFRNCIA_PGO_ANTICIPO();

};

//Item que contiene el calulo real del concepto de avisos y tablero ( Calculo neto concepto IMPUESTO INDUSTRIA Y COMERCIO )
function CLCLO_DFRNCIA_PGO_ANTICIPO(){
	var VLOR_CONCEPTO_ANT_ANTICIPO       = parseFloat(apex.item('P'+pageId+'_CLCLO_CNCPTO_ANT_ANTICIPO').getValue()) ?? 0;
    var VLOR_CNCPTO_ANTICIPO             = parseFloat(apex.item('P'+pageId+'_VALOR_CONCEPTO_ANTICIPO').getValue()) ?? 0;
    var CLCLO_SLDO_FVR_PGO_STSA_SGRD     = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_SGRD').getValue()) ?? 0;
	
	//LINEA 781-782 COMENTADA POR MODIFICACION 29/03/2025
	//var CLCLO_DFRNCIA_PGO_ANTICIPO       = ( VLOR_CNCPTO_ANTICIPO  - VLOR_CONCEPTO_ANT_ANTICIPO - CLCLO_SLDO_FVR_PGO_STSA_SGRD);
    
	var CLCLO_DFRNCIA_PGO_ANTICIPO       = ( VLOR_CNCPTO_ANTICIPO );

	
	if (CLCLO_DFRNCIA_PGO_ANTICIPO > 0 ){
		CLCLO_DFRNCIA_PGO_ANTICIPO  =  CLCLO_DFRNCIA_PGO_ANTICIPO - CLCLO_SLDO_FVR_PGO_STSA_SGRD;
	}else{
		CLCLO_DFRNCIA_PGO_ANTICIPO  = CLCLO_SLDO_FVR_PGO_STSA_SGRD * (1 - 2);
	}
	apex.item('P'+pageId+'_CLCLO_DIF_PGO_ANTICIPO').setValue(CLCLO_DFRNCIA_PGO_ANTICIPO || 0);
	
    if (CLCLO_DFRNCIA_PGO_ANTICIPO < 0) { //Condición que valida el valor del concepto AVISOS Y TABLEROS y el saldo a favor del concepto ICA
        //SETEAR
         apex.item('P'+pageId+'_CALCULO_PGO_ANTICIPO').setValue(0 || 0);
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_ANTICIPO').setValue((1 - 2) * CLCLO_DFRNCIA_PGO_ANTICIPO || 0);
    }else{
         apex.item('P'+pageId+'_CALCULO_PGO_ANTICIPO').setValue( CLCLO_DFRNCIA_PGO_ANTICIPO || 0); 
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_ANTICIPO').setValue(0 || 0);
    }
	
	CLCLO_DFRNCIA_PGO_SNCION();
};

//Item que contiene el calulo real del concepto de avisos y tablero ( Calculo neto concepto IMPUESTO INDUSTRIA Y COMERCIO )
function CLCLO_DFRNCIA_PGO_SNCION(){
	var SANCION_SELECCIONADA  			  = parseFloat(apex.item('P'+pageId+'_SANCION_SELECCIONADA').getValue()) ?? 0;
   // var CLCLO_SLDO_FVR_PGO_STSA_SGRD      = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_STSA_SGRD').getValue()) ?? 0; //Habilitar si se aplicará el valor saldo a favor pago de sobretasa de seguridad a sanción 
      var CLCLO_SLDO_FVR_PGO_ANTICIPO      = parseFloat(apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_ANTICIPO').getValue()) ?? 0; //Habilitar si se aplicará el valor saldo a favor pago de anticipo a sanción 

	//var CLCLO_DFRNCIA_PGO_SNCION       = ( SANCION_SELECCIONADA  - CLCLO_SLDO_FVR_PGO_STSA_SGRD);
	var CLCLO_DFRNCIA_PGO_SNCION       = ( SANCION_SELECCIONADA  - CLCLO_SLDO_FVR_PGO_ANTICIPO);
	
	
	
    apex.item('P'+pageId+'_CALCULO_DFRNCIA_PGO_SNCION').setValue(CLCLO_DFRNCIA_PGO_SNCION || 0); 

     if (CLCLO_DFRNCIA_PGO_SNCION < 0) { //Condición que valida el valor del concepto AVISOS Y TABLEROS y el saldo a favor del concepto ICA
        //SETEAR
		 apex.item('P'+pageId+'_TOTAL_SALDO_FAVOR').setValue((1 - 2) *  CLCLO_DFRNCIA_PGO_SNCION || 0);
		 
		 apex.item('P'+pageId+'_VALOR_CONCEPTO_SANCION').setValue(0 || 0);
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_SNCION').setValue((1 - 2) * CLCLO_DFRNCIA_PGO_SNCION || 0);
    }else{
		 apex.item('P'+pageId+'_TOTAL_SALDO_FAVOR').setValue(0 || 0);
         apex.item('P'+pageId+'_VALOR_CONCEPTO_SANCION').setValue( CLCLO_DFRNCIA_PGO_SNCION || 0); 
         apex.item('P'+pageId+'_CLCLO_SLDO_FVR_PGO_SNCION').setValue(0 || 0);
    }

};

async function calculoConcepto(){
    //Crea el json con los valores a calcular interes, descuento capital e interes.
    //El json queda guardado con en local storage y en el item P'+pageId+'_JSON_ITEM
    crearJSON();
    crearJSONSANCION();
    combinarJson();
    //Hace el llamado al callback ajax_calculo_item, el cual procesa el json guardado en el item P'+pageId+'_JSON_ITEM para realizar los calculos de los conceptos y retornar un json con los nuevos calculos a setear.
    calculo_item();
};

function calculoValorPago (){    
    var CALCULO_TOTAL_SALDO_CARGO = parseFloat(apex.item('P' + pageId + '_CALCULO_TOTAL_SALDO_CARGO').getValue()) || 0;    
    var VALOR_PAGO_ICA = parseFloat(apex.item('P' + pageId + '_VALOR_PAGO_INDUSTRIA_COMERCIO').getValue()) || 0;
    var VALOR_PAGO_AVISOSTABLERO = parseFloat(apex.item('P' + pageId + '_VLR_PAGO_AVISOS_TABLEROS').getValue()) || 0; 
    var VALOR_PAGO_STSABMRL = parseFloat(apex.item('P' + pageId + '_CLCLO_VLR_PGO_STSA_BMRL').getValue()) || 0;  
    var VALOR_PAGO_STSASGRD = parseFloat(apex.item('P' + pageId + '_CALCULO_PGO_STSA_SGRD').getValue()) || 0; 
    var VALOR_PAGO_ANTICIPO = parseFloat(apex.item('P' + pageId + '_CALCULO_PGO_ANTICIPO').getValue()) || 0;  	
    var VALOR_PAGO_SANCION  = parseFloat(apex.item('P' + pageId + '_VALOR_CONCEPTO_SANCION').getValue()) || 0;    

    // ITEMS DE DESCUENTO CAPITAL 
    var CALCULO_DSCNTO_INTRIA_CMRCIO = parseFloat(apex.item('P' + pageId + '_CALCULO_DSCNTO_INTRIA_CMRCIO').getValue()) || 0;   // descuento capital ICA
    var CLCLO_DSCNTO_AVSS_TBLRS = parseFloat(apex.item('P' + pageId + '_CLCLO_DSCNTO_AVSS_TBLRS').getValue()) || 0;   // descuento capital AVISO Y TABLERO 
    var CLCLO_DSCNTO_STSA_BMRL = parseFloat(apex.item('P' + pageId + '_CLCLO_DSCNTO_STSA_BMRL').getValue()) || 0;   // descuento capital SOBRETASA BOMBERIL
	var CLCLO_DESCUENTO_SANCION = parseFloat(apex.item('P' + pageId + '_CLCLO_DESCUENTO_SANCION').getValue()) || 0;   // descuento SANCIÓN

    // calculo items pago declaración anterior
    var VALOR_CNCPTO_ANT_ICA = parseFloat(apex.item('P' + pageId + '_CLCLO_CNCPTO_ANT_INTRIA_CRCIO').getValue()) || 0;
    var VLOR_CONCEPTO_ANT_AVS0S_TBLROS = parseFloat(apex.item('P' + pageId + '_CLCLO_ANTERIOR_AVISOS_TBLRS').getValue()) || 0;
    var VLOR_CONCEPTO_ANT_STSA_BMRL = parseFloat(apex.item('P' + pageId + '_CLCLO_CNCPTO_ANT_STSA_BMRL').getValue()) || 0;
    var VLOR_CONCEPTO_ANT_SBRTSA_SGRDD = parseFloat(apex.item('P' + pageId + '_CLCLO_CNCPTO_ANT_STSA_SGRD').getValue()) || 0;

    var vlor_pgo_cnpto_ant = VALOR_CNCPTO_ANT_ICA + VLOR_CONCEPTO_ANT_AVS0S_TBLROS + VLOR_CONCEPTO_ANT_STSA_BMRL + VLOR_CONCEPTO_ANT_SBRTSA_SGRDD;
    
	var total_descuento_capital = CALCULO_DSCNTO_INTRIA_CMRCIO + CLCLO_DSCNTO_AVSS_TBLRS + CLCLO_DSCNTO_STSA_BMRL + CLCLO_DESCUENTO_SANCION;
    
	var CLCLO_SLDO_FVR_PGO_SNCION = parseFloat(apex.item('P' + pageId + '_CLCLO_SLDO_FVR_PGO_SNCION').getValue()) || 0;    
    var VALOR_APAGAR = VALOR_PAGO_ICA + VALOR_PAGO_AVISOSTABLERO + VALOR_PAGO_STSABMRL + VALOR_PAGO_STSASGRD + VALOR_PAGO_ANTICIPO + VALOR_PAGO_SANCION - total_descuento_capital;

    /*if (CLCLO_SLDO_FVR_PGO_SNCION > 0) {
        apex.item('P' + pageId + '_VALOR_PAGAR').setValue(0);  
        apex.item('P' + pageId + '_INTERESES_MORA').setValue(0);  
    } else {*/
        if (VALOR_APAGAR <= 0) {
            apex.item('P' + pageId + '_VALOR_PAGAR').setValue(0);   
            apex.item('P' + pageId + '_INTERESES_MORA').setValue(0);
        } else {
           // if (CLCLO_SLDO_FVR_PGO_SNCION > 0) {
                if (VALOR_APAGAR >= 0) {
                    //apex.item('P' + pageId + '_VALOR_PAGAR').setValue(VALOR_APAGAR - CLCLO_SLDO_FVR_PGO_SNCION); 
                    apex.item('P' + pageId + '_VALOR_PAGAR').setValue(VALOR_APAGAR); 
                    calculoInteres();
                } else {
                    apex.item('P' + pageId + '_VALOR_PAGAR').setValue(0);
                }
            /*} else {
                apex.item('P' + pageId + '_VALOR_PAGAR').setValue(VALOR_APAGAR);
                calculoInteres();
            }*/
        }
    //}
    calcularItem38(); // Función que calcula el valor del item38
}


function calculoInteres(){   
    var CALCULO_INTRSS_INTRIA_CMRCIO  = parseFloat(apex.item('P'+pageId+'_CALCULO_INTRSS_INTRIA_CMRCIO').getValue()) ?? 0;
    var CLCLO_INTRSS_AVSS_TBLRS       = parseFloat(apex.item('P'+pageId+'_CLCLO_INTRSS_AVSS_TBLRS').getValue()) || 0;
    var CLCLO_INTRSES_STSA_BMRL       = parseFloat(apex.item('P'+pageId+'_CLCLO_INTRSES_STSA_BMRL').getValue()) ?? 0;
    var CALCULO_INTERES_ANTICIPO      = parseFloat(apex.item('P'+pageId+'_CALCULO_INTERES_ANTICIPO').getValue()) ?? 0;  
    var INTERESES_MORA_PGO_ANTERIOR      = parseFloat(apex.item('P'+pageId+'_INTERESES_MORA_PGO_ANTERIOR').getValue()) || 0;
     //ITEMS DE DESCUENTO INTERES 
    var CLCLO_DSCNTO_INT_INTRIA_CRCIO = parseFloat(apex.item('P'+pageId+'_CLCLO_DSCNTO_INT_INTRIA_CRCIO').getValue()) ?? 0;  //descuento interes ICA
    var CLCLO_DSCNTO_INT_AVSS_TBS     = parseFloat(apex.item('P'+pageId+'_CLCLO_DSCNTO_INT_AVSS_TBS').getValue()) ?? 0;      //descuento interes AVISO Y TABLERO
    var CLCLO_DSCNTO_INT_STSA_BMRL    = parseFloat(apex.item('P'+pageId+'_CLCLO_DSCNTO_INT_STSA_BMRL').getValue()) ?? 0;     //descuento interes SOBRETASA BOMBERIL  
	var CLCLO_DSCNTO_INT_ANTICIPO     = parseFloat(apex.item('P'+pageId+'_CLCLO_DSCNTO_INT_ANTICIPO').getValue()) ?? 0;     //descuento interes ANTICIPO 
    var total_descuento_interes       = CLCLO_DSCNTO_INT_INTRIA_CRCIO +  CLCLO_DSCNTO_INT_AVSS_TBS + CLCLO_DSCNTO_INT_STSA_BMRL + CLCLO_DSCNTO_INT_ANTICIPO;    
	//ITEMS DESCUENTO INTERES anterior	
	var CLCLO_DSCNTO_INT_INTRIA_CRCIO_ANT = parseFloat(apex.item('P'+pageId+'_DSCNTO_INT_INTRIA_CRCIO,').getValue()) ?? 0;  //descuento interes ICA anterior
    var CLCLO_DSCNTO_INT_AVSS_TBS_ANT     = parseFloat(apex.item('P'+pageId+'_DSCNTO_INT_AVSS_TBS,').getValue()) ?? 0;      //descuento interes AVISO Y TABLERO anterior
    var CLCLO_DSCNTO_INT_STSA_BMRL_ANT    = parseFloat(apex.item('P'+pageId+'_DSCNTO_INT_STSA_BMRL').getValue()) ?? 0;     //desc anterior
	/* var INTERESES_MORA                    = redondearAlMultiploDeMilSuperior(CALCULO_INTRSS_INTRIA_CMRCIO + CLCLO_INTRSS_AVSS_TBLRS + CLCLO_INTRSES_STSA_BMRL + 
																		 CALCULO_INTERES_ANTICIPO - total_descuento_interes - INTERESES_MORA_PGO_ANTERIOR);*/
	var INTERESES_MORA                = CALCULO_INTRSS_INTRIA_CMRCIO + CLCLO_INTRSS_AVSS_TBLRS + CLCLO_INTRSES_STSA_BMRL + 
																		 CALCULO_INTERES_ANTICIPO - total_descuento_interes;

	if ( INTERESES_MORA > 0  ){
              apex.item('P'+pageId+'_INTERESES_MORA').setValue(INTERESES_MORA || 0);
	}else{
		  apex.item('P'+pageId+'_INTERESES_MORA').setValue(0);
	}       
 };
 
function calcularItem38(){  //38. TOTAL A PAGAR (RENGLÓN 35-36+37)
     var item35      = parseFloat(apex.item('P'+pageId+'_VALOR_PAGAR').getValue()) ?? 0 ;
     var item36      = parseFloat(apex.item('P'+pageId+'_DESCUENTO_PRONTO_PAGO').getValue()) ?? 0;
     var item37      = parseFloat(apex.item('P'+pageId+'_INTERESES_MORA').getValue()) ?? 0; 
     var totalApagar = (item35 - item36 + item37);
      apex.item('P'+pageId+'_TOTAL_PAGAR').setValue(totalApagar || 0);   
}

/*function validarItemPagarBanco(){
    var VALOR_PAGAR_BANCOS = parseFloat(apex.item('P'+pageId+'_VALOR_PAGAR_BANCOS').getValue()) ?? 0;
    var TOTAL_PAGAR_PAGO_VOLUNTARIO = parseFloat(apex.item('P'+pageId+'_TOTAL_PAGAR_PAGO_VOLUNTARIO').getValue()) ?? 0;
    
    if (  VALOR_PAGAR_BANCOS  > TOTAL_PAGAR_PAGO_VOLUNTARIO ) {
        apex.item('P'+pageId+'_VALOR_PAGAR_BANCOS').setValue( TOTAL_PAGAR_PAGO_VOLUNTARIO);
    } 
}*/


function buildJsonActividadesEstampilla() {
    var region = apex.region('actividad');
    if(region) {
        var view    = region.widget().interactiveGrid("getViews", "grid");
        var model   = view.model;
        var records = model._data;
        let contadorFLA = 0;

        var jsonactividad = records.map((actividad) => {
            contadorFLA++;
            return {
                "ID_DCLRCNS_ESQMA_TRFA" : (model.getValue(actividad, "IDNTFCCION") || {}).v,
                "DSCRPCION"             : model.getValue(actividad, "DSCRPCION"),
                "VLOR_IGRSOS_GRVDOS"    : model.getValue(actividad, "INGRSS_ORDNRIOS") || 0,
                "INGRSS_ACTVDAD"        : model.getValue(actividad, "INGRSS_ACTVDAD") || 0,
                "INGRSS_GRVBLE"         : model.getValue(actividad, "INGRSS_GRVBLE")|| 0,
                "TRFA"                  : model.getValue(actividad, "TRFA"),
                "VLOR_IPSTO"            : model.getValue(actividad, "VLOR_ESTMPLLA") || 0,
                "FLA"                   : contadorFLA
            };
        }).filter(f => f.TRFA !== '' && f.TRFA > '0');

        $s('P'+pageId+'_JSON_ACTVDDES', JSON.stringify(jsonactividad));
        localStorage.setItem('JSON_ACTVIDADES', JSON.stringify(jsonactividad));
    }
}
