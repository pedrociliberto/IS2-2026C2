require_relative '../presentacion/generador_mensajes'
require_relative '../presentacion/generador_mensajes_con_opciones'
require_relative '../presentacion/generador_mensajes_markdown'
require_relative '../dominio/usuario'
require_relative '../dominio/errores/errores_api'
require_relative '../dominio/errores/errores_ia'

class SistemaFiuFlix
  METODOS_ERROR = {
    EmailInvalidoError => :generar_mensaje_error_registro_email_invalido,
    NombreApellidoVacioError => :generar_mensaje_error_registro_nombre_apellido_vacio,
    NombreApellidoConNumerosError => :generar_mensaje_error_registro_nombre_apellido_con_numeros,
    EmailYaRegistradoError => :generar_mensaje_error_registro_email_ya_registrado,
    DatosRegistroNoReconocidosError => :generar_mensaje_error_registro_datos_no_reconocidos
  }.freeze

  PROCESAMIENTOS_POR_ESTADO = {
    registrando: :procesar_mensaje_de_registro,
    disponible: :procesar_mensaje_segun_intencion,
    calificando: :procesar_mensaje_calificando
  }.freeze

  SEPARADOR_CALLBACK_DATA = ':'.freeze

  TIPOS_NOVEDADES = { 'peliculas' => 'películas', 'series' => 'series', 'miniseries' => 'miniseries' }.freeze
  PREFIJO_CALLBACK_NOVEDADES = 'novedades'.freeze

  USER_HANDLE_REGEX = /@(\w+)/

  def initialize(conector_api, proveedor_ia)
    @conector_api = conector_api
    @proveedor_ia = proveedor_ia
  end

  def manejar_mensaje(chat_id, mensaje, user_handle = nil)
    usuario = @conector_api.recuperar_usuario_con_chat_id(chat_id)
    return procesar_mensaje_de_bienvenida(chat_id, user_handle) if es_primer_mensaje?(usuario)

    usuario = sincronizar_user_handle(usuario, user_handle)
    procesar_mensaje_de(usuario, mensaje)
  rescue ApiDesconectadaError
    GeneradorMensajes.generar_mensaje_error_inesperado
  end

  def procesar_calificacion(chat_id, callback_data)
    usuario = Usuario.new(chat_id, :calificando)
    datos_usuario = @conector_api.recuperar_datos_usuario(usuario)
    _, id_contenido, puntaje = parsear_callback(callback_data)
    @conector_api.calificar_contenido(datos_usuario.email, id_contenido, puntaje.to_i)

    GeneradorMensajes.generar_mensaje_confirmacion_calificacion(puntaje)
  rescue ApiDesconectadaError
    GeneradorMensajes.generar_mensaje_error_inesperado
  rescue SolicitudCalificacionNoEncontradaError
    nil
  end

  def enviar_solicitud_de_calificacion_pendiente(chat_id)
    enviar_solicitud_de_calificacion_desde_conector(chat_id)
  rescue ApiDesconectadaError
    GeneradorMensajes.generar_mensaje_error_inesperado
  end

  def procesar_novedades(chat_id, callback_data)
    _, tipo = parsear_callback(callback_data)
    novedades = @conector_api.obtener_novedades_para(Usuario.new(chat_id, :disponible), tipo)
    GeneradorMensajes.generar_mensaje_novedades(TIPOS_NOVEDADES.fetch(tipo), novedades)
  rescue SinNovedadesError
    GeneradorMensajes.generar_mensaje_sin_novedades
  rescue ApiDesconectadaError
    GeneradorMensajes.generar_mensaje_error_inesperado
  end

  private

  def es_primer_mensaje?(usuario)
    usuario.nil?
  end

  def procesar_mensaje_de(usuario, mensaje)
    metodo = PROCESAMIENTOS_POR_ESTADO.fetch(usuario.estado) do
      raise NoHayProcesamientoParaEstadoError
    end

    send(metodo, usuario, mensaje)
  end

  def sincronizar_user_handle(usuario, user_handle)
    return usuario if usuario.user_handle == user_handle

    usuario_actualizado = Usuario.new(usuario.chat_id, usuario.estado, user_handle)
    @conector_api.guardar_usuario(usuario_actualizado)
    usuario_actualizado
  end

  def procesar_mensaje_de_bienvenida(chat_id, user_handle)
    @conector_api.guardar_usuario(Usuario.new(chat_id, :registrando, user_handle))
    GeneradorMensajes.generar_mensaje_bienvenida
  end

  def procesar_mensaje_de_registro(usuario, mensaje)
    datos_registro = @proveedor_ia.parsear_datos_registro(mensaje)
    @conector_api.registrar_datos_usuario(usuario, datos_registro)
    usuario.actualizar_estado(:disponible)
    @conector_api.guardar_usuario(usuario)
    GeneradorMensajes.generar_mensaje_confirmacion_registro
  rescue StandardError => e
    metodo_error = METODOS_ERROR.fetch(e.class, :generar_mensaje_error_inesperado)
    GeneradorMensajes.send(metodo_error)
  end

  def procesar_mensaje_segun_intencion(usuario, mensaje)
    procesamiento = @proveedor_ia.interpretar_intencion(mensaje)
    send(procesamiento, usuario, mensaje)
  end

  def procesar_mensaje_calificando(usuario, _mensaje)
    enviar_solicitud_de_calificacion_desde_conector(usuario.chat_id)
    nil
  end

  def procesar_mensaje_tipos_de_sugerencias(_usuario, _mensaje)
    GeneradorMensajes.generar_mensaje_tipos_de_sugerencias
  end

  def procesar_mensaje_sugerencia_solo_quiero_distender(usuario, _mensaje)
    # Nota: No hubo que modelar contenidos a nivel bot dado que solo se maneja su título,
    # de forma que modelarlos como un string es suficiente para un bot "tonto" como este.
    sugerencias = @conector_api.obtener_sugerencia_solo_quiero_distender_para(usuario)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias if sugerencias.empty?

    GeneradorMensajes.generar_mensaje_sugerencia_solo_quiero_distender(sugerencias)
  rescue SugerenciasNoDisponiblesError
    GeneradorMensajes.generar_mensaje_sin_sugerencias
  end

  def procesar_mensaje_sugerencia_salir_de_confort(usuario, _mensaje)
    sugerencias = @conector_api.obtener_sugerencia_salir_de_confort_para(usuario)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias if sugerencias.empty?

    GeneradorMensajes.generar_mensaje_sugerencia_salir_de_confort(sugerencias)
  rescue SugerenciasNoDisponiblesError
    GeneradorMensajes.generar_mensaje_sin_sugerencias
  end

  def procesar_mensaje_sugerencia_juntarse(usuario, mensaje)
    user_handle = mensaje[USER_HANDLE_REGEX, 1]
    return GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_otro_usuario if user_handle.nil?

    titulo, vio_contenido = @conector_api.obtener_sugerencia_juntarse_para(usuario, user_handle)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias if titulo.nil?
    return GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_peliculas_vistas(titulo) unless vio_contenido

    GeneradorMensajes.generar_mensaje_sugerencia_juntarse(user_handle, titulo)
  rescue UsuarioNoRegistradoError
    GeneradorMensajes.generar_mensaje_sugerencia_juntarse_usuario_no_registrado
  end

  def procesar_mensaje_agregar_a_mi_lista(usuario, mensaje)
    nombre_contenido = @proveedor_ia.extraer_nombre_contenido(mensaje)
    titulo = @conector_api.agregar_a_mi_lista(usuario, nombre_contenido)
    GeneradorMensajes.generar_mensaje_contenido_agregado_a_mi_lista(titulo)
  rescue ContenidoNoExisteError
    GeneradorMensajes.generar_mensaje_contenido_no_disponible_para_mi_lista
  rescue ContenidoYaEnMiListaError => e
    GeneradorMensajes.generar_mensaje_contenido_ya_en_mi_lista(e.titulo)
  end

  def procesar_mensaje_consultar_mi_lista(usuario, _mensaje)
    contenidos = @conector_api.obtener_mi_lista_para(usuario)
    return GeneradorMensajes.generar_mensaje_mi_lista_vacia if contenidos.empty?

    GeneradorMensajes.generar_mensaje_mi_lista(contenidos)
  end

  def procesar_mensaje_eliminar_de_mi_lista(usuario, mensaje)
    nombre_contenido = @proveedor_ia.extraer_nombre_contenido(mensaje)
    return GeneradorMensajes.generar_mensaje_contenido_a_eliminar_no_indicado if nombre_contenido.nil?

    titulo = @conector_api.eliminar_de_mi_lista(usuario, nombre_contenido)
    GeneradorMensajes.generar_mensaje_contenido_eliminado_de_mi_lista(titulo)
  rescue ContenidoNoEstaEnMiListaError
    GeneradorMensajes.generar_mensaje_contenido_no_esta_en_mi_lista
  end

  def procesar_mensaje_novedades(_usuario, _mensaje)
    tipos = TIPOS_NOVEDADES.to_h { |tipo, nombre| [callback_novedades(tipo), nombre] }
    GeneradorMensajesConOpciones.generar_mensaje_pregunta_tipo_novedades(tipos)
  end

  def callback_novedades(tipo)
    [PREFIJO_CALLBACK_NOVEDADES, tipo].join(SEPARADOR_CALLBACK_DATA)
  end

  def procesar_mensaje_saludo(usuario, _mensaje)
    datos_usuario = @conector_api.recuperar_datos_usuario(usuario)
    GeneradorMensajesMarkdown.generar_mensaje_saludo(datos_usuario.nombre)
  end

  def procesar_mensaje_no_entendido(_usuario, _mensaje)
    GeneradorMensajes.generar_mensaje_no_entendido
  end

  def enviar_solicitud_de_calificacion_desde_conector(chat_id)
    @conector_api.reenviar_solicitud_de_calificacion(chat_id)
  end

  def parsear_callback(callback_data)
    callback_data.split(SEPARADOR_CALLBACK_DATA)
  end
end
