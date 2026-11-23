require_relative '../errores/errores_api'

class EstadoDisponible
  USER_HANDLE_REGEX = /@(\w+)/

  def procesar(usuario, mensaje, conector_api, proveedor_ia)
    procesar_mensaje_segun_intencion(usuario, mensaje, conector_api, proveedor_ia)
  end

  private

  def procesar_mensaje_segun_intencion(usuario, mensaje, conector_api, proveedor_ia)
    procesamiento = proveedor_ia.interpretar_intencion(mensaje)
    send(procesamiento, usuario, mensaje, conector_api, proveedor_ia)
  end

  def procesar_mensaje_tipos_de_sugerencias(_usuario, _mensaje, _conector_api, _proveedor_ia)
    GeneradorMensajes.generar_mensaje_tipos_de_sugerencias
  end

  def procesar_mensaje_sugerencia_solo_quiero_distender(usuario, _mensaje, conector_api, _proveedor_ia)
    sugerencias = conector_api.obtener_sugerencia_solo_quiero_distender_para(usuario)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias if sugerencias.empty?

    GeneradorMensajes.generar_mensaje_sugerencia_solo_quiero_distender(sugerencias)
  rescue SugerenciasNoDisponiblesError
    GeneradorMensajes.generar_mensaje_sin_sugerencias
  end

  def procesar_mensaje_sugerencia_salir_de_confort(usuario, _mensaje, conector_api, _proveedor_ia)
    sugerencias = conector_api.obtener_sugerencia_salir_de_confort_para(usuario)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias if sugerencias.empty?

    GeneradorMensajes.generar_mensaje_sugerencia_salir_de_confort(sugerencias)
  rescue SugerenciasNoDisponiblesError
    GeneradorMensajes.generar_mensaje_sin_sugerencias
  end

  def procesar_mensaje_sugerencia_juntarse(usuario, mensaje, conector_api, _proveedor_ia)
    user_handle = mensaje[USER_HANDLE_REGEX, 1]
    return GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_otro_usuario if user_handle.nil?

    titulo, vio_contenido = conector_api.obtener_sugerencia_juntarse_para(usuario, user_handle)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias if titulo.nil?
    return GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_peliculas_vistas(titulo) unless vio_contenido

    GeneradorMensajes.generar_mensaje_sugerencia_juntarse(user_handle, titulo)
  rescue UsuarioNoRegistradoError
    GeneradorMensajes.generar_mensaje_sugerencia_juntarse_usuario_no_registrado
  end
end
