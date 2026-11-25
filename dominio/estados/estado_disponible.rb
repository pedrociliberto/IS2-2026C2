require_relative '../errores/errores_api'
require_relative '../../presentacion/generador_mensajes'
require_relative '../../presentacion/generador_mensajes_con_opciones'
require_relative '../../presentacion/generador_mensajes_markdown'
require_relative 'estado'

class EstadoDisponible < Estado
  SEPARADOR_CALLBACK_DATA = ':'.freeze
  TIPOS_NOVEDADES = { 'peliculas' => 'películas', 'series' => 'series', 'miniseries' => 'miniseries' }.freeze
  PREFIJO_CALLBACK_NOVEDADES = 'novedades'.freeze
  USER_HANDLE_REGEX = /@(\w+)/

  NOMBRE_ESTADO = :disponible

  def initialize
    super(NOMBRE_ESTADO)
  end

  def procesar_mensaje(usuario, mensaje, conector_api, proveedor_ia)
    procesamiento = proveedor_ia.interpretar_intencion(mensaje)
    send(procesamiento, usuario, mensaje, conector_api, proveedor_ia)
  end

  private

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

    sugerencia = conector_api.obtener_sugerencia_juntarse_para(usuario, user_handle)
    return GeneradorMensajes.generar_mensaje_sin_sugerencias unless sugerencia.hay_sugerencia?
    return GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_peliculas_vistas(sugerencia.titulo) unless sugerencia.otro_usuario_vio_contenido?

    GeneradorMensajes.generar_mensaje_sugerencia_juntarse(user_handle, sugerencia.titulo)
  rescue UsuarioNoRegistradoError
    GeneradorMensajes.generar_mensaje_sugerencia_juntarse_usuario_no_registrado
  end

  def procesar_mensaje_agregar_a_mi_lista(usuario, mensaje, conector_api, proveedor_ia)
    nombre_contenido = proveedor_ia.extraer_nombre_contenido(mensaje)
    titulo = conector_api.agregar_a_mi_lista(usuario, nombre_contenido)
    GeneradorMensajes.generar_mensaje_contenido_agregado_a_mi_lista(titulo)
  rescue ContenidoNoExisteError
    GeneradorMensajes.generar_mensaje_contenido_no_disponible_para_mi_lista
  rescue ContenidoYaEnMiListaError => e
    GeneradorMensajes.generar_mensaje_contenido_ya_en_mi_lista(e.titulo)
  end

  def procesar_mensaje_consultar_mi_lista(usuario, _mensaje, conector_api, _proveedor_ia)
    contenidos = conector_api.obtener_mi_lista_para(usuario)
    return GeneradorMensajes.generar_mensaje_mi_lista_vacia if contenidos.empty?

    GeneradorMensajes.generar_mensaje_mi_lista(contenidos)
  end

  def procesar_mensaje_eliminar_de_mi_lista(usuario, mensaje, conector_api, proveedor_ia)
    nombre_contenido = proveedor_ia.extraer_nombre_contenido(mensaje)
    return GeneradorMensajes.generar_mensaje_contenido_a_eliminar_no_indicado if nombre_contenido.nil?

    titulo = conector_api.eliminar_de_mi_lista(usuario, nombre_contenido)
    GeneradorMensajes.generar_mensaje_contenido_eliminado_de_mi_lista(titulo)
  rescue ContenidoNoEstaEnMiListaError
    GeneradorMensajes.generar_mensaje_contenido_no_esta_en_mi_lista
  end

  def procesar_mensaje_novedades(_usuario, _mensaje, _conector_api, _proveedor_ia)
    tipos = TIPOS_NOVEDADES.to_h { |tipo, nombre| [callback_novedades(tipo), nombre] }
    GeneradorMensajesConOpciones.generar_mensaje_pregunta_tipo_novedades(tipos)
  end

  def callback_novedades(tipo)
    [PREFIJO_CALLBACK_NOVEDADES, tipo].join(SEPARADOR_CALLBACK_DATA)
  end

  def procesar_mensaje_compartir_contenido(usuario, mensaje, conector_api, proveedor_ia)
    user_handle = mensaje[USER_HANDLE_REGEX, 1]
    return GeneradorMensajes.generar_mensaje_compartir_sin_otro_usuario if user_handle.nil?

    nombre_contenido = proveedor_ia.extraer_nombre_contenido(mensaje)
    titulo = conector_api.compartir_contenido(usuario, user_handle, nombre_contenido)
    GeneradorMensajes.generar_mensaje_contenido_compartido(user_handle, titulo)
  rescue UsuarioNoRegistradoError
    GeneradorMensajes.generar_mensaje_compartir_usuario_no_registrado
  rescue ContenidoNoExisteError
    GeneradorMensajes.generar_mensaje_contenido_no_disponible_para_compartir
  end

  def procesar_mensaje_saludo(usuario, _mensaje, conector_api, _proveedor_ia)
    datos_usuario = conector_api.recuperar_datos_usuario(usuario)
    GeneradorMensajesMarkdown.generar_mensaje_saludo(datos_usuario.nombre)
  end

  def procesar_mensaje_no_entendido(_usuario, _mensaje, _conector_api, _proveedor_ia)
    GeneradorMensajes.generar_mensaje_no_entendido
  end
end
