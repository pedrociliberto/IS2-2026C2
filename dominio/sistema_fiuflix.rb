require_relative '../presentacion/generador_mensajes'
require_relative '../dominio/usuario'
require_relative '../dominio/errores/errores_api'
require_relative '../dominio/errores/errores_ia'
require_relative 'estados/estado_disponible'
require_relative 'estados/estado_registrando'
require_relative 'estados/estado_calificando'

class SistemaFiuFlix
  SEPARADOR_CALLBACK_DATA = ':'.freeze
  DECISION_AHORA_NO = 'ahora_no'.freeze
  TIPOS_NOVEDADES = { 'peliculas' => 'películas', 'series' => 'series', 'miniseries' => 'miniseries' }.freeze

  def initialize(conector_api, proveedor_ia)
    @conector_api = conector_api
    @proveedor_ia = proveedor_ia
  end

  def manejar_mensaje(chat_id, mensaje, user_handle = nil)
    usuario = @conector_api.recuperar_usuario_con_chat_id(chat_id)
    return procesar_mensaje_de_bienvenida(chat_id, user_handle) if es_primer_mensaje?(usuario)

    usuario = sincronizar_user_handle(usuario, user_handle)
    procesar_mensaje_de(usuario, mensaje)
  rescue ApiDesconectadaError, ErrorInesperadoApiError
    GeneradorMensajes.generar_mensaje_error_inesperado
  rescue IaNoDisponibleError
    GeneradorMensajes.generar_mensaje_mucha_demanda
  end

  def procesar_calificacion(chat_id, callback_data)
    usuario = Usuario.new(chat_id, EstadoDisponible.new)
    datos_usuario = @conector_api.recuperar_datos_usuario(usuario)
    _, id_contenido, puntaje = parsear_callback(callback_data)
    @conector_api.calificar_contenido(datos_usuario.email, id_contenido, puntaje.to_i)

    GeneradorMensajes.generar_mensaje_confirmacion_calificacion(puntaje)
  rescue ApiDesconectadaError, ErrorInesperadoApiError
    GeneradorMensajes.generar_mensaje_error_inesperado
  rescue SolicitudCalificacionNoEncontradaError
    nil
  end

  def enviar_solicitud_de_calificacion_pendiente(chat_id)
    enviar_solicitud_de_calificacion_desde_conector(chat_id)
  rescue ApiDesconectadaError, ErrorInesperadoApiError
    GeneradorMensajes.generar_mensaje_error_inesperado
  end

  def procesar_novedades(chat_id, callback_data)
    _, tipo = parsear_callback(callback_data)
    novedades = @conector_api.obtener_novedades_para(Usuario.new(chat_id, EstadoDisponible.new), tipo)
    GeneradorMensajes.generar_mensaje_novedades(TIPOS_NOVEDADES.fetch(tipo), novedades)
  rescue SinNovedadesError
    GeneradorMensajes.generar_mensaje_sin_novedades
  rescue ApiDesconectadaError, ErrorInesperadoApiError
    GeneradorMensajes.generar_mensaje_error_inesperado
  end

  def procesar_decision_contenido_compartido(chat_id, callback_data)
    decision, titulo = callback_data.split(SEPARADOR_CALLBACK_DATA, 2)
    return GeneradorMensajes.generar_mensaje_contenido_compartido_ahora_no(titulo) if decision == DECISION_AHORA_NO

    usuario = Usuario.new(chat_id, EstadoDisponible.new)
    titulo_agregado = @conector_api.agregar_a_mi_lista(usuario, titulo)
    GeneradorMensajes.generar_mensaje_contenido_agregado_a_mi_lista(titulo_agregado)
  rescue ContenidoYaEnMiListaError => e
    GeneradorMensajes.generar_mensaje_contenido_ya_en_mi_lista(e.titulo)
  rescue ApiDesconectadaError, ErrorInesperadoApiError
    GeneradorMensajes.generar_mensaje_error_inesperado
  end

  private

  def es_primer_mensaje?(usuario)
    usuario.nil?
  end

  def procesar_mensaje_de(usuario, mensaje)
    usuario.procesar_mensaje_segun_estado(mensaje, @conector_api, @proveedor_ia)
  end

  def sincronizar_user_handle(usuario, user_handle)
    return usuario if usuario.user_handle == user_handle

    usuario_actualizado = Usuario.new(usuario.chat_id, usuario.estado, user_handle)
    @conector_api.guardar_usuario(usuario_actualizado)
    usuario_actualizado
  end

  def procesar_mensaje_de_bienvenida(chat_id, user_handle)
    @conector_api.guardar_usuario(Usuario.new(chat_id, EstadoRegistrando.new, user_handle))
    GeneradorMensajes.generar_mensaje_bienvenida
  end

  def enviar_solicitud_de_calificacion_desde_conector(chat_id)
    @conector_api.reenviar_solicitud_de_calificacion(chat_id)
  end

  def parsear_callback(callback_data)
    callback_data.split(SEPARADOR_CALLBACK_DATA)
  end
end
