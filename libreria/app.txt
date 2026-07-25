//let jsonDeclaracion = [], jsonConfiguraciones = {};

var formularioDeclaracion = (function () {
  "use strict"; //Modo estricto, ejemplo: no es posible utilizar variables no declaradas
  const scriptVersion = "1.0";
  let jsonDeclaracion = [],
    jsonConfiguraciones = {},
    contadorCambios = 0,
    expresionRegular = "(?:(?:(?:(?:CON)|(?:DIST)|(?:SUM)|(?:FMI)|(?:MAX))RGN[1-9][0-9]*ATR[1-9][0-9]*)|(?:RGN[1-9][0-9]*ATR[1-9][0-9]*FLA(?:(?:[1-9][0-9]*)|X)))";

  /**
   * Inicializacion del selector de jQuery para expresiones regulares
   */
  jQuery.expr[':'].regex = function (elem, index, match) {
    var matchParams = match[3].split(','),
      validLabels = /^(data|css):/,
      attr = {
        method: matchParams[0].match(validLabels) ?
          matchParams[0].split(':')[0] : 'attr',
        property: matchParams.shift().replace(validLabels, '')
      },
      regexFlags = 'ig',
      regex = new RegExp(matchParams.join('').replace(/^\s+|\s+$/g, ''), regexFlags);
    return regex.test(jQuery(elem)[attr.method](attr.property));
  }

  //Funciones privadas

  /*------------------Utilidades------------------------*/
  function ejecutarProcesoAjax2(params) {
    return $.post(jsonConfiguraciones.urlServicio, params);
  }

  function mostrarMensajeError(mensaje, arreglo) {
    arreglo = arreglo || [
      {
        type: "error",
        location: "page",
        message: mensaje,
        unsafe: false
      }
    ];
    apex.message.clearErrors();
    apex.message.showErrors(arreglo);
  }

  function init() {
    $(".input-formulario").unbind("change");
    $(".input-formulario").on("change", function (e) {
      aplicar(e.target);
    });

    $(".input-formulario").on("blur", async function (e) {
      $(e.target).val(quitarMascara(e.target));
      await aplicarMascara(e.target, $(e.target).val());
    });


    $(".input-formulario").on("focus", function (e) {
      $(e.target).val(quitarMascara(e.target));
    });

    /*$(".select2-input-formulario").select2({
      placeholder: "Seleccione",
      allowClear: true,
      language: {
        noResults: function () {
          return "No se han encontrado resultados";
        }
      },
      escapeMarkup: function (markup) {
        return markup;
      }
    });*/

    /*$(".tooltip").tooltipster({
      theme: "tooltipster-light",
      animation: "fade",
      delay: 100
    });*/
  }

  function aplicar(e, valorGestion) {
    valorGestion = valorGestion || false;
    return new Promise(async function (resolve, reject) {
      //let id = $(e).attr("id");
      let id = e.id;

      await aplicarCambiosItem(id);

      if (!valorGestion) {
        /*JSON de gestion*/
        await actualizarJSON(id);

        /*Origen*/
        await validarDependencias(id);
        //await validarOrigenCalculos(id);
        //await validarOrigenSQL(id);
        //await consultarListaValores(id);
        //await validarCondicionesItem(id);//Origen
      } else {
        /*Condicion*/
        if (jsonConfiguraciones.aplicaRestricciones === "Y") {
          await validarCondicionesItem(id);
        }
      }
      resolve(true);
    });
  }

  async function aplicarCambiosItem(id) {
    new Promise(async function (resolve, reject) {
      let elemento = document.getElementById(id);
      if (!elemento.value) {
        await gestionarValorPorDefecto([elemento]);
      }
      //Se valida el evento
      //$(elemento).val(quitarMascara("#" + id));
      let idAtributo = id.match(new RegExp("ATR[0-9]+"))[0].match(new RegExp("[0-9]+"))[0];
      var listaPropiedades = buscarAtributo(jsonDeclaracion.REGIONES, idAtributo).LSTA_PRPDDES;
      if (listaPropiedades) {
        listaPropiedades.forEach(function (propiedad) {
          if (propiedad.EVNTO == "onchange") {
            var fnc = eval(propiedad.FNCION_PRPDAD);
            elemento.value = quitarMascara("#" + id);
            fnc({ target: elemento });
            aplicarMascara(elemento, elemento.value);
          }
        });
      }
      resolve(true);
    })
  }

  function validarDependencias(id) {
    new Promise(async function (resolve, reject) {
      let elementos = await buscarDependencias(id);
      for await (let elemento of elementos) {
        if (elemento.tipo == "OC") {
          await validarOrigenCalculo(elemento.id);
        } else if (elemento.tipo == "OS") {
          await validarOrigenSQ2(elemento.id);
        } else if (elemento.tipo == "LV") {
          await consultarListaValores2(elemento.id);
        } else if (elemento.tipo == "CN") {
          let fila = (id.match(new RegExp('FLA[0-9]+'))[0]).substring(3);
          await validarCondicion(elemento.id, id, fila);//Origen
        }
      }
      resolve(true);
    });
  }

  function buscarDependencias(id) {
    return new Promise(async function (resolve, reject) {
      //Origen
      let elementos = (Array.from(document.querySelectorAll('[data-tporgen="C"].input-formulario')).filter(function (item) {
        return validarIdExpresion(id, item.getAttribute("data-orgen"), item.id);
      })).map(function (item) {
        return {
          "tipo": "OC",
          "id": item.id + ""
        }
      });
      //Origen SQL
      elementos = elementos.concat((Array.from(document.querySelectorAll('[data-tporgen="S"].input-formulario, [data-tporgen="F"].input-formulario')).filter(function (item) {
        return validarIdExpresion(id, item.getAttribute("data-orgen"), item.id);
      })).map(function (item) {
        return {
          "tipo": "OS",
          "id": item.id + ""
        }
      }));
      //Listas de valores
      elementos = elementos.concat((Array.from(document.querySelectorAll('[data-orgnlstasql].input-formulario')).filter(function (item) {
        return validarIdExpresion(id, item.getAttribute("data-orgnlstasql"), item.id);
      })).map(function (item) {
        return {
          "tipo": "LV",
          "id": item.id + ""
        }
      }));

      elementos.find(function (elemento) { return elemento.id == id }) ? reject(null) : null;

      for await (let elemento of elementos) {
        elementos = elementos.concat(await buscarDependencias(elemento.id));
      }

      if (jsonDeclaracion.CONDICIONES) {
        let condiciones = jsonDeclaracion.CONDICIONES.filter(function (condicion) {
          let tipoOrigen = ["C", "F", "S","N"];
          return (
            (validarIdExpresion(id, condicion.VLOR1, id) &&
              tipoOrigen.includes(condicion.TPO_VLOR1)) ||
            (validarIdExpresion(id, condicion.VLOR2, id) &&
              tipoOrigen.includes(condicion.TPO_VLOR2)) ||
            (validarIdExpresion(id, condicion.VLOR3, id) &&
              tipoOrigen.includes(condicion.TPO_VLOR3))
          );
        });

        condiciones = condiciones.map(function (condicion) {
          return {
            "tipo": "CN",
            "id": condicion.ID_FRMLRIO_CNDCION + ""
          }
        });

        elementos = elementos.concat(condiciones);
      }

      elementos = elementos.filter(function (v, i) {
        return (elementos.map((velemento) => velemento.id)).lastIndexOf(v.id) === i;
      });

      resolve(elementos);
    })
  }

  async function obtenerFormulario(defaults) {
    jsonConfiguraciones = defaults;
    let $waitPopup = apex.widget.waitPopup();
    try {
      /*var data = await ejecutarProcesoAjax({
        f01: "getFormulario"
      });*/

      var data = await ejecutarProcesoAjax2({
        p_accion: "getFormulario",
        p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
        p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
        p_indcdor_fsclzcion: jsonConfiguraciones["indicadorFiscalizacion"] == "Y" ? "S" : "N",
        p_id_dclrcion: jsonConfiguraciones["idDeclaracion"],
        p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"]
      });
      if (data.o_cdgo_rspsta != 0) {
        mostrarMensajeError(data.o_mnsje_rspsta);
      } else {
        jsonDeclaracion = JSON.parse(data.o_json_formulario);
        await generarFormulario();//Genera el formulario

        if (jsonDeclaracion.VALORES_GESTION) {//Los valores de gestionados son agregados a cada item
          for await (let valorGestion of jsonDeclaracion.VALORES_GESTION) {
            if (valorGestion.ID) {
              if (document.getElementById(valorGestion.ID)) {
                await aplicarMascara("#" + valorGestion.ID, valorGestion.OLD);
              } else {
                var region = await consultarRegion(jsonDeclaracion.REGIONES, valorGestion.ID_FRMLRIO_RGION);
                await generarFila(valorGestion.FLA, region, valorGestion.ID_FRMLRIO_RGION);
                await aplicarMascara("#" + valorGestion.ID, valorGestion.OLD);
              }
              await aplicar(document.getElementById(valorGestion.ID), true);
              //await aplicar($("#" + valorGestion.ID), true);
            }
          }
        }
        else {
          //Obtenemos los atributos que el origen es de tipo S-SQL y que no tengan ninguna dependencia
          /*for await (let atributo of Array.from($('.input-formulario')).filter(function (a) { return a.getAttribute('data-tporgen') == 'S' && !a.getAttribute('data-orgen') })) {
            await validarOrigenSQLUnico((atributo.id));
            /*JSON de gestion*/
          /*  await actualizarJSON(atributo.id);
          }

          if (jsonDeclaracion.CONDICIONES) {
            await validarCondiciones(jsonDeclaracion.CONDICIONES);
          }*/
		  console.log('Se trasladó a la funcion "calcularAtributosDeclaracion"');
        }

        //Se aniaden los formatos del datapicker para el item de fecha de presentación
        $('[data-tpovlor=FCH]').each(function (i, v) {
          $(v).datepicker({ dateFormat: "dd/mm/yy", minDate: 0 });
          $(v).datepicker('option', 'maxDate', -1);
        });
		
		$('[data-tpovlor=FCM]').each(function (i, v) {
			$(v).datepicker({ dateFormat: "dd/mm/yy", minDate: new Date(2000, 0, 1) });
          $(v).datepicker('option', 'maxDate', -1);
        });
        //init();
      }
    } catch (error) {
      console.log(error);
    } finally {
      $waitPopup.remove();
    }
  }

  function filtrarOrigenesDependientes(identificacion, arrayElementos) {
    let idAtributo = identificacion.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*"))[0];
    let fila = identificacion.match(new RegExp("FLA[1-9][0-9]*"))[0].substring(3);
    arrayElementos = arrayElementos.filter(function (elemento) {
      return new RegExp("(?:(?:" + identificacion + ")|(?:(?:(?:CON)|(?:DIST)|(?:SUM)|(?:FMI)|(?:MAX))" + idAtributo + "))").test(elemento.getAttribute("data-orgen")) ||
        (new RegExp(idAtributo + "FLAX").test(elemento.getAttribute("data-orgen")) && fila == elemento.id.match(new RegExp("FLA[1-9][0-9]*"))[0].substring(3));
    });

    return arrayElementos;
  }

  function validarIdExpresion(id, expresion, idElementoBusqueda) {
    let idAtributo = id.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*"))[0];
    let fila = id.match(new RegExp("FLA[1-9][0-9]*"))[0].substring(3);
    return new RegExp("(?:(?:" + id + ")|(?:(?:(?:CON)|(?:DIST)|(?:SUM)|(?:FMI)|(?:MAX))" + idAtributo + "))").test(expresion) ||
      (new RegExp(idAtributo + "FLAX").test(expresion) && fila == idElementoBusqueda.match(new RegExp("FLA[1-9][0-9]*"))[0].substring(3));
  }

  function contarFilas(idRegion, numeroMaxFilas) {
    var idRegionFila = "RGN" + idRegion + "FLA";
    var conteoFilaRegion = Array.from(document.querySelectorAll("tr[id*=" + idRegionFila + "]")).length;
    return conteoFilaRegion >= numeroMaxFilas ? "S" : "N";
  }

  function consultarRegion(regiones, idRegion) {
    return new Promise(async function (resolve, reject) {
      for (let i = 0; i < regiones.length; i++) {
        if (regiones[i].ID_FRMLRIO_RGION == idRegion) {
          resolve(regiones[i]);
        } else if (regiones[i].SUBREGIONES) {
          var subRegiones = await consultarRegion(regiones[i].SUBREGIONES, idRegion);
          if (subRegiones) {
            resolve(subRegiones);
          }
        }
      }
      resolve(null);
    });
  }

  function validarOrigenCalculos(id) {
    return new Promise(async function (resolve, reject) {
      let elementos = Array.from(document.querySelectorAll('[data-tporgen="C"]')).filter(function (item) {
        return validarIdExpresion(id, item.getAttribute("data-orgen"), item.id);
      });

      for await (let valueE of elementos) {
        var dataOrigen = valueE.getAttribute("data-orgen");
        if (new RegExp(expresionRegular).test(dataOrigen)) {
          dataOrigen = await remplazarExpresion(dataOrigen, valueE.getAttribute("data-fila"));
        }
        await aplicarMascara(valueE, eval(dataOrigen));
        await aplicar(valueE);
      }
      resolve(true);
    });
  }

  function validarOrigenCalculo(id) {
    return new Promise(async function (resolve, reject) {
      let elemento = document.getElementById(id);
      let dataOrigen = elemento.getAttribute("data-orgen");
      if (new RegExp(expresionRegular).test(dataOrigen)) {
        dataOrigen = await remplazarExpresion(dataOrigen, elemento.getAttribute("data-fila"));
      }
      await aplicarMascara(elemento, eval(dataOrigen));
      await aplicarCambiosItem(id);
      resolve(true);
    });
  }

  function remplazarExpresion(expresion, fila) {
    return new Promise(async function (resolve, reject) {
      while (new RegExp(expresionRegular).test(expresion)) {
        var vExpresion;
        /*SUM*/
        vExpresion = expresion.match(new RegExp("SUMRGN[1-9][0-9]*ATR[1-9][0-9]*"));
        if (vExpresion) {
          for await (let valueS of vExpresion) {
            expresion = expresion.replace(valueS, await remplazarExpresionSuma(valueS) + "");
          };
        }
        /*CON*/
        vExpresion = expresion.match(new RegExp("CONRGN[1-9][0-9]*ATR[1-9][0-9]*"));
        if (vExpresion) {
          vExpresion.forEach(function (valueS) {
            expresion = expresion.replace(valueS, remplazarExpresionCon(valueS) + "");
          });
        }
        /*DIST*/
        vExpresion = expresion.match(new RegExp("DISTRGN[1-9][0-9]*ATR[1-9][0-9]*"));
        if (vExpresion) {
          vExpresion.forEach(function (valueS) {
            expresion = expresion.replace(valueS, remplazarExpresionDist(valueS) + "");
          });
        }
        /*FMI*/
        vExpresion = expresion.match(new RegExp("FMIRGN[1-9][0-9]*ATR[1-9][0-9]*"));
        if (vExpresion) {
          for await (let valueS of vExpresion) {
            expresion = expresion.replace(valueS, await remplazarExpresionValor(valueS.replace(valueS, await remplazarExpresionFmi(valueS) + "")));
          }
        }
        /*MAX*/
        vExpresion = expresion.match(new RegExp("MAXRGN[1-9][0-9]*ATR[1-9][0-9]*"));
        if (vExpresion) {
          vExpresion.forEach(function (valueS) {
            expresion = expresion.replace(valueS, remplazarExpresionMax(valueS) + "");
          })
        }
        /*RGN1ATR1FLA1*/
        vExpresion = expresion.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLA[1-9][0-9]*"));
        if (vExpresion) {
          for await (let valueS of vExpresion) {
            expresion = expresion.replace(valueS, await remplazarExpresionValor(valueS));
          }
        }
        /*RGN1ATR1FLAx*/
        vExpresion = expresion.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLAX"));
        if (vExpresion) {
          for await (let valueS of vExpresion) {
            expresion = expresion.replace(valueS, await remplazarExpresionValor(valueS.replace("X", fila)));
          }
        }
      }
      resolve(expresion);
    });
  }

  function remplazarExpresionSuma(expresion) {
    return new Promise(async function (resolve, reject) {
      var suma = "0";
      document.querySelectorAll('[id *= "' + expresion.replace("SUM", "") + '"].input-formulario').forEach(function (valueItem) {
        suma += "+" + quitarMascara("#" + valueItem.id);
      })
      resolve(suma);
    })
  }

  function remplazarExpresionCon(expresion) {
    return document.querySelectorAll('[id *= "' + expresion.replace("CON", "") + '"].input-formulario').length;
  }

  function remplazarExpresionFmi(expresion) {
    return expresion.match(new RegExp('RGN[0-9]+ATR[0-9]+'))[0] + "FLA" + Math.min(...Array.from(document.querySelectorAll('[id *= "' + expresion.replace("FMI", "") + '"].input-formulario')).map(function (vItem) {
      return vItem.id;
    }).flatMap(function (vId) {
      return vId.match(new RegExp("FLA[0-9]+"));
    }).flatMap(function (vId) {
      return vId.match(new RegExp("[0-9]+"));
    }));
  }

  function remplazarExpresionDist(expresion) {
    return Array.from(document.querySelectorAll('[id *= "' + expresion.replace("DIST", "") + '"].input-formulario')).map(function (valueV) {
      return valueV.value;
    }).filter(function (valueV, indexV, selfV) {
      return selfV.indexOf(valueV) == indexV;
    }).length;
  }

  function remplazarExpresionMax(expresion) {
    return Math.max(...Array.from(document.querySelectorAll('[id *= "' + expresion.replace("MAX", "") + '"].input-formulario')).map(function (vArtbto) {
      return quitarMascara(vArtbto);
    }));
  }

  function remplazarExpresionValor(expresion) {
    return new Promise(async function (resolve, reject) {
      var elemento = document.getElementById(expresion);
      var resultado;
      if (elemento) {
        if (elemento.getAttribute("data-tpovlor") == "NUM") {
          resultado = elemento.value ? quitarMascara("#" + expresion) : 0;
        } else {
          resultado = quitarMascara("#" + expresion);
        }
      }
      resolve(resultado);

    })
  }

  function aplicarMascara(this_, valor) {
    return new Promise(function (resolve, reject) {
      var mask = $(this_).data("attrmask");
      if (mask === "NUMERO") {
        $(this_).val(accounting.formatNumber(valor, 0, ".", ","));
      } else if (mask === "MONEDA") {
        $(this_).val(accounting.formatMoney(valor, "$", 0, ".", ","));
      } else {
        $(this_).val(valor);
      }
      resolve(true);
    });
  }

  function quitarMascara(this_) {
    //return new Promise(function (resolve, reject) {
    var mask = $(this_).data("attrmask");
    var valorSinMascara;
    //e.target.value = accounting.unformat(e.target.value, ",");
    if (mask === "NUMERO") {
      valorSinMascara = accounting.unformat($(this_).val(), ",");
    } else if (mask === "MONEDA") {
      valorSinMascara = accounting.unformat($(this_).val(), ",");
    } else {
      valorSinMascara = $(this_).val() || $(this_).data("value");
    }
    return valorSinMascara;
    //})
  }

  function valorVisible(id) {
    var valor = $('#' + id).val();
    return ($(`#${id} option[value="${valor}"]`).text() || valor);
  }

  function validarOrigenSQL(idItem) {
    return new Promise(async function (resolve, reject) {
      let elementos = Array.from(document.querySelectorAll('[data-tporgen="S"].input-formulario, [data-tporgen="F"].input-formulario')).filter(function (item) {
        return validarIdExpresion(idItem, item.getAttribute("data-orgen"), item.id);
      });

      for await (let valueElemento of elementos) {
        //if (valueElemento.getAttribute("data-orgen")) {
        var tipoElemento, idElemento;
        if (valueElemento.getAttribute("data-vlor")) {
          tipoElemento = "V";
          idElemento = valueElemento.getAttribute("data-vlor");
        } else {
          tipoElemento = "A";
          idElemento = valueElemento.id
            .match(new RegExp("ATR[1-9][0-9]*"))[0]
            .match(new RegExp("[1-9][0-9]*"))[0];
        }

        try {
          var elemento = {
            tpo_elmnto: tipoElemento,
            id_elmnto: idElemento,
            valores: await remplazarExpresionSQL(
              valueElemento.getAttribute("data-orgen") || null,
              valueElemento.getAttribute("data-fila")
            )

          };
          /*var data = await ejecutarProcesoAjax({
            f01: "consultaOrigenSQL",
            f02: jsonDeclaracion.ID_FRMLRIO,
            f03: JSON.stringify(elemento)
          });*/

          //////////
          const objetoPeticion = {
            p_accion: "consultaOrigenSQL",
            p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
            p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
            p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
            p_json: JSON.stringify(elemento)
          };

          const clave = crearClave(objetoPeticion);

          let data = await ejecutarProcesoAjax(clave, objetoPeticion);
          //////////

          if (data.o_cdgo_rspsta != 0) {
            mostrarMensajeError(data.o_mnsje_rspsta);
          } else {
            await aplicarMascara(valueElemento, data.o_elmnto);
          }
        } catch (error) {
          console.log(error);
          reject(null);
        }

        if (valueElemento.id !== idItem) {
          await aplicar(valueElemento);
        }
      }
      //}
      resolve(true);
    });
  }

  function validarOrigenSQ2(id) {
    return new Promise(async function (resolve, reject) {
      let elemento = document.getElementById(id);
      let tipoElemento, idElemento;
      if (elemento.getAttribute("data-vlor")) {
        tipoElemento = "V";
        idElemento = elemento.getAttribute("data-vlor");
      } else {
        tipoElemento = "A";
        idElemento = elemento.id
          .match(new RegExp("ATR[1-9][0-9]*"))[0]
          .match(new RegExp("[1-9][0-9]*"))[0];
      }

      try {
        let jsonElemento = {
          tpo_elmnto: tipoElemento,
          id_elmnto: idElemento,
          valores: await remplazarExpresionSQL(
            elemento.getAttribute("data-orgen") || null,
            elemento.getAttribute("data-fila")
          ),
        };

        const objetoPeticion = {
          p_accion: "consultaOrigenSQL",
          p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
          p_id_dclrcion_vgncia_frmlrio:
            jsonConfiguraciones["idVigenciaFormulario"],
          p_json: JSON.stringify(jsonElemento),
        };

        const clave = crearClave(objetoPeticion);

        let data = await ejecutarProcesoAjax(clave, objetoPeticion);

        if (data.o_cdgo_rspsta != 0) {
          mostrarMensajeError(data.o_mnsje_rspsta);
        } else {
          await aplicarMascara(elemento, data.o_elmnto);
          await aplicarCambiosItem(id);
        }
      } catch (error) {
        console.log(error);
        reject(null);
      }
      resolve(true);
    });
  }

  /*
	Función encargada de encriptar/codificar la petición.
  */
  function crearClave(obj) {
    const stringData = JSON.stringify(obj);
    return btoa(stringData);
  }
	
  /*
	Función que busca en el "sessionStorage"
  */
  function validarExisteRegistroSesionStore(clave) {
    return sessionStorage.getItem(clave) != null;
  }

  function crearRegistroSesionStore(clave, valor) {
    sessionStorage.setItem(clave, JSON.stringify(valor));
  }

  function obtenerRegistroSesionStore(clave) {
    return JSON.parse(sessionStorage.getItem(clave));
  }

  async function ejecutarProcesoAjax(clave, param) {
    if (validarExisteRegistroSesionStore(clave)) {
      return obtenerRegistroSesionStore(clave)
	}

	const data = await ejecutarProcesoAjax2(param);
    crearRegistroSesionStore(clave, data);
    return data;
  }

  function validarOrigenSQLUnico(idItem) {
    return new Promise(async function (resolve, reject) {
      var item = document.getElementById(idItem);

      //if (item.getAttribute("data-orgen")) {
      var tipoElemento, idElemento;
      if (item.getAttribute("data-vlor")) {
        tipoElemento = "V";
        idElemento = item.getAttribute("data-vlor");
      } else {
        tipoElemento = "A";
        idElemento = item.id
          .match(new RegExp("ATR[1-9][0-9]*"))[0]
          .match(new RegExp("[1-9][0-9]*"))[0];
      }

      try {
        var elemento = {
          tpo_elmnto: tipoElemento,
          id_elmnto: idElemento,
          valores: await remplazarExpresionSQL(
            item.getAttribute("data-orgen") || null,
            item.getAttribute("data-fila")
          )

        };
        /*var data = await ejecutarProcesoAjax({
          f01: "consultaOrigenSQL",
          f02: jsonDeclaracion.ID_FRMLRIO,
          f03: JSON.stringify(elemento)
        });*/

        //////////
        const objetoPeticion = {
          p_accion: "consultaOrigenSQL",
          p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
          p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
          p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
          p_json: JSON.stringify(elemento)
        };

        const clave = crearClave(objetoPeticion);

        let data = await ejecutarProcesoAjax(clave, objetoPeticion);
        //////////

        if (data.o_cdgo_rspsta != 0) {
          mostrarMensajeError(data.o_mnsje_rspsta);
        } else {
          await aplicarMascara(item, (data.o_elmnto || ""));
        }
      } catch (error) {
        console.log(error);
        reject(null);
      }
      await aplicar(item);
      //}
      resolve(true);
    });
  }

  function actualizarJSON(id) {
    return new Promise(async function (resolve, reject) {
      contadorCambios++;
      //var fila = $('#' + id).data('fila');
      //Region
      let region = id.match(/RGN[0-9]+/);
      region = region[0].match(/[0-9]+/);
      region = region[0];
      //Atributo

      //Si es una region continua sin actualizar JSON
      let atributo = id.match(/ATR[0-9]+/);
      if (!atributo) {
        resolve(true);
      }
      atributo = atributo[0].match(/[0-9]+/);
      atributo = atributo[0];

      let elemento = document.getElementById(id);
      let atributoValor;
      let fila;
      //Atributo-Valor
      if (elemento.getAttribute("data-vlor")) {
        atributoValor = elemento.getAttribute("data-vlor");
      }
      //Fila
      fila = elemento.getAttribute("data-fila");

      //Se identifica si el atributo existe en el JSON
      if (jsonDeclaracion.VALORES_GESTION) {
        let jsonBusqueda = jsonDeclaracion.VALORES_GESTION.find(function (valorGestion) {
          return valorGestion.ID == id;
        });

        if (jsonBusqueda) {
          jsonBusqueda.NEW = quitarMascara("#" + id);
          jsonBusqueda.DISPLAY = valorVisible(id);
          //jsonBusqueda.ACCION = jsonBusqueda.OLD != undefined ? "U" : "I";
          jsonBusqueda.ACCION = Object.keys(jsonDeclaracion.VALORES_GESTION.find(function (v) { return v.ID == id })).find(function (e) { return e == "OLD" }) ? "U" : "I";
        } else {
          jsonDeclaracion.VALORES_GESTION.push({
            ID: id,
            ID_FRMLRIO_RGION: region,
            ID_FRMLRIO_RGION_ATRBTO: atributo,
            ID_FRMLRIOS_RGN_ATRBT_VLR: atributoValor,
            FLA: fila,
            NEW: quitarMascara("#" + id),
            DISPLAY: valorVisible(id),
            ACCION: "I",
            ORDEN: contadorCambios
          });
        }
      } else {
        jsonDeclaracion["VALORES_GESTION"] = [
          {
            ID: id,
            ID_FRMLRIO_RGION: region,
            ID_FRMLRIO_RGION_ATRBTO: atributo,
            ID_FRMLRIOS_RGN_ATRBT_VLR: atributoValor,
            FLA: fila,
            NEW: quitarMascara("#" + id),
            DISPLAY: valorVisible(id),
            ACCION: "I",
            ORDEN: contadorCambios
          }
        ];
      }
      resolve(true);
    });
  }

  function validarCondicionesItem(idItem) {
    return new Promise(async function (resolve, reject) {
      if (jsonDeclaracion.CONDICIONES) {
        let validaciones = jsonDeclaracion.CONDICIONES.filter(function (condicion) {
          let tipoOrigen = ["C", "F", "S","N"];
          return (
            (validarIdExpresion(idItem, condicion.VLOR1, idItem) &&
              tipoOrigen.includes(condicion.TPO_VLOR1)) ||
            (validarIdExpresion(idItem, condicion.VLOR2, idItem) &&
              tipoOrigen.includes(condicion.TPO_VLOR2)) ||
            (validarIdExpresion(idItem, condicion.VLOR3, idItem) &&
              tipoOrigen.includes(condicion.TPO_VLOR3))
          );
        });

        var filas = idItem.match(new RegExp("FLA[0-9]+"))[0].substring(3); //Se identifica la fila

        await validarCondiciones(validaciones, filas);
      }

      resolve(true);
    });
  }

  function validarCondiciones(validaciones, filas = 1) {
    return new Promise(async function (resolve, reject) {
      for await (let condiciones of validaciones) {
        // Se recorren los items involucrados en condiciones

        var valor1 = null;
        var valor2 = null;
        var valor3 = null;
        if (condiciones.TPO_VLOR1 == "C") {
          //Se calcula el valor 1
          valor1 = await remplazarExpresion(condiciones.VLOR1, filas);
        } else if (condiciones.TPO_VLOR1 == "E") {
          valor1 = condiciones.VLOR1;
        } else if (["F", "S"].includes(condiciones.TPO_VLOR1)) {
          valor1 = await validarCondicionesSQL(condiciones.ID_FRMLRIO_CNDCION, "1", condiciones.VLOR1, filas);
        }
        if (condiciones.TPO_VLOR2 == "C") {
          //Se calcula el valor 2
          valor2 = await remplazarExpresion(condiciones.VLOR2, filas);
        } else if (condiciones.TPO_VLOR2 == "E") {
          valor2 = condiciones.VLOR2;
        } else if (["F", "S"].includes(condiciones.TPO_VLOR2)) {
          valor2 = await validarCondicionesSQL(condiciones.ID_FRMLRIO_CNDCION, "2", condiciones.VLOR2, filas);
        }
        if (condiciones.TPO_VLOR3 == "C") {
          //Se calcula el valor 3
          valor3 = await remplazarExpresion(condiciones.VLOR3, filas);
        } else if (condiciones.TPO_VLOR3 == "E") {
          valor3 = condiciones.VLOR3;
        } else if (["F", "S"].includes(condiciones.TPO_VLOR3)) {
          valor3 = await validarCondicionesSQL(condiciones.ID_FRMLRIO_CNDCION, "3", condiciones.VLOR3, filas);
        }

        //Proceso de validacion
        let expresion;
        if (condiciones.TPO_VLOR1 == "C") {//Se remplaza el valor 1
          expresion = condiciones.EXPRSION.replace(new RegExp("valor1", "g"), valor1);
        } else {
          expresion = condiciones.EXPRSION.replace(new RegExp("valor1", "g"), new RegExp("[A-Za-z]").test(valor1) && valor1 ? "'" + valor1 + "'" : valor1);
        }

        if (condiciones.TPO_VLOR2 == "C") {
          expresion = expresion.replace(new RegExp("valor2", "g"), valor2);
        } else {
          expresion = expresion.replace(new RegExp("valor2", "g"), new RegExp("[A-Za-z]").test(valor2) && valor2 ? "'" + valor2 + "'" : valor2);
        }

        if (condiciones.TPO_VLOR3 == "C") {
          expresion = expresion.replace(new RegExp("valor3", "g"), valor3);
        } else {
          expresion = expresion.replace(new RegExp("valor3", "g"), new RegExp("[A-Za-z]").test(valor3) && valor3 ? "'" + valor3 + "'" : valor3);
        }

        var v_cmplio_cndcion = eval(expresion) ? "V" : "F"; //Se valida la condicion
        for await (let valueA of condiciones.ACCIONES) {
          //Se ejecutan las acciones
          //console.log(valueA.TPO_ACCION == v_cmplio_cndcion);
          if (valueA.TPO_ACCION == v_cmplio_cndcion) {
            if (/^RGN[0-9]+$/.test(valueA.ITEM_AFCTDO)) {
              var items = Array.from($(`[data-region="${valueA.ITEM_AFCTDO}"]`)).map(m => {
                return { id: valueA.ITEM_AFCTDO }
              });
              await ejecutarAcciones(valueA, items, filas);
            } else {
              await ejecutarAcciones(valueA, await buscarItem(valueA.ITEM_AFCTDO, filas), filas);
            }
          }
        }
      }
      resolve(true);
    });
  }

  function validarCondicion(id, idElemento, fila = 1) {
    return new Promise(async function (resolve, reject) {
      let condicion = jsonDeclaracion.CONDICIONES.find(function (condicion) {
        return condicion.ID_FRMLRIO_CNDCION == id;
      })
      var valor1 = null;
      var valor2 = null;
      var valor3 = null;
      if (condicion.TPO_VLOR1 == "C") {
        //Se calcula el valor 1
        valor1 = await remplazarExpresion(condicion.VLOR1, fila);
      } else if (condicion.TPO_VLOR1 == "E") {
        valor1 = condicion.VLOR1;
      } else if (["F", "S"].includes(condicion.TPO_VLOR1)) {
        valor1 = await validarCondicionesSQL(condicion.ID_FRMLRIO_CNDCION, "1", condicion.VLOR1, fila);
      }
      if (condicion.TPO_VLOR2 == "C") {
        //Se calcula el valor 2
        valor2 = await remplazarExpresion(condicion.VLOR2, fila);
      } else if (condicion.TPO_VLOR2 == "E") {
        valor2 = condicion.VLOR2;
      } else if (["F", "S"].includes(condicion.TPO_VLOR2)) {
        valor2 = await validarCondicionesSQL(condicion.ID_FRMLRIO_CNDCION, "2", condicion.VLOR2, fila);
      }
      if (condicion.TPO_VLOR3 == "C") {
        //Se calcula el valor 3
        valor3 = await remplazarExpresion(condicion.VLOR3, fila);
      } else if (condicion.TPO_VLOR3 == "E") {
        valor3 = condicion.VLOR3;
      } else if (["F", "S"].includes(condicion.TPO_VLOR3)) {
        valor3 = await validarCondicionesSQL(condicion.ID_FRMLRIO_CNDCION, "3", condicion.VLOR3, fila);
      }

      //Proceso de validacion
      let expresion;

      if (condicion.TPO_VLOR1 == "C") {
        expresion = condicion.EXPRSION.replace(new RegExp("valor1", "g"), valor1);
      } else {
        expresion = condicion.EXPRSION.replace(new RegExp("valor1", "g"), new RegExp("[A-Za-z]").test(valor1) && valor1 ? "'" + valor1 + "'" : valor1);
      }

      if (condicion.TPO_VLOR2 == "C") {
        expresion = expresion.replace(new RegExp("valor2", "g"), valor2);
      } else {
        expresion = expresion.replace(new RegExp("valor2", "g"), new RegExp("[A-Za-z]").test(valor2) && valor2 ? "'" + valor2 + "'" : valor2);
      }

      if (condicion.TPO_VLOR3 == "C") {
        expresion = expresion.replace(new RegExp("valor3", "g"), valor3);
      } else {
        expresion = expresion.replace(new RegExp("valor3", "g"), new RegExp("[A-Za-z]").test(valor3) && valor3 ? "'" + valor3 + "'" : valor3);
      }

      var v_cmplio_cndcion = eval(expresion) ? "V" : "F"; //Se valida la condicion
      for await (let valueA of condicion.ACCIONES) {
        //Se ejecutan las acciones
        //console.log(valueA.TPO_ACCION == v_cmplio_cndcion);
        if (valueA.TPO_ACCION == v_cmplio_cndcion) {
          if (/^RGN[0-9]+$/.test(valueA.ITEM_AFCTDO)) {

            var items = Array.from($(`[data-region="${valueA.ITEM_AFCTDO}"]`)).map(m => {
              return { id: valueA.ITEM_AFCTDO }
            });
            await ejecutarAcciones(valueA, items, fila);

          } else if (/^RGN[0-9]+ATR[0-9]+FLA(?:X|(?:[0-9]+))$/.test(valueA.ITEM_AFCTDO)) {
            let elemento = await buscarItem(valueA.ITEM_AFCTDO, fila);
            if (!elemento[0]) {

              let idRegion = idElemento.match(new RegExp("RGN[0-9]+"))[0].substring(3);
              let idRegionAfectado = valueA.ITEM_AFCTDO.match(new RegExp("RGN[0-9]+"))[0].substring(3);

              if (idRegion != idRegionAfectado) {
                fila = 1;
                elemento = await buscarItem(valueA.ITEM_AFCTDO, fila);
              }
            }

            if (elemento[0]) {
              await ejecutarAcciones(valueA, elemento, fila);
            }
          }
        }
      }
      resolve(true);
    });
  }

  function validarCondicionesSQL(idFormularioCondicion, numeroValor, valor, fila) {
    return new Promise(async function (resolve, reject) {
      var elemento = {
        nmro_vlor: numeroValor,
        valores: await remplazarExpresionSQL(valor, fila)
      };
      try {
        /*var data = await ejecutarProcesoAjax({
          f01: "consultaCondicionSQL",
          f02: jsonDeclaracion.ID_FRMLRIO,
          f03: idFormularioCondicion,
          f04: JSON.stringify(elemento)
        });*/

        //////////
        const objetoPeticion = {
          p_accion: "consultaCondicionSQL",
          p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
          p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
          p_id_frmlrio_cndcion: idFormularioCondicion,
          p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
          p_json: JSON.stringify(elemento)
        };

        const clave = crearClave(objetoPeticion);

        let data = await ejecutarProcesoAjax(clave, objetoPeticion);
        //////////

        if (data.o_cdgo_rspsta != 0) {
          mostrarMensajeError(data.o_mnsje_rspsta);
        } else {
          resolve(data.o_vlor);
        }
      } catch (error) {
        return null;
      }
    });
  }

  function remplazarExpresionSQL(expresion, fila) {
    return new Promise(function (resolve, reject) {
      var valores = [];
      if (expresion) {
        expresion = expresion.split(",");
        expresion.forEach(async function (valueE) {
          /*SUM*/
          if (valueE.match(new RegExp("SUMRGN[1-9][0-9]*ATR[1-9][0-9]*"))) {
            valores.push({
              key: valueE.match(new RegExp("SUMRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0],
              value: await remplazarExpresionSuma(valueE.match(new RegExp("SUMRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0])
            });
          }
          /*CON*/
          if (valueE.match(new RegExp("CONRGN[1-9][0-9]*ATR[1-9][0-9]*"))) {
            valores.push({
              key: valueE.match(new RegExp("CONRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0],
              value: remplazarExpresionCon(valueE.match(new RegExp("CONRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0])
            });
          }
          /* DIST */
          if (valueE.match(new RegExp("DISTRGN[1-9][0-9]*ATR[1-9][0-9]*"))) {
            valores.push({
              key: valueE.match(new RegExp("DISTRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0],
              value: remplazarExpresionDist(valueE.match(new RegExp("DISTRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0])
            });
          }
          /*FMI*/
          if (valueE.match(new RegExp("FMIRGN[1-9][0-9]*ATR[1-9][0-9]*"))) {
            valores.push({
              key: valueE.match(new RegExp("FMIRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0],
              value: await remplazarExpresionValor(valueE.replace(valueE, await remplazarExpresionFmi(valueE) + ""))
            });
          }
          /*MAX*/
          if (valueE.match(new RegExp("MAXRGN[1-9][0-9]*ATR[1-9][0-9]*"))) {
            valores.push({
              key: valueE.match(new RegExp("MAXRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0],
              value: remplazarExpresionMax(valueE.match(new RegExp("MAXRGN[1-9][0-9]*ATR[1-9][0-9]*"))[0])
            });
          }
          /*RGN1ATR1FLA1*/
          if (valueE.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLA[1-9][0-9]*"))) {
            valores.push({
              key: valueE.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLA[1-9][0-9]*"))[0],
              value: await remplazarExpresionValor(valueE.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLA[1-9][0-9]*"))[0])
            });
          }
          /*RGN1ATR1FLAx*/
          if (valueE.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLAX"))) {
            valores.push({
              key: valueE.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLAX"))[0],
              value: await remplazarExpresionValor(valueE.match(new RegExp("RGN[1-9][0-9]*ATR[1-9][0-9]*FLAX"))[0].replace("X", fila))
            });
          }
        });
      }
      valores.push(
        {
          key: "ID_SJTO_IMPSTO",
          value: jsonConfiguraciones.SujetoTributo
        },
        {
          key: "F_CDGO_CLNTE",
          value: jsonConfiguraciones.codigoCliente
        },
        {
          key: "ID_DCLRCION_VGNCIA_FRMLRIO",
          value: jsonConfiguraciones.idVigenciaFormulario
        },
        {
          key: "IDNTFCCION",
          value: jsonConfiguraciones.idntfccion
        },
        {
          key: "INDCDOR_FSCLZCION",
          value: jsonConfiguraciones.indicadorFiscalizacion == "Y" ? "S" : "N"
        }
      );
      resolve(valores);
    });
  }

  function ejecutarAcciones(accion, items, fila) {
    return new Promise(async function (resolve, reject) {
      var valor;//Valor a setear
      //console.log(`ACCION:${JSON.stringify(accion)}, ITEM: ${JSON.stringify(item)}, FILA:${JSON.stringify(fila)}`);
      if (accion.TPO_VLOR == "E") {
        valor = accion.VLOR;
      } else if (accion.TPO_VLOR == "C") {
        var valorExpresion = await remplazarExpresion(accion.VLOR, fila);
        valorExpresion = new RegExp("[A-Za-z]").test(valorExpresion) && valorExpresion ? "'" + valorExpresion + "'" : valorExpresion;
        valor = eval(valorExpresion);
      } else if (["S", "F"].includes(accion.TPO_VLOR)) {
        valor = await accionesSQL(accion.ID_FRMLRIO_CNDCION_ACCION, accion.VLOR, fila);
      }
      /*Tipo de accion a ejecutar*/
      for await (let valueE of items) {
        if (valueE) {
          if (accion.ACCION == "S") {
            await aplicarMascara(valueE, valor);
            await aplicar(valueE);
          } else if (accion.ACCION == "O") {
            //valueE.style.display = "none";
            $(`label[for=${valueE.id}], .input-formulario#${valueE.id}, [data-region="${valueE.id}"]`).hide();
          } else if (accion.ACCION == "M") {
            //valueE.style.display = "block";
            $(`label[for=${valueE.id}], .input-formulario#${valueE.id}, [data-region="${valueE.id}"]`).show();
          } else if (accion.ACCION == "H") {
            valueE.disabled = false;
            valueE.style.backgroundColor = "#FFFFFF";
          } else if (accion.ACCION == "D") {
            valueE.disabled = true;
            valueE.style.backgroundColor = "#E7E7E7";
          } else if (accion.ACCION == "F") {
            if (valor) {
              $(valueE).attr("data-maxDate", valor);
              $(valueE).datepicker('option', 'maxDate', valor);
            }
		  } else if (accion.ACCION == "N") {
            if (valor) {
              $(valueE).attr("data-minDate", valor);
              $(valueE).datepicker('option', 'minDate', valor);
            }
          }
          /*JSON de gestion*/
          await actualizarJSON(valueE.id);
        }
      }
      resolve(true);
    });
  }

  async function accionesSQL(idFormularioCondicionAccion, valorAccion, fila) {
    try {
      var elemento = {
        valores: await remplazarExpresionSQL(valorAccion, fila)
      };
      /*var data = await ejecutarProcesoAjax({
        f01: "consultaAccionSQL",
        f02: jsonDeclaracion.ID_FRMLRIO,
        f03: idFormularioCondicionAccion,
        f04: JSON.stringify(elemento)
      });*/

      //////////
      const objetoPeticion = {
        p_accion: "consultaAccionSQL",
        p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
        p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
        p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
        p_id_frmlrio_cndcion_accion: idFormularioCondicionAccion,
        p_json: JSON.stringify(elemento)
      };

      const clave = crearClave(objetoPeticion);

      let data = await ejecutarProcesoAjax(clave, objetoPeticion);
      //////////

      if (data.o_cdgo_rspsta != 0) {
        mostrarMensajeError(data.o_mnsje_rspsta);
      } else {
        return data.o_vlor_accion;
      }
    } catch (error) {
      console.log(error);
    }
  }

  function buscarItem(expresion, fila) {
    return new Promise(function (resolve, reject) {
      var items = [];
      if (expresion) {
        var expresionTemporal;
        expresionTemporal = expresion.match(
          new RegExp("^RGN[1-9][0-9]*ATR[1-9][0-9]*$")
        ); //RGN1ATR1
        if (expresionTemporal) {
          expresionTemporal.forEach(function (valueS) {
            items = items.concat(Array.from(document.querySelectorAll('[id *= "' + expresion + '"].input-formulario')));
          });
        }
        expresionTemporal = expresion.match(
          new RegExp("^RGN[1-9][0-9]*ATR[1-9][0-9]*FLA[1-9][0-9]*$")
        ); //RGN1ATR1FLA1
        if (expresionTemporal) {
          expresionTemporal.forEach(function (valueS) {
            items.push(document.getElementById(expresion));
          });
        }
        expresionTemporal = expresion.match(
          new RegExp("^RGN[1-9][0-9]*ATR[1-9][0-9]*FLAX$")
        ); //RGN1ATR1FLAx
        if (expresionTemporal) {
          expresionTemporal.forEach(function (valueS) {
            items.push(document.getElementById(expresion.replace("X", fila)));
          });
        }
      }
      resolve(items);
    });
  }

  function aplicarTema(tema, formulario) {
    return new Promise(function (resolve, reject) {
      tema.forEach(function (valueT) {
        formulario.style.setProperty(valueT.clave, valueT.valor);
      });
      resolve(true);
    });
  }

  function consultarListaValores(idItem) {
    return new Promise(async function (resolve, reject) {
      for await (let item of Array.from(document.querySelectorAll('[data-orgnlstasql *= "' + idItem.match(new RegExp("RGN[0-9]+ATR[0-9]+"))[0] + '"]'))) {
        for await (let option of Array.from(item.options)) {
          option.remove();
        }
        var idRegionAtributo = item.id
          .match(new RegExp("ATR[0-9]+"))[0]
          .substring(3);
        var options = await consultarListaValoresSQL(
          idRegionAtributo,
          item.getAttribute("data-orgnlstasql"),
          item.getAttribute("data-fila")
        );
        item.appendChild(
          await generarItemOption({ VALUE: "", TEXT: "-Seleccionar-" })
        );
        for await (let option of JSON.parse(options)) {
          item.appendChild(await generarItemOption(option));
          item.value = "";
        }
        await aplicar(item);
      }
      resolve(true);
    });
  }

  function consultarListaValores2(id) {
    return new Promise(async function (resolve, reject) {
      let elemento = document.getElementById(id);
      for await (let option of Array.from(elemento.options)) {
        option.remove();
      }
      var idRegionAtributo = elemento.id
        .match(new RegExp("ATR[0-9]+"))[0]
        .substring(3);
      var options = await consultarListaValoresSQL(
        idRegionAtributo,
        elemento.getAttribute("data-orgnlstasql"),
        elemento.getAttribute("data-fila")
      );
      elemento.appendChild(
        await generarItemOption({ VALUE: "", TEXT: "-Seleccionar-" })
      );
      for await (let option of JSON.parse(options)) {
        elemento.appendChild(await generarItemOption(option));
        elemento.value = "";
      }
      await aplicarCambiosItem(id);
      resolve(true);
    });
  }

  async function consultarListaValoresSQL(idRegionAtributo, valor, fila) {
    var elemento = { valores: await remplazarExpresionSQL(valor, fila) };

    try {
      const objetoPeticion = {
        p_accion: "consultaListaValoresSQL",
        p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
        p_id_dclrcion_vgncia_frmlrio:
          jsonConfiguraciones["idVigenciaFormulario"],
        p_id_frmlrio_rgion_atrbto: idRegionAtributo,
        p_json: JSON.stringify(elemento),
      };
    
      const clave = crearClave(objetoPeticion);
    
      let data = await ejecutarProcesoAjax(clave, objetoPeticion);

      if (data.o_cdgo_rspsta != 0) {
        mostrarMensajeError(data.o_mnsje_rspsta);
      } else {
        if (data.o_lsta_vlres) {
          return data.o_lsta_vlres;
        } else {
          return "[]";
        }
      }
    } catch (error) {
      return "[]";
    }
  }

  async function ejecutarValidaciones() {
    var validacion = true;
    if (jsonDeclaracion.VALIDACIONES) {
      for await (let valorValidacion of jsonDeclaracion.VALIDACIONES) {
        var filas = [];
        if (["C", "F", "S"].includes(valorValidacion.TPO_VLOR1)) {
          //Se identifican las filas
          filas = valorValidacion.VLOR1
            ? valorValidacion.VLOR1.match(new RegExp("RGN[0-9]+ATR[0-9]+FLAX"))
            : null;
          if (filas) {
            filas = Array.from(document.querySelectorAll('[id *= "' + filas[0].substring(filas[0].length - 1, -1) + '"].input-formulario')).map(function (valueE) {
              return valueE.getAttribute("data-fila");
            });
          }
        }
        if (!filas && ["C", "F", "S"].includes(valorValidacion.TPO_VLOR2)) {
          filas = valorValidacion.VLOR2
            ? valorValidacion.VLOR2.match(new RegExp("RGN[0-9]+ATR[0-9]+FLAX"))
            : null;
          if (filas) {
            filas = Array.from(document.querySelectorAll('[id *= "' + filas[0].substring(filas[0].length - 1, -1) + '"].input-formulario')).map(function (valueE) {
              return valueE.getAttribute("data-fila");
            });
          }
        }
        if (!filas && ["C", "F", "S"].includes(valorValidacion.TPO_VLOR3)) {
          filas = valorValidacion.VLOR3
            ? valorValidacion.VLOR3.match(new RegExp("RGN[0-9]+ATR[0-9]+FLAX"))
            : null;
          if (filas) {
            filas = Array.from(document.querySelectorAll('[id *= "' + filas[0].substring(filas[0].length - 1, -1) + '"].input-formulario')).map(function (valueE) {
              return valueE.getAttribute("data-fila");
            });
          }
        }

        filas = filas ? filas : [1];
        for await (let fila of filas) {
          //Se recorren las filas identificadas
          var valor1 = null;
          var valor2 = null;
          var valor3 = null;

          if (valorValidacion.TPO_VLOR1 == "C") {
            //valor 1
            valor1 = await remplazarExpresion(valorValidacion.VLOR1, fila);
          } else if (valorValidacion.TPO_VLOR1 == "E") {
            valor1 = valorValidacion.VLOR1;
          } else if (["F", "S"].includes(valorValidacion.TPO_VLOR1)) {
            valor1 = await ejecutarValidacionesSQL(
              valorValidacion.ID_FRMLRIO_VLDCION,
              "1",
              valorValidacion.VLOR1,
              fila
            );
          }

          if (valorValidacion.TPO_VLOR2 == "C") {
            //Valor 2
            valor2 = await remplazarExpresion(valorValidacion.VLOR2, fila);
          } else if (valorValidacion.TPO_VLOR2 == "E") {
            valor2 = valorValidacion.VLOR2;
          } else if (["F", "S"].includes(valorValidacion.TPO_VLOR2)) {
            valor2 = await ejecutarValidacionesSQL(
              valorValidacion.ID_FRMLRIO_VLDCION,
              "2",
              valorValidacion.VLOR2,
              fila
            );
          }

          if (valorValidacion.TPO_VLOR3 == "C") {
            //Valor 3
            valor3 = await remplazarExpresion(valorValidacion.VLOR3, fila);
          } else if (valorValidacion.TPO_VLOR3 == "E") {
            valor3 = valorValidacion.VLOR3;
          } else if (["F", "S"].includes(valorValidacion.TPO_VLOR3)) {
            valor3 = await ejecutarValidacionesSQL(
              valorValidacion.ID_FRMLRIO_VLDCION,
              "3",
              valorValidacion.VLOR3,
              fila
            );
          }
          //Proceso de validacion de las expresiones
          var expresion = valorValidacion.EXPRSION.replace(
            new RegExp("valor1", "g"),
            new RegExp("^0{0,1}(?:(?:[1-9][0-9]*)|).{0,1}[0-9]+$").test(valor1)
              ? valor1
              : "'" + valor1 + "'"
          ); //Valor 1
          expresion = expresion.replace(
            new RegExp("valor2", "g"),
            new RegExp("^0{0,1}(?:(?:[1-9][0-9]*)|).{0,1}[0-9]+$").test(valor2)
              ? valor2
              : "'" + valor2 + "'"
          ); //Valor 2
          expresion = expresion.replace(
            new RegExp("valor3", "g"),
            new RegExp("^0{0,1}(?:(?:[1-9][0-9]*)|).{0,1}[0-9]+$").test(valor3)
              ? valor3
              : "'" + valor3 + "'"
          ); //Valor 3

          validacion = !eval(expresion) ? false : validacion; //Se ejecuta la validacion
          if (!validacion) {
            var mensaje = [];
            var elementos = await buscarItem(
              valorValidacion.ITEM_MNSJE_VLDCION,
              fila
            );
            elementos.forEach(function (valueE) {
              mensaje.push({
                type: "error",
                location: ["inline"],
                pageItem: valueE.id,
                message: valorValidacion.MNSJE_VLDCION,
                unsafe: false
              });
            });
            mensaje.push({
              type: "error",
              location: "page",
              message: valorValidacion.MNSJE_VLDCION,
              unsafe: false
            });
            mostrarMensajeError(null, mensaje);
          }
        }
      }
    }
    return validacion;
  }

  async function ejecutarValidacionesSQL(idFormularioValidacion, numeroValor, valor, fila) {
    var elemento = {
      nmro_vlor: numeroValor,
      valores: await remplazarExpresionSQL(valor, fila)
    };

    //let $waitPopup = apex.widget.waitPopup();
    try {
      /*var data = await ejecutarProcesoAjax({
        f01: "consultaValidacionSQL",
        f02: jsonDeclaracion.ID_FRMLRIO,
        f03: idFormularioValidacion,
        f04: JSON.stringify(elemento)
      });*/

      //////////
      const objetoPeticion = {
        p_accion: "consultaValidacionSQL",
        p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
        p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
        p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
        p_id_frmlrio_rgion_atrbto: idFormularioValidacion,
        p_json: JSON.stringify(elemento)
      };

      const clave = crearClave(objetoPeticion);

      let data = await ejecutarProcesoAjax(clave, objetoPeticion);
      //////////

      if (data.o_cdgo_rspsta != 0) {
        mostrarMensajeError(data.o_mnsje_rspsta);
      } else {
        return data.o_vlor;
      }
    } catch (error) {
      return null;
    }/* finally {
      $waitPopup.remove();
    }*/
  }

  function validarRequeridos() {
    var mensajeError = [];
    $('[data-attrrequerido="S"]').each(function () {
      if (!$(this).val()) {
        mensajeError.push({
          type: "error",
          location: ["inline"],
          pageItem: $(this).attr("id"),
          message: "Valor requerido",
          unsafe: false
        });
      }
    });
    if (mensajeError.length) {
      mostrarMensajeError(null, mensajeError);
      return false;
    } else {
      return true;
    }
  }

  function validarMinimoFilas() {
    //Funcion que valida el numero minimo de filas de las regiones en un formulario
    let validacion = true;
    Array.from(document.querySelectorAll("[data-nmro-fla-min]")).forEach(
      function (valorRegion) {
        //Se recorren las filas y se identifican el minimo de filas
        let minimoFilas = valorRegion.getAttribute("data-nmro-fla-min");
        let conteoFilas = Array.from(
          document.querySelectorAll("tr[id*=" + valorRegion.id + "FLA" + "]")
        ).length;

        validacion = conteoFilas <= minimoFilas ? true : false;

        if (!validacion) {
          let mensaje =
            "Se debe gestionar al menos " +
            minimoFilas +
            " registros en " +
            consultarRegion(
              jsonDeclaracion.REGIONES,
              valorRegion.id.replace(/\D/g, "")
            ).DSCRPCION;
          mostrarMensajeError(mensaje);
        }
      }
    );
    return validacion;
  }

  function actualizarJSONDisplay() {
    if (jsonDeclaracion.VALORES_GESTION) {
      $("[data-dsp=input-formulario]").each(function () {
        var id = $(this).attr("id");
        var valoresGestion = jsonDeclaracion.VALORES_GESTION.find(function (
          valueVG
        ) {
          return valueVG.ID == id;
        });
        if (valoresGestion) {
          valoresGestion.NEW = $(this).text();
          valoresGestion.ACCION = valoresGestion.OLD ? "U" : "I";
        } else {
          var idRegion = id.match(/RGN[0-9]+/)[0];
          var idAtributo = id.match(/ATR[0-9]+/)[0];
          var fila = id.match(/FLA[0-9]+/)[0];
          jsonDeclaracion.VALORES_GESTION.push({
            ID: id,
            ID_FRMLRIO_RGION: idRegion.match(/[0-9]+/)[0],
            ID_FRMLRIO_RGION_ATRBTO: idAtributo.match(/[0-9]+/)[0],
            FLA: fila.match(/[0-9]+/)[0],
            NEW: $(this).text(),
            ACCION: "I"
          });
        }
      });
    }
  }

  function validarFormulario() {
    var v_vldcnes = true,
      v_rqrdos = true,
      v_mnofla = true;
    if (jsonConfiguraciones.validaCamposRequeridos === "Y") {
      v_vldcnes = ejecutarValidaciones(jsonConfiguraciones);
    }
    if (jsonConfiguraciones.ejecutaValidaciones === "Y") {
      v_rqrdos = validarRequeridos();
    }
    if (jsonConfiguraciones.validaNumeroMinFilas === "Y") {
      v_mnofla = validarMinimoFilas();
    }
    if (v_rqrdos && v_mnofla && v_vldcnes) {
      if (jsonDeclaracion.VALORES_GESTION) {
        actualizarJSONDisplay();
        return true;
      }
      return true;
    } else {
      return false;
    }
  }
  
  function calcularAtributosDeclaracion() {
	apex.message.confirm(
		"¿Desea efectuar calculo de los atributos para todas las regiones?",
		async function (okPressed) {
			
			//Obtenemos los atributos que el origen es de tipo S-SQL y que no tengan ninguna dependencia
			for await (let atributo of Array.from($('.input-formulario')).filter(function (a) { return a.getAttribute(		'data-tporgen') == 'S' && !a.getAttribute('data-orgen') })) {
				await validarOrigenSQLUnico((atributo.id));
				/*JSON de gestion*/
				await actualizarJSON(atributo.id);			
			}

			if (jsonDeclaracion.CONDICIONES) {
				await validarCondiciones(jsonDeclaracion.CONDICIONES);
			}
			
			init();
			
			/*let data = await ejecutarProcesoAjax2({
								p_accion: "consultaListaValoresSQL",
								p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
								p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
								p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
								p_id_frmlrio_rgion_atrbto: idRegionAtributo,
								p_json: JSON.stringify(elemento)
							  });*/
			
		}
	);
		
  }

  function gestionarDeclaracion() {
    apex.message.confirm(
      "Antes de continuar, por favor verifique que los datos ingresados sean los correctos. ¿Está seguro de que desea guardar la declaración?",
      async function (okPressed) {
        if (okPressed) {
          await gestionarValorPorDefecto(Array.from($('.input-formulario')));
          if (validarFormulario()) {
            let $waitPopup = apex.widget.waitPopup();
            try {
              /*var data = await ejecutarProcesoAjax({
                f01: "gestionarDeclaracion",
                f03: JSON.stringify(jsonDeclaracion.VALORES_GESTION)
              });*/

              var data = await ejecutarProcesoAjax2({
                p_accion: "gestionarDeclaracion",
                p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
                p_id_dclrcion_vgncia_frmlrio: jsonConfiguraciones["idVigenciaFormulario"],
                p_id_dclrcion: jsonConfiguraciones["idDeclaracion"],
                p_id_usrio: jsonConfiguraciones["idUsuario"],
                p_id_cnddto_vgncia: jsonConfiguraciones["idCnddtoVgncia"],
                p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"],
                p_json: JSON.stringify(jsonDeclaracion.VALORES_GESTION)
              });

              if (data.o_cdgo_rspsta != 0) {
                mostrarMensajeError(data.o_mnsje_rspsta);
              } else {
                apex.message.showPageSuccess("Acción procesada con éxito.");
                window.location.href = jsonConfiguraciones.urlPagina + data.o_id_dclrcion;
              }
            } catch (error) {
              console.log(error);
            } finally {
              $waitPopup.remove();
            }
          } else {
            console.log("No cumple las validaciones.");
            alert("No cumple las validaciones.");
          }
        }
      }
    );
  }

  function adicionarOpcionesDeclaracion() {
    let botones = $('<div/>');
    let opciones = [
      {
        descripcion: "Regístrar",
        icono: "fa-save-as",
        funcion: gestionarDeclaracion,
        MostrarCodigoEstado: ""
      },
      {
        descripcion: "Aplicar Cambios",
        icono: "fa-save-as",
        funcion: gestionarDeclaracion,
        MostrarCodigoEstado: "REG"
      },
      {
        descripcion: "Imprimir",
        icono: "fa-print",
        funcion: generarReporte,
        MostrarCodigoEstado: "AUT"
      }
    ];

    opciones.forEach(opcion => {
      if (opcion.MostrarCodigoEstado === (jsonDeclaracion.CDGO_DCLRCION_ESTDO || '')) {
        var button = $('<button type="button"/>').addClass("t-Button t-Button--icon t-Button--iconRight lto40781883940593701_0 t-Button--hot");
        button.append(`<span class="t-Icon t-Icon--left fa ${opcion.icono}" aria-hidden="true"></span>`);
        button.append(`<span class="t-Button-label">${opcion.descripcion}</span><span class="t-Icon t-Icon--right fa ${opcion.icono}" aria-hidden="true"></span>`);
        botones.append(button);
        //Adicionamos la funcion
        $(button).on("click", opcion.funcion);
      }
    });

    $(`#${jsonConfiguraciones.regionId} .t-Region-buttons--bottom .t-Region-buttons-right`).append(botones);

  }

  function buscarAtributo(regiones, idAtributo) {
    let atributo;
    regiones.forEach(function (region) {
      let atributo2;
      if (region.ATRIBUTOS) {
        atributo2 = region.ATRIBUTOS.find(function (valueAtributo) {
          return valueAtributo.ID_FRMLRIO_RGION_ATRBTO == idAtributo;
        });
      }
      if (!atributo2) {
        if (region.SUBREGIONES) {
          atributo2 = buscarAtributo(region.SUBREGIONES, idAtributo);
          if (atributo2) {
            atributo = atributo2;
          }
        }
      } else {
        atributo = atributo2;
      }
    });
    return atributo;
  }

  function gestionarValorPorDefecto(items) {//Recibe un array de los atributos
    return new Promise(async function (resolve, reject) {
      for await (let item of items) {
        //Se valida el evento
        let idAtributo = item.id.match(new RegExp("ATR[0-9]+"))[0].match(new RegExp("[0-9]+"))[0];
        let fila = item.id.match(new RegExp("FLA[0-9]+"))[0].match(new RegExp("[0-9]+"))[0];
        let valorPorDefecto;
        let atributo = buscarAtributo(jsonDeclaracion.REGIONES, idAtributo);
        if (atributo) {
          if (atributo.VALORES) {
            valorPorDefecto = atributo.VALORES.find(function (valor) { return valor.FLA == fila });
            valorPorDefecto = valorPorDefecto ? valorPorDefecto["VLOR"] : null;
          }
        }
        if (item.value == "") {
          item.value = valorPorDefecto || atributo.VLOR_DFCTO;
        }
        /*JSON de gestion*/
        await actualizarJSON(item.id);
      }
      resolve(true);
    });
  }

  /*------------------Fin Utilidades------------------------*/

  /*----------------------Generar Formulario----------------*/
  function generarFormulario() {
    //Funcion para la generacion del formulario
    return new Promise(async function (resolve, reject) {
      let formulario;
      try {
        if (jsonDeclaracion.CDGO_TPO_VSLZCION == "E") {
          //Tipo Estatico
          formulario = await generarFormularioEstatico();
        } else if (jsonDeclaracion.CDGO_TPO_VSLZCION == "C") {
          //Tipo Colapsable
          formulario = await generarFormularioColapsable();
          adicionarEventosColapsable(formulario); //Adiciona los listener
        }

        await aplicarTema(jsonDeclaracion.TEMA, formulario); //Aplicamos el tema
        $("#" + jsonConfiguraciones.regionId + " .t-Region-body").append(
          formulario
        ); //Adicionamos el formulario al DOM

        adicionarEventos();

        //Opciones Declaracion
        if (jsonConfiguraciones.registraDeclaracion == "Y") {
          //adicionarOpciones();
          adicionarOpcionesDeclaracion();
        }

        resolve(true);
      } catch (error) {
        reject(error);
      }
    });
  }

  function generarFormularioEstatico() {
    return new Promise(async function (resolve, reject) {
      let formulario = document.createElement("div");

      for await (let region of jsonDeclaracion.REGIONES) {
        formulario = await generarRegion(region, formulario);
      }
      resolve(formulario);
    });
  }

  function generarFormularioColapsable() {
    return new Promise(async function (resolve, reject) {
      const formularioID = jsonDeclaracion.ID_FRMLRIO;
      /*container*/
      let divContainer = document.createElement("div");
      divContainer.id = "FRM" + formularioID;
      divContainer.setAttribute("class", "formulario");
      /*accordion*/
      let divAccordion = document.createElement("div");
      divAccordion.setAttribute("class", "accordionF");
      /*dl*/
      let dl = document.createElement("dl");
      for await (let region of jsonDeclaracion.REGIONES) {
        /*dt - Encabezado region*/
        let dt = document.createElement("dt");
        dt.setAttribute("data-region", "RGN" + region.ID_FRMLRIO_RGION);
        /*a*/
        let a = document.createElement("a");
        a.setAttribute("href", "#DD" + region.ID_FRMLRIO_RGION);
        a.setAttribute("aria-expanded", "false");
        a.setAttribute("aria-controls", "DD" + region.ID_FRMLRIO_RGION);
        a.setAttribute(
          "class",
          "accordionF-title accordionFTitle js-accordionFTrigger"
        );
        a.innerText = region.DSCRPCION;
        dt.appendChild(a);
        dl.appendChild(dt);
        /*dd - Cuerpo region*/
        let dd = document.createElement("dd");
        dd.setAttribute("data-region", "RGN" + region.ID_FRMLRIO_RGION);
        dd.setAttribute(
          "class",
          "accordionF-content accordionFItem is-collapsed"
        );
        dd.id = "DD" + region.ID_FRMLRIO_RGION;
        dd.setAttribute("aria-hidden", "true");
        dl.appendChild(await generarRegion(region, dd));
      }

      divAccordion.appendChild(dl);

      divContainer.appendChild(divAccordion);

      resolve(divContainer);
    });
  }

  function adicionarEventosColapsable(formulario) {
    //uses classList, setAttribute, and querySelectorAll
    //if you want this to work in IE8/9 youll need to polyfill these
    (function () {
      var d = formulario;
      var accordionToggles = d.querySelectorAll(".js-accordionFTrigger");
      var skipClickDelay;
      var setAriaAttr;
      var setAccordionAria;
      var switchAccordion;
      var touchSupported = "ontouchstart" in window;
      var pointerSupported = "pointerdown" in window;

      skipClickDelay = function (e) {
        e.preventDefault();
        e.target.click();
      };

      setAriaAttr = function (el, ariaType, newProperty) {
        el.setAttribute(ariaType, newProperty);
      };

      setAccordionAria = function (el1, el2, expanded) {
        switch (expanded) {
          case "true":
            setAriaAttr(el1, "aria-expanded", "true");
            setAriaAttr(el2, "aria-hidden", "false");
            break;
          case "false":
            setAriaAttr(el1, "aria-expanded", "false");
            setAriaAttr(el2, "aria-hidden", "true");
            break;
          default:
            break;
        }
      };
      //function
      switchAccordion = function (e) {
        e.preventDefault();
        var thisAnswer = e.target.parentNode.nextElementSibling;
        var thisQuestion = e.target;
        if (thisAnswer.classList.contains("is-collapsed")) {
          setAccordionAria(thisQuestion, thisAnswer, "true");
        } else {
          setAccordionAria(thisQuestion, thisAnswer, "false");
        }
        thisQuestion.classList.toggle("is-collapsed");
        thisQuestion.classList.toggle("is-expanded");
        thisAnswer.classList.toggle("is-collapsed");
        thisAnswer.classList.toggle("is-expanded");

        thisAnswer.classList.toggle("animateIn");
      };
      for (var i = 0, len = accordionToggles.length; i < len; i++) {
        if (touchSupported) {
          accordionToggles[i].addEventListener(
            "touchstart",
            skipClickDelay,
            false
          );
        }
        if (pointerSupported) {
          accordionToggles[i].addEventListener(
            "pointerdown",
            skipClickDelay,
            false
          );
        }
        accordionToggles[i].addEventListener("click", switchAccordion, false);
      }
    })();
  }

  function adicionarEventos() {
    /*$("#btnAgregarFila").on("click", function (e) {
      agregarFila(
        e.target.getAttribute("data-region"),
        e.target.getAttribute("data-nmroFlaMax")
      );
    });*/
    Array.from(document.querySelectorAll("[id *= btnAgregarFila]")).forEach(function (v) {
      v.addEventListener("click", function (e) {
        agregarFila(e.target.getAttribute("data-region"), e.target.getAttribute("data-nmroFlaMax"));
      });
    })
  }
  /*----------------------Fin Generar Formulario----------------*/

  /*----------------------Generar Region----------------*/
  function generarRegion(region, formulario) {
    return new Promise(async function (resolve, reject) {
      if (region.CDGO_RGION_TPO == "CES") {
        formulario = await generarRegionEstatica(region, formulario);
      } else if (region.CDGO_RGION_TPO == "CIN") {
        formulario = await generarCuadriculaInteractiva(region, formulario);
      }

      /*Subregiones*/
      if (region.SUBREGIONES) {
        for await (let subRegion of region.SUBREGIONES) {
          formulario = await generarRegion(subRegion, formulario);
        }
      }

      resolve(formulario);
    });
  }

  function generarRegionEstatica(region, formulario) {
    return new Promise(async function (resolve, reject) {
      const regionId = region.ID_FRMLRIO_RGION;
      /*Division atributos*/
      let divRow = document.createElement("div");
      divRow.id = "RGN" + regionId;
      divRow.setAttribute(
        "class",
        "form-container col col-" +
        (region.AMPLCION_CLMNA ? region.AMPLCION_CLMNA : 12)
      );
      /*Se recorren los atributos*/
      var divFila = document.createElement("div");
      divRow.appendChild(divFila);
      if (region.ATRIBUTOS) {
        for await (let atributo of region.ATRIBUTOS) {
          let vAtributo = atributo;

          /*Division de columna*/
          let divColumna = document.createElement("div");
          divColumna.setAttribute(
            "class",
            "container-input col col-" +
            (vAtributo.AMPLCION_CLMNA ? vAtributo.AMPLCION_CLMNA : 12)
          );

          /*Se ifentifica el atributo*/
          var idAtributo = "RGN" + regionId + "ATR" + vAtributo.ID_FRMLRIO_RGION_ATRBTO + "FLA1";

          divColumna.setAttribute("data-atributo", idAtributo);
          //Validamos si el campo es Oculto
          if (atributo.CDGO_ATRBTO_TPO !== "OCL") {
            /*Label atributo*/
            var divAtributo = document.createElement("label");
            divAtributo.textContent = vAtributo.NMBRE_DSPLAY;
            divAtributo.setAttribute("for", idAtributo);
            /*Indicador obligatorio*/
            if (atributo.INDCDOR_OBLGTRIO == "S") {
              var divAtributoObligatorio = document.createElement("label");
              divAtributoObligatorio.setAttribute("style", "color:red");
              divAtributoObligatorio.textContent = "(*)";
              divAtributo.appendChild(divAtributoObligatorio);
            }
            //Tooltip
            var spanTool = document.createElement("span");
            spanTool.setAttribute(
              "class",
              "fa fa-question-circle-o ayuda-icon tooltip"
            );

            spanTool.setAttribute("title", vAtributo.DSCRPCION);
            spanTool.setAttribute("aria-hidden", "true");
            divAtributo.appendChild(spanTool);

            if ((vAtributo.INDCDOR_ENLNEA || "N") === "S") {
              var divColumnaEnLinea = document.createElement("div");
              divColumnaEnLinea.setAttribute("class", "col col-6");
              divColumnaEnLinea.appendChild(divAtributo);
              divColumna.appendChild(divColumnaEnLinea);
            } else {
              divColumna.appendChild(divAtributo);
            }
          }

          /*Input del atributo*/
          var atributosItem = {
            CLSES: [],
            ID_ATRBTO: idAtributo,
            CDGO_ATRBTO_TPO: vAtributo.CDGO_ATRBTO_TPO,
            DATA_SQL: vAtributo.DATA_SQL,
            VLOR: vAtributo.VLOR_DFCTO,
            ATRBTOS: [],
            INDCDOR_EDTBLE: vAtributo.INDCDOR_EDTBLE,
            CNTDAD_MXMA_CRCTRES: vAtributo.CNTDAD_MXMA_CRCTRES
          };

          if (vAtributo.TPO_ORGN) {
            atributosItem.ATRBTOS.push({ "data-tporgen": vAtributo.TPO_ORGN });
          }
          if (vAtributo.ORGEN) {
            atributosItem.ATRBTOS.push({ "data-orgen": vAtributo.ORGEN });
          }
          if (vAtributo.MSCRA) {
            atributosItem.ATRBTOS.push({ "data-attrMask": vAtributo.MSCRA });
          }
          if (vAtributo.ORGN_LSTA_SQL) {
            atributosItem.ATRBTOS.push({
              "data-orgnLstasql": vAtributo.ORGN_LSTA_SQL
            });
          }
          atributosItem.ATRBTOS.push({ "data-fila": 1 });
          atributosItem.ATRBTOS.push({
            "data-attrRequerido": vAtributo.INDCDOR_OBLGTRIO
          });

          //atributosItem.ATRBTOS.push({ class: "input-formulario" });

          atributosItem.CLSES.push("input-formulario");
          if (atributo.ALNCION_VLOR) {
            if (atributo.ALNCION_VLOR == "R") {
              atributosItem.CLSES.push("alineacion_d");
            } else if (atributo.ALNCION_VLOR == "C") {
              atributosItem.CLSES.push("alineacion_c");
            }
          }


          if (vAtributo.LSTA_PRPDDES) {
            atributosItem.LSTA_PRPDDES = vAtributo.LSTA_PRPDDES;
          }

          var item = await generarItem(atributosItem);

          if ((vAtributo.INDCDOR_ENLNEA || "N") === "S") {
            var divColumnaEnLinea = document.createElement("div");
            divColumnaEnLinea.setAttribute("class", "col col-6");
            divColumnaEnLinea.appendChild(item);
            divColumna.appendChild(divColumnaEnLinea);
          } else {
            divColumna.appendChild(item);
          }

          if (vAtributo.INDCDOR_INCIA_NVA_FLA == "S") {
            divFila = document.createElement("div");
            divFila.setAttribute("class", "row-form col-12");
            divFila.appendChild(divColumna);
            divRow.appendChild(divFila);
          } else if (vAtributo.INDCDOR_INCIA_NVA_FLA == "N") {
            divFila.appendChild(divColumna);
          }
        }
      }
      formulario.appendChild(divRow);
      resolve(formulario);
    });
  }

  function generarCuadriculaInteractiva(region, formulario) {
    return new Promise(async function (resolve, reject) {
      /*Se define la region DIV*/
      var div = document.createElement("div");
      var regionId = region.ID_FRMLRIO_RGION;
      div.setAttribute("class", "container");
      div.setAttribute("data-inciaNuevaFila", region.INDCDOR_INCIA_NVA_FLA);

      region.NMRO_FLA_MIN ? div.setAttribute("data-nmro-fla-min", region.NMRO_FLA_MIN) : null;

      region.NMRO_FLA_MAX ? div.setAttribute("data-nmro-fla-max", region.NMRO_FLA_MAX) : null;

      div.id = "RGN" + regionId;
      /*Division cabecera cuadricula interactiva*/
      var divRow = document.createElement("div");
      divRow.setAttribute("class", "row");
      /*Titulo de la cuadricula*/
      var divColumna = document.createElement("div");
      divColumna.setAttribute("class", "col col-6");
      /*Division titulo del contenido*/
      var divTitulo = document.createElement("div");
      divTitulo.setAttribute("class", "table-title");
      /*titulo del contenido*/
      var elementoTitulo = document.createElement("h3");
      elementoTitulo.innerText = region.DSCRPCION;
      divTitulo.appendChild(elementoTitulo);
      divColumna.appendChild(divTitulo);
      divRow.appendChild(divColumna);
      /*Opciones de cuadricula*/
      if (region.INDCDOR_INCIA_NVA_FLA == "S") {
        divColumna = document.createElement("div");
        divColumna.setAttribute("class", "col col-6");

        /*Boton agregar fila*/

        var divBoton = document.createElement("button");
        divBoton.setAttribute("type", "button");
        divBoton.setAttribute(
          "class",
          "t-Button t-Button--icon t-Button--hot t-Button--iconLeft pull-right"
        );
        divBoton.setAttribute("id", "buttonAddRow");
        /*divBoton.setAttribute(
          "data-region",
          "agregarFila(" + regionId + "," + region.NMRO_FLA_MAX + ");"
        );*/
        divBoton.setAttribute("data-region", regionId);
        divBoton.setAttribute("data-nmroFlaMax", region.NMRO_FLA_MAX);

        divBoton.id = "btnAgregarFila" + regionId;
        /*Boton SPAN*/
        var divBotonSpan = document.createElement("span");
        divBotonSpan.setAttribute("aria-hidden", "true");
        divBotonSpan.setAttribute(
          "class",
          "t-Icon t-Icon--left fa fa-plus add-row"
        );
        divBotonSpan.textContent = "Adicionar";
        divBoton.appendChild(divBotonSpan);
        divColumna.appendChild(divBoton);
        divRow.appendChild(divColumna);
      }
      div.appendChild(divRow);

      /*Division cuadricula interactiva*/
      divRow = document.createElement("div");
      divRow.setAttribute("class", "row");
      divColumna = document.createElement("div");
      divColumna.setAttribute("class", "col col-12");
      /*Inicio de la tabla*/
      var tabla = document.createElement("table");
      tabla.setAttribute("class", "table-fill table-responsive");
      /*Thead*/
      var tablaCabecera = document.createElement("thead");

      /*tbody*/
      var tablaCuerpo = document.createElement("tbody");
      tablaCuerpo.setAttribute("class", "table-hover");
      var tablaFilas = [];

      /*tr*/
      var tr = document.createElement("tr");
      if (region.ATRIBUTOS) {
        /*th*/
        var th = document.createElement("th");
        for await (let valueA of region.ATRIBUTOS) {
          var arrayColumna = [];
          th = document.createElement("th");
          th.setAttribute("scope", "col");
          th.setAttribute("class", "text-" + valueA.ALNCION_CBCRA);

          let anchoColumna = ((valueA.AMPLCION_CLMNA || 12) * 100) / 12;

          if (valueA.CDGO_ATRBTO_TPO == "OCL") {
            th.setAttribute("style", `display:none !important; width:${anchoColumna}%;`);
          } else {
            th.setAttribute("style", `width:${anchoColumna}%;`);
          }


          th.textContent = valueA.NMBRE_DSPLAY;
          tr.appendChild(th);

          /*Filas*/
          if (valueA.VALORES) {
            valueA.VALORES.forEach(function (valueV) {
              /*tr-body*/
              var trBody = $(tablaCuerpo).find(
                '[id="RGN' + regionId + "FLA" + valueV.FLA + '"]'
              );
              if (trBody.length === 0) {
                trBody = document.createElement("tr");
                trBody.id = "RGN" + regionId + "FLA" + valueV.FLA;
                trBody.setAttribute("data-fila", valueV.FLA);
                tablaCuerpo.appendChild(trBody);
                tablaFilas.push(valueV.FLA);
              }
            });
          }
        }

        /*Indicador tabla editable*/
        if (region.INDCDOR_EDTBLE == "S") {
          th = document.createElement("th");
          th.setAttribute("scope", "col");
          th.setAttribute("class", "text-C");
          th.textContent = "Opciones";
          tr.appendChild(th);
        }

        /*Valores*/
        for await (let valueA of region.ATRIBUTOS) {
          for await (let valueF of tablaFilas) {
            var trBody = $(tablaCuerpo).find('[id="RGN' + regionId + "FLA" + valueF + '"]');
            if (trBody.length != 0) {
              var valores = valueA.VALORES ? valueA.VALORES.find(valueAt => valueAt.FLA == valueF) : undefined;
              if (valores) {
                /*td*/
                var td = document.createElement("td");
                td.setAttribute("data-label", valueA.DSCRPCION);
                td.setAttribute("class", "text-" + valueA.ALNCION_VLOR);
                /*Se ifentifica el atributo*/
                var idAtributo = "RGN" + regionId + "ATR" + valueA.ID_FRMLRIO_RGION_ATRBTO + "FLA" + valores.FLA;
                /*Input del atributo*/
                var atributosItem = {
                  CLSES: [],
                  ID_ATRBTO: idAtributo,
                  CDGO_ATRBTO_TPO: valueA.CDGO_ATRBTO_TPO,
                  DATA_SQL: valueA.DATA_SQL,
                  VLOR: valores.VLOR,
                  ATRBTOS: [],
                  INDCDOR_EDTBLE: valores.INDCDOR_EDTBLE
                };
                if (valores.TPO_ORGN) {
                  atributosItem.ATRBTOS.push({ "data-tporgen": valores.TPO_ORGN });
                }
                if (valores.ORGEN) {
                  atributosItem.ATRBTOS.push({ "data-orgen": valores.ORGEN });
                }
                if (valueA.MSCRA) {
                  atributosItem.ATRBTOS.push({ "data-attrMask": valueA.MSCRA });
                }
                if (valueA.ORGN_LSTA_SQL) {
                  atributosItem.ATRBTOS.push({ "data-orgnLstasql": valueA.ORGN_LSTA_SQL });
                }
                atributosItem.ATRBTOS.push({
                  "data-vlor": valores.ID_FRMLRIOS_RGN_ATRBT_VLR
                });
                atributosItem.ATRBTOS.push({ "data-fila": valores.FLA });
                atributosItem.ATRBTOS.push({ "data-attrRequerido": valueA.INDCDOR_OBLGTRIO });

                //atributosItem.ATRBTOS.push({ class: "input-formulario" });

                atributosItem.CLSES.push("input-formulario");
                if (valueA.ALNCION_VLOR) {
                  if (valueA.ALNCION_VLOR == "R") {
                    atributosItem.CLSES.push("alineacion_d");
                  } else if (valueA.ALNCION_VLOR == "C") {
                    atributosItem.CLSES.push("alineacion_c");
                  }
                }

                if (valueA.LSTA_PRPDDES) {
                  atributosItem.LSTA_PRPDDES = valueA.LSTA_PRPDDES;
                }
                if (valueA.CDGO_ATRBTO_TPO == "OCL") {
                  td.setAttribute("style", "display:none !important;");
                }
                var item = await generarItem(atributosItem);
                td.appendChild(item);
                trBody.append(td);
              } else {
                /*td*/
                var td = document.createElement("td");
                td.setAttribute("class", "text-" + valueA.ALNCION_VLOR);
                /*Se ifentifica el atributo*/
                var idAtributo = "RGN" + regionId + "ATR" + valueA.ID_FRMLRIO_RGION_ATRBTO + "FLA" + valueF;
                /*Input del atributo*/
                var atributosItem = {
                  CLSES: [],
                  ID_ATRBTO: idAtributo,
                  CDGO_ATRBTO_TPO: valueA.CDGO_ATRBTO_TPO,
                  DATA_SQL: valueA.DATA_SQL,
                  VLOR: valueA.VLOR_DFCTO,
                  ATRBTOS: [],
                  INDCDOR_EDTBLE: valueA.INDCDOR_EDTBLE
                };
                if (valueA.TPO_ORGN) {
                  atributosItem.ATRBTOS.push({ "data-tporgen": valueA.TPO_ORGN });
                }
                if (valueA.ORGEN) {
                  atributosItem.ATRBTOS.push({ "data-orgen": valueA.ORGEN });
                }
                if (valueA.MSCRA) {
                  atributosItem.ATRBTOS.push({ "data-attrMask": valueA.MSCRA });
                }
                if (valueA.ORGN_LSTA_SQL) {
                  atributosItem.ATRBTOS.push({ "data-orgnLstasql": valueA.ORGN_LSTA_SQL });
                }
                atributosItem.ATRBTOS.push({ "data-fila": valueF });
                atributosItem.ATRBTOS.push({ "data-attrRequerido": valueA.INDCDOR_OBLGTRIO });

                //atributosItem.ATRBTOS.push({ class: "input-formulario" });

                atributosItem.CLSES.push("input-formulario");
                if (valueA.ALNCION_VLOR) {
                  if (valueA.ALNCION_VLOR == "R") {
                    atributosItem.CLSES.push("alineacion_d");
                  } else if (valueA.ALNCION_VLOR == "C") {
                    atributosItem.CLSES.push("alineacion_c");
                  }
                }

                if (valueA.LSTA_PRPDDES) {
                  atributosItem.LSTA_PRPDDES = valueA.LSTA_PRPDDES;
                }
                if (valueA.CDGO_ATRBTO_TPO == "OCL") {
                  td.setAttribute("style", "display:none !important;");
                }
                var item = await generarItem(atributosItem);

                td.appendChild(item);
                trBody.append(td);
              }
            }
          }
        }
      }

      tablaCabecera.appendChild(tr);
      tabla.appendChild(tablaCabecera);
      tabla.appendChild(tablaCuerpo);

      divColumna.appendChild(tabla);
      divRow.appendChild(divColumna);
      div.appendChild(divRow);
      formulario.appendChild(div);

      resolve(formulario);
    });
  }

  /*----------------------Fin Generar Region----------------*/

  /*----------------------Generar Item----------------*/
  function adicionarPropiedadesItem(elemento, listaPropiedades) {
    return new Promise(function (resolve, reject) {
      listaPropiedades.forEach(propiedad => {
        if (propiedad.FNCION_PRPDAD) {
          elemento.setAttribute(propiedad.EVNTO, propiedad.FNCION_PRPDAD);
        }
        if (propiedad.CDGO_PRPDAD && propiedad.VLOR) {
          elemento.setAttribute(propiedad.CDGO_PRPDAD.toLowerCase(), propiedad.VLOR);
        }
      });
      resolve(elemento);
    });
  }

  function generarItem(atributosItem) {
    return new Promise(async function (resolve, reject) {
      var divInput;
      switch (atributosItem.CDGO_ATRBTO_TPO) {
        case "TXT":
          divInput = document.createElement("input");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          divInput.setAttribute("type", "text");
          divInput.setAttribute("size", "20");
          if (atributosItem.CNTDAD_MXMA_CRCTRES) {
            divInput.setAttribute(
              "maxlength",
              atributosItem.CNTDAD_MXMA_CRCTRES
            );
          }
          //divInput.setAttribute("value", atributosItem.VLOR);
          if (
            atributosItem.INDCDOR_EDTBLE == "N" &&
            jsonConfiguraciones.aplicaRestricciones == "Y"
          ) {
            divInput.disabled = true;
            divInput.style.backgroundColor = "#E7E7E7";
          }
          atributosItem.ATRBTOS.forEach(function (value, index) {
            divInput.setAttribute(Object.keys(value), Object.values(value));
          });
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          divInput.value = atributosItem.VLOR || "";
          break;
        case "OCL":
          divInput = document.createElement("input");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          divInput.setAttribute("type", "hidden");
          divInput.setAttribute("size", "20");
          divInput.setAttribute("maxlength", "2000");
          //divInput.setAttribute("value", atributosItem.VLOR);
          if (atributosItem.INDCDOR_EDTBLE == "N" && jsonConfiguraciones.aplicaRestricciones == "Y") {
            divInput.disabled = true;
            divInput.style.backgroundColor = "#E7E7E7";
          }
          atributosItem.ATRBTOS.forEach(function (value, index) {
            divInput.setAttribute(Object.keys(value), Object.values(value));
          });
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          divInput.value = atributosItem.VLOR || "";
          break;
        case "FCH":
          divInput = document.createElement("input");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          divInput.setAttribute("type", "text");
          divInput.setAttribute("size", "20");
          //divInput.setAttribute("value", atributosItem.VLOR);
          if (
            atributosItem.INDCDOR_EDTBLE == "N" &&
            jsonConfiguraciones.aplicaRestricciones == "Y"
          ) {
            divInput.disabled = true;
            divInput.style.backgroundColor = "#E7E7E7";
          }
          atributosItem.ATRBTOS.forEach(function (value, index) {
            divInput.setAttribute(Object.keys(value), Object.values(value));
          });
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          divInput.value = atributosItem.VLOR || "";
          break;
		case "FCM":
          divInput = document.createElement("input");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          divInput.setAttribute("type", "text");
          divInput.setAttribute("size", "20");
          //divInput.setAttribute("value", atributosItem.VLOR);
          if (
            atributosItem.INDCDOR_EDTBLE == "N" &&
            jsonConfiguraciones.aplicaRestricciones == "Y"
          ) {
            divInput.disabled = true;
            divInput.style.backgroundColor = "#E7E7E7";
          }
          atributosItem.ATRBTOS.forEach(function (value, index) {
            divInput.setAttribute(Object.keys(value), Object.values(value));
          });
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          divInput.value = atributosItem.VLOR || "";
          break;
        case "NUM":
          divInput = document.createElement("input");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          divInput.setAttribute("type", "number");
          divInput.setAttribute("size", "20");
          divInput.setAttribute("step", "any");
          if (atributosItem.CNTDAD_MXMA_CRCTRES) {
            divInput.setAttribute(
              "maxlength",
              atributosItem.CNTDAD_MXMA_CRCTRES
            );
          }
          //divInput.setAttribute("value", atributosItem.VLOR);
          if (
            atributosItem.INDCDOR_EDTBLE == "N" &&
            jsonConfiguraciones.aplicaRestricciones == "Y"
          ) {
            divInput.disabled = true;
            divInput.style.backgroundColor = "#E7E7E7";
          }
          atributosItem.ATRBTOS.forEach(function (value, index) {
            divInput.setAttribute(Object.keys(value), Object.values(value));
          });
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          divInput.value = atributosItem.VLOR || "";
          break;
        case "DSP":
          divInput = document.createElement("p");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          divInput.setAttribute("data-dsp", "input-formulario");
          divInput.innerText = atributosItem.VLOR || "";
          divInput.setAttribute("data-value", atributosItem.VLOR || "");
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          break;
        case "SLQ":
          divInput = document.createElement("select");
          divInput.id = atributosItem.ID_ATRBTO;
          divInput.setAttribute("data-tpovlor", atributosItem.CDGO_ATRBTO_TPO);
          if (
            atributosItem.INDCDOR_EDTBLE == "N" &&
            jsonConfiguraciones.aplicaRestricciones == "Y"
          ) {
            divInput.disabled = true;
            divInput.style.backgroundColor = "#E7E7E7";
          }
          atributosItem.ATRBTOS.forEach(function (value, index) {
            divInput.setAttribute(Object.keys(value), Object.values(value));
          });
          divInput.setAttribute(
            "class",
            "input-formulario select2-input-formulario"
          );
          /*Se incluyen los option*/

          divInput.appendChild(
            await generarItemOption({ VALUE: "", TEXT: "-Seleccionar-" })
          );
          if (atributosItem.DATA_SQL) {
            for await (let value of atributosItem.DATA_SQL/*.sort(function (a, b) {
              return a.TEXT.toUpperCase().localeCompare(b.TEXT.toUpperCase());
            })*/) {
              divInput.appendChild(await generarItemOption(value));
            }
          }
          divInput.value = atributosItem.VLOR || "";
          //Adicionamos las propiedades
          if (atributosItem.LSTA_PRPDDES) {
            divInput = await adicionarPropiedadesItem(
              divInput,
              atributosItem.LSTA_PRPDDES
            );
          }
          break;
      }
      atributosItem.CLSES.forEach(function (vClase) {
        divInput.classList.add(vClase)
      });
      resolve(divInput);
    });
  }

  function generarItemOption(p_option) {
    return new Promise(function (resolve, reject) {
      var divInputOption = document.createElement("option");
      divInputOption.setAttribute("value", p_option.VALUE);
      divInputOption.textContent = p_option.TEXT;
      resolve(divInputOption);
    });
  }
  /*----------------------Fin Generar Item----------------*/

  /*----------------------Generar Fila--------------------*/
  async function agregarFila(idRegion, numeroMaxFilas) {
    /* verificar si el parametro numeroMaxFilas es null  si no lo es si mandar la funcion fnc_CntrFlas */
    if (numeroMaxFilas === null) {
      var contarFilass = "N";
    } else {
      var contarFilass = contarFilas(idRegion, numeroMaxFilas);
    }

    if (contarFilass == "N") {
      try {
        var fila, x;
        var arregloFilas = [];
        $("#RGN" + idRegion + ">.row table.table-fill tr[id]").each(function (i, this_) {
          arregloFilas.push($(this_).data("fila"));
        });
        arregloFilas.sort();
        if (arregloFilas.length > 0) {
          x = arregloFilas.reduce(function (a, b) {
            var r = a ? a + 1 : 1;
            if (r != b) {
              fila = r;
            }
            return b;
          });
        }

        fila = arregloFilas[0] !== 1 ? 1 : fila ? fila : x + 1;

        /*Funcion identificar region*/
        var region = await consultarRegion(jsonDeclaracion.REGIONES, idRegion);
        if (region) {
          await generarFila(fila, region, idRegion);
          init();
        }

        $("#btnEliminarFila" + "RGN" + idRegion + "FLA" + fila).on(
          "click",
          function (e) {
            eliminarFila(e.target.getAttribute("data-regionFila"));
          }
        );
      } catch (e) {
        console.log(e);
      }
    } else if (contarFilass == "S") {
      mostrarMensajeError("No se Pueden Adicionar mas Registros");
    }
  }

  function generarFila(fila, region, idRegion) {
    return new Promise(async function (resolve, reject) {
      var vTr = document.createElement("tr"); //Elemento tr
      vTr.id = "RGN" + idRegion + "FLA" + fila;
      vTr.setAttribute("data-fila", fila);

      for await (let valueA of region.ATRIBUTOS) {
        var vTd = document.createElement("td"); //Elemento td
        vTd.setAttribute("class", "text-" + valueA.ALNCION_VLOR);
        vTd.setAttribute("data-label", valueA.DSCRPCION);
        var vIdAtributo = "RGN" + idRegion + "ATR" + valueA.ID_FRMLRIO_RGION_ATRBTO + "FLA" + fila; //Se ifentifica el atributo
        var vAtributosItem = {
          //Input del atributo
          CLSES: [],
          ID_ATRBTO: vIdAtributo,
          CDGO_ATRBTO_TPO: valueA.CDGO_ATRBTO_TPO,
          DATA_SQL: valueA.DATA_SQL,
          VLOR: valueA.VLOR_DFCTO,
          ATRBTOS: [],
          INDCDOR_EDTBLE: valueA.INDCDOR_EDTBLE,
          CNTDAD_MXMA_CRCTRES: valueA.CNTDAD_MXMA_CRCTRES
        };
        if (valueA.TPO_ORGN) {
          vAtributosItem.ATRBTOS.push({ "data-tporgen": valueA.TPO_ORGN });
        }
        if (valueA.ORGEN) {
          vAtributosItem.ATRBTOS.push({ "data-orgen": valueA.ORGEN });
        }
        if (valueA.MSCRA) {
          vAtributosItem.ATRBTOS.push({ "data-attrMask": valueA.MSCRA });
        }
        if (valueA.ORGN_LSTA_SQL) {
          vAtributosItem.ATRBTOS.push({
            "data-orgnLstasql": valueA.ORGN_LSTA_SQL
          });
        }
        vAtributosItem.ATRBTOS.push({ "data-fila": fila });
        vAtributosItem.ATRBTOS.push({
          "data-attrRequerido": valueA.INDCDOR_OBLGTRIO
        });

        //vAtributosItem.ATRBTOS.push({ class: "input-formulario" });

        vAtributosItem.CLSES.push("input-formulario");
        if (valueA.ALNCION_VLOR) {
          if (valueA.ALNCION_VLOR == "R") {
            vAtributosItem.CLSES.push("alineacion_d");
          } else if (valueA.ALNCION_VLOR == "C") {
            vAtributosItem.CLSES.push("alineacion_c");
          }
        }

        if (valueA.CDGO_ATRBTO_TPO == "OCL") {
          vTd.setAttribute("style", "display:none !important;");
        }

        if (valueA.LSTA_PRPDDES) {
          vAtributosItem.LSTA_PRPDDES = valueA.LSTA_PRPDDES;
        }

        var item = await generarItem(vAtributosItem);

        vTd.appendChild(item);
        vTr.appendChild(vTd);
      }
      var vTd = document.createElement("td"); //Elemento td del boton eliminar fila
      vTd.setAttribute("class", "text-C");
      var boton = document.createElement("button"); //Elemento boton eliminar fila
      boton.id = "btnEliminarFila" + "RGN" + idRegion + "FLA" + fila;
      boton.setAttribute("type", "button");
      boton.setAttribute("title", "Eliminar");
      boton.setAttribute("aria-label", "Eliminar");
      boton.setAttribute(
        "class",
        "t-Button t-Button--noLabel t-Button--icon t-Button--danger t-Button--simple"
      );
      boton.setAttribute("data-regionFila", "RGN" + idRegion + "FLA" + fila);

      var span = document.createElement("span"); //Elemento span
      span.setAttribute("aria-hidden", "true");
      span.setAttribute("class", "t-Icon fa fa-trash");
      boton.appendChild(span);
      vTd.appendChild(boton);
      vTr.appendChild(vTd);

      $("#RGN" + idRegion + ">.row table.table-fill").append(vTr); //Se agrega el elemento tr a la region

      for await (let vInput of (Array.from(vTr.querySelectorAll('.input-formulario')))) {
        await aplicar(vInput);
      };

      resolve(true);
    });
  }

  function eliminarFila(idFila) {
    apex.message.confirm(
      "Esta seguro de eliminar el registro ?",
      async function (okPressed) {
        if (okPressed) {
          //var inputs = Array.from($('#' + idFila + ' .input-formulario'));
          var inputs = Array.from($("#" + idFila + " .input-formulario")).map(
            function (valuei) {
              return $(valuei).attr("id");
            }
          );
          $("#" + idFila).remove();

          for await (let valuei of inputs) {
            /*Origen*/
            await validarDependencias(valuei);
          }
          /*ActalizarJSON*/
          if (jsonDeclaracion.VALORES_GESTION) {
            jsonDeclaracion.VALORES_GESTION.filter(function (valueVG) {
              return (
                "RGN" + valueVG.ID_FRMLRIO_RGION + "FLA" + valueVG.FLA == idFila
              );
            }).forEach(function (valueVGF) {
              valueVGF.ACCION = valueVGF.OLD ? "D" : undefined;
            });
          }
        }
      }
    );
  }
  /*----------------------Fin Generar Fila--------------------*/

  /*----------------------Funciones para la impresion de la declaración--------------------*/

  const ext = {
    "application/msword": ".doc",
    "application/pdf": ".pdf",
    "application/rtf": ".rtf",
    "application/vnd.ms-excel": ".xls",
    "application/vnd.ms-powerpoint": ".ppt",
    "application/x-7z-compressed": ".7z",
    "application/x-rar-compressed": ".rar",
    "application/zip": ".zip"
  };
  var VALORES_GESTION;

  /**
   * Funcion para generar el reporte en formato pdf 
   * @param {Number} declaracion 
   */
  async function generarReporte() {
    let $waitPopup = apex.widget.waitPopup();
    try {
      //var data = await ejecutarProcesoAjax({ f01: "gestionarReporte" });

      var data = await ejecutarProcesoAjax2({
        p_accion: "gestionarReporte",
        p_cdgo_clnte: jsonConfiguraciones["codigoCliente"],
        p_id_dclrcion: jsonConfiguraciones["idDeclaracion"],
        p_id_sjto_impsto: jsonConfiguraciones["SujetoTributo"]
      });

      VALORES_GESTION = JSON.parse(data.valores)
      var html = `<div><div class="container-fluid">${data.html}</div></div>`;
      html = reemplazarHtml(html);
      var elm = VALORES_GESTION.find((f) => { return f.TPO === 'R' });
      var htmla = '';
      if (elm) {
        html = $(`<div>${html}</div>`);
        var alink = $(html).find(`:regex(data-elm,^${elm.CDGO}$)`);
        if (alink.length > 0) {
          JSON.parse(elm.VALUE).forEach((elmt, index, arr) => {
            var clone = $(html).clone();
            var it = $(clone).find(`:regex(data-elm,^${elm.CDGO}$)`);
            $(it).text(elmt.valor || '');
            htmla += `${$(clone).html()}${(index === arr.length - 1) ? '' : '<div class="salto"></div>'}`;
          });
        }
      }

      let a = document.createElement("a");
      document.body.appendChild(a);
      var d = { filename: `declaracion_${new Date().getTime()}` };
      //var urlServer = `${window.location.protocol}//${window.location.hostname}:8000/generarPdf`;
      var urlServer = `${window.location.protocol}//${window.location.hostname}${window.location.port ? '8000' : ''}/generarPdf`;
      let v_blob = await fecth_async(urlServer, { 'html': htmla, 'header': '' });
      var mimetype = v_blob.type.toLowerCase().split(';')[0];
      d.filename = d.filename + ext[mimetype];
      let v_url = window.URL.createObjectURL(v_blob);
      a.download = d.filename;
      a.href = v_url;
      a.click();
      document.body.removeChild(a);
      window.URL.revokeObjectURL(v_url);
    } catch (error) {
      console.log(error);
    } finally {
      $waitPopup.remove();
    }
  }

  /*----------------------FIN Funciones para la impresion de la declaración--------------------*/

  return {
    //Funciones publicas

    initialize: async function (defaults) {
      //jsonConfiguraciones = defaults;
      await obtenerFormulario(defaults);
	  
	  calcularAtributosDeclaracion();
	  
    },
    /*Funcion para validar formulario*/
    validaFormulario: function () {
      var v_vldcnes = true,
        v_rqrdos = true,
        v_mnofla = true;
      if (jsonConfiguraciones.validaCamposRequeridos === "Y") {
        v_vldcnes = ejecutarValidaciones(jsonConfiguraciones);
      }
      if (jsonConfiguraciones.ejecutaValidaciones === "Y") {
        v_rqrdos = validarRequeridos();
      }
      if (jsonConfiguraciones.validaNumeroMinFilas === "Y") {
        v_mnofla = validarMinimoFilas();
      }
      if (v_rqrdos && v_mnofla && v_vldcnes) {
        if (jsonDeclaracion.VALORES_GESTION) {
          actualizarJSONDisplay();
          return true;
        }
        return true;
      } else {
        return false;
      }
    },
    getJSON: function () {
      return jsonDeclaracion;
    },
    /**
   * Función para realizar la correspondencia de datos entre el html y los valores de gestión
   * @param {String} html 
   */
    reemplazarHtml: function (html, VALORES_GESTION) {
      var objHtml = $(html);
      var regiones = Array.from($(objHtml).find('[data-fla="X"]')).map(m => $(m).data('rgn')).filter((f, i, a) => a.indexOf(f) === i);
      regiones.forEach((region) => {
        var filas = VALORES_GESTION.filter((f) => {
          return new RegExp(`RGN${region}`).test(f.ID);
        }).map(m => m.FLA).filter((f, i, a) => a.indexOf(f) === i).sort();

        var d = Array.from($(objHtml).find(`[data-fla="X"][data-rgn="${region}"]`)).map(m => m.id).filter((f, i, a) => a.indexOf(f) === i);
        if (d.length > 0) {
          Array.from($(objHtml).find(`[id="${d[0]}"]`)).forEach(elm => {
            var tr = $(elm).parents('tr');
            if (tr.length > 0) {
              var tbody = $(elm).parents('tbody');
              filas.forEach(fila => {
                var clone = $(tr).clone();
                Array.from($(clone).find('[id^="RGN"]')).forEach(a => {
                  var id = $(a).attr('id');
                  id = id.replace('X', fila);
                  $(a).attr('id', id);
                });
                $(clone).appendTo(tbody);
              });
            }
            $(tr).remove();
          })
        }
      });

      Array.from($(objHtml).find(':regex(id,^RGN[0-9]+ATR[0-9]+FLA[0-9]+$)')).forEach(elm => {
        var id = $(elm).attr('id');
        var data = VALORES_GESTION.find((f) => { return f.ID === id });
        $(elm).text(data ? data.DISPLAY : '');
      });

      Array.from($(objHtml).find(':regex(id,^RGN[0-9]+ATR[0-9]+FLAX+$)')).forEach(elm => {
        var id = $(elm).attr('id');
        var region = $(elm).data('rgn');
        var fila = VALORES_GESTION.filter((f) => {
          return new RegExp(`RGN${region}`).test(f.ID);
        }).map(m => m.FLA).filter((f, i, a) => a.indexOf(f) === i)[0];
        id = id.replace('X', fila);
        var data = VALORES_GESTION.find((f) => { return f.ID === id });
        $(elm).text(data ? data.DISPLAY : '');
      });

      Array.from($(objHtml).find(':regex(id, CDOBRRA)')).forEach(elm => {
        var id = $(elm).attr('id');
        var data = VALORES_GESTION.find((f) => { return f.ID === id });
        $(elm).text(data ? data.OLD : '');
      });

      var elems = VALORES_GESTION.filter(f => f.CDGO && f.TPO !== 'R');
      elems.forEach(elm => {
        Array.from($(objHtml).find(`:regex(data-elm, ^${elm.CDGO}$)`)).forEach(a => {
          elm.TPO === 'H' ? $(a).html(elm.VALUE) : $(a).text(elm.VALUE);
        });
      });

      Array.from($(objHtml).find('.table-bordered')).forEach(elm => {
        $(elm).removeClass('table-bordered');
      });
      return $(objHtml).html();
    },
    /**
   * Función para descargar un archivo por peticion al servidor
   * @param {String} url 
   * @param {JSON} data 
   */
    fecth_async: function (url, data) {
      var searchParams = Object.keys(data).map((key) => {
        return encodeURIComponent(key) + '=' + encodeURIComponent(data[key]);
      }).join('&');
      return fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
        },
        body: searchParams
      }).then(resp => {
        return resp.blob();
      });
    }
  };
})();
