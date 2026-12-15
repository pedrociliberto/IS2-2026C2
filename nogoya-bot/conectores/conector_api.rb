require 'faraday'
require 'semantic_logger'
require_relative '../dominio/novedad'
require_relative '../dominio/sugerencia_juntarse'
require_relative '../dominio/usuario'
require_relative '../dominio/datos_registro'
require_relative '../dominio/errores/errores_api'
require_relative '../dominio/estados/fabrica_estados'

class ConectorApi
  include SemanticLogger::Loggable

  URL_BASE_API = ENV['URL_BASE_API'].freeze
  API_KEY_API  = ENV['API_KEY_API'].freeze
  OK_STATUS = 200
  STATUS_CREATED = 201
  STATUS_CONFLICT = 409

  ERRORES_API = {
    'Formato de correo electrónico inválido' => EmailInvalidoError,
    'El nombre debe ser una cadena válida' => NombreApellidoVacioError,
    'El apellido debe ser una cadena válida' => NombreApellidoVacioError,
    'Ni el nombre ni el apellido pueden contener números' => NombreApellidoConNumerosError,
    'El correo electrónico ya está registrado' => EmailYaRegistradoError,
    'No se pudieron obtener sugerencias' => SugerenciasNoDisponiblesError,
    'No hay novedades del tipo pedido' => SinNovedadesError,
    'No existe una solicitud de calificación para ese usuario y contenido' => SolicitudCalificacionNoEncontradaError,
    'El usuario no está registrado' => UsuarioNoRegistradoError,
    'El contenido no existe' => ContenidoNoExisteError,
    'El contenido no se encuentra en tu lista' => ContenidoNoEstaEnMiListaError
  }.freeze

  MSJ_ERROR_CONEXION_API = 'La API no responde o está desconectada'.freeze

  def initialize(url_base = URL_BASE_API)
    @cliente = Faraday.new(url: url_base) do |f|
      f.headers['X-API-KEY'] = API_KEY_API
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end

  def recuperar_usuario_con_chat_id(chat_id)
    logger.info("Recuperando usuario con chat_id: #{chat_id}")
    respuesta = request(:get, "usuarios/#{chat_id}/chat")
    return nil if respuesta.status != OK_STATUS

    estado = FabricaEstados.estado_para(respuesta.body['estado'].to_sym)
    Usuario.new(respuesta.body['chat_id'], estado,
                respuesta.body['user_handle'])
  end

  def recuperar_datos_usuario(usuario)
    logger.info("Recuperando datos del usuario con chat_id: #{usuario.chat_id}")
    respuesta = request(:get, "usuarios/#{usuario.chat_id}")
    return nil if respuesta.status != OK_STATUS

    DatosRegistro.new(respuesta.body['nombre'], respuesta.body['apellido'], respuesta.body['email'])
  end

  def guardar_usuario(usuario)
    logger.info("Guardando usuario #{usuario.user_handle} con chat_id: #{usuario.chat_id} y estado: #{usuario.estado}")
    request(:put, "usuarios/#{usuario.chat_id}",
            { estado: usuario.estado.to_s, user_handle: usuario.user_handle }.compact)
  end

  def registrar_datos_usuario(usuario, datos_registro)
    logger.info("Registrando datos del usuario con chat_id: #{usuario.chat_id}")
    respuesta = request(:patch, "usuarios/#{usuario.chat_id}", {
                          nombre: datos_registro.nombre,
                          apellido: datos_registro.apellido,
                          email: datos_registro.email,
                          estado: usuario.estado.to_s
                        })
    return if respuesta.status == OK_STATUS

    manejar_error_api(respuesta.body['error'])
  end

  def calificar_contenido(email, id_contenido, puntaje)
    logger.info("Calificando contenido con id: #{id_contenido} para el usuario con email: #{email} con puntaje: #{puntaje}")
    respuesta = request(:post, 'calificaciones', {
                          email: email,
                          id_contenido: id_contenido,
                          puntaje: puntaje
                        })
    return if respuesta.status == STATUS_CREATED

    manejar_error_api(respuesta.body['error'])
  end

  def reenviar_solicitud_de_calificacion(chat_id)
    logger.info("Reenviando solicitud de calificacion pendiente al usuario con chat_id: #{chat_id}")
    request(:post, "usuarios/#{chat_id}/solicitudes-calificacion/pendiente")
  end

  def obtener_sugerencia_solo_quiero_distender_para(usuario)
    obtener_sugerencias_para(usuario, 'sugerencias/distender', 'solo quiero distender')
  end

  def obtener_sugerencia_salir_de_confort_para(usuario)
    obtener_sugerencias_para(usuario, 'sugerencias/salir-de-confort', 'salir de confort')
  end

  def obtener_sugerencia_juntarse_para(usuario, user_handle)
    logger.info("Obteniendo sugerencia 'juntarse' con #{user_handle} para el usuario con chat_id: #{usuario.chat_id}")
    email = recuperar_datos_usuario(usuario).email
    respuesta = request(:get, 'sugerencias/juntarse', { email: email, user_handle: user_handle })
    return SugerenciaJuntarse.new(respuesta.body['sugerencia'], respuesta.body['vio_contenido']) if respuesta.status == OK_STATUS

    manejar_error_api(respuesta.body['error'])
  end

  def agregar_a_mi_lista(usuario, nombre_contenido)
    logger.info("Agregando '#{nombre_contenido}' a Mi Lista del usuario con chat_id: #{usuario.chat_id}")
    email = recuperar_datos_usuario(usuario).email
    respuesta = request(:post, 'mi-lista', { email: email, nombre_contenido: nombre_contenido })
    return respuesta.body['titulo'] if respuesta.status == STATUS_CREATED
    raise ContenidoYaEnMiListaError, respuesta.body['titulo'] if respuesta.status == STATUS_CONFLICT

    manejar_error_api(respuesta.body['error'])
  end

  def eliminar_de_mi_lista(usuario, nombre_contenido)
    logger.info("Eliminando '#{nombre_contenido}' de Mi Lista del usuario con chat_id: #{usuario.chat_id}")
    email = recuperar_datos_usuario(usuario).email
    respuesta = request(:delete, 'mi-lista', { email: email, nombre_contenido: nombre_contenido })
    return respuesta.body['titulo'] if respuesta.status == OK_STATUS

    manejar_error_api(respuesta.body['error'])
  end

  def compartir_contenido(usuario, user_handle, nombre_contenido)
    logger.info("Compartiendo '#{nombre_contenido}' con #{user_handle} desde el usuario con chat_id: #{usuario.chat_id}")
    email = recuperar_datos_usuario(usuario).email
    respuesta = request(:post, 'recomendaciones', { email: email, user_handle: user_handle, nombre_contenido: nombre_contenido })
    return respuesta.body['titulo'] if respuesta.status == STATUS_CREATED

    manejar_error_api(respuesta.body['error'])
  end

  def obtener_mi_lista_para(usuario)
    logger.info("Obteniendo Mi Lista para el usuario con chat_id: #{usuario.chat_id}")
    email = recuperar_datos_usuario(usuario).email
    respuesta = request(:get, 'mi-lista', { email: email })
    return respuesta.body['contenidos'] if respuesta.status == OK_STATUS

    manejar_error_api(respuesta.body['error'])
  end

  def obtener_novedades_para(usuario, tipo)
    logger.info("Obteniendo novedades de #{tipo} para el usuario con chat_id: #{usuario.chat_id}")
    respuesta = request(:get, "novedades/#{tipo}")
    return respuesta.body['novedades'].map { |datos| Novedad.new(datos) } if respuesta.status == OK_STATUS

    manejar_error_api(respuesta.body['error'])
  end

  private

  def obtener_sugerencias_para(usuario, endpoint, tipo_sugerencia)
    logger.info("Obteniendo sugerencia '#{tipo_sugerencia}' para el usuario con chat_id: #{usuario.chat_id}")
    email = recuperar_datos_usuario(usuario).email
    respuesta = request(:get, endpoint, { email: email })
    return respuesta.body['sugerencias'] if respuesta.status == OK_STATUS

    manejar_error_api(respuesta.body['error'])
  end

  def manejar_error_api(mensaje_error)
    error_clase = ERRORES_API.fetch(mensaje_error, ErrorInesperadoApiError)
    raise error_clase, mensaje_error
  end

  def request(method, url, body = nil)
    @cliente.send(method, url, body, { 'cid' => Thread.current[:cid] }.compact)
  rescue Faraday::ConnectionFailed, Faraday::TimeoutError
    logger.error('Error al conectar con la API.')
    raise ApiDesconectadaError, MSJ_ERROR_CONEXION_API
  end
end
