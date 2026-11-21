require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require 'uuid'
require_relative './config/configuration'
require_relative './lib/version'
require_relative './config/middleware'
Dir[File.join(__dir__, 'dominio', '**', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '**', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'conectores', '**', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze

MSJ_DE_ERROR_CHAT_ID_INVALIDO = 'chat_id debe ser un número'.freeze
MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO = 'usuario no encontrado'.freeze
MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO = 'contenido no encontrado'.freeze
MSJ_DE_ERROR_NO_SE_PUEDE_PROCESAR_LOTE = 'No se pudo procesar el lote completo de contenidos'.freeze
MSJ_DE_ERROR_CALIFICACION_NO_ENCONTRADA = 'calificación no encontrada'.freeze
MSJ_DE_ERROR_TIPO_INCORRECTO = 'El tipo de contenido no coincide con la ruta utilizada'.freeze
MSJ_DE_ERROR_FECHA_INVALIDA = 'La fecha debe tener el formato dd/mm/aaaa'.freeze
MSJ_DE_ERROR_INTERNO = 'Error interno del servidor'.freeze
FORMATO_FECHA = '%d/%m/%Y'.freeze

HEADER_API_KEY = 'HTTP_X_API_KEY'.freeze
RUTAS_PUBLICAS = ['/swagger', '/openapi.json', '/version', '/health'].freeze
API_KEY_VALIDA = ENV['API_KEY'].freeze

STATUS_CREATED = 201
STATUS_BAD_REQUEST = 400
STATUS_NOT_FOUND = 404
STATUS_CONFLICT = 409
STATUS_FORBIDDEN = 403
STATUS_INTERNAL_SERVER_ERROR = 500

def conector_clima_por_defecto
  if settings.test_features && settings.environment != :production
    ConectorClimaMock.new
  else
    ConectorClima.new
  end
end

def construir_repositorios_usuario
  RepositoriosUsuario.new(settings.repositorio_usuarios, settings.repositorio_chats,
                          settings.repositorio_mi_lista)
end

def construir_repositorios_contenido
  RepositoriosContenido.new(settings.repositorio_contenidos,
                            settings.repositorio_visualizaciones,
                            settings.repositorio_solicitudes_calificacion,
                            settings.repositorio_calificaciones)
end

def construir_conectores_fiuflix
  ConectoresFiuflix.new(settings.conector_catalogo, settings.conector_telegram,
                        settings.conector_clima, settings.proveedor_fecha)
end

def construir_sistema_fiuflix
  SistemaFiuFlix.new(
    construir_repositorios_usuario,
    construir_repositorios_contenido,
    construir_conectores_fiuflix
  )
end

def construir_sistema_usuarios
  SistemaUsuarios.new(settings.repositorio_usuarios, settings.repositorio_chats,
                      settings.repositorio_mi_lista, settings.repositorio_contenidos)
end

def construir_sistema_catalogo
  SistemaCatalogo.new(settings.repositorio_contenidos, settings.conector_catalogo,
                      settings.proveedor_fecha)
end

def construir_sistema_visualizaciones
  SistemaVisualizaciones.new(settings.repositorio_usuarios, settings.repositorio_contenidos,
                             settings.repositorio_visualizaciones,
                             settings.repositorio_solicitudes_calificacion,
                             settings.conector_telegram)
end

def construir_sistema_calificaciones
  SistemaCalificaciones.new(settings.repositorio_usuarios, settings.repositorio_contenidos,
                            settings.repositorio_solicitudes_calificacion,
                            settings.repositorio_calificaciones, settings.conector_telegram)
end

def construir_sistema_reportes
  SistemaReportes.new(settings.repositorio_contenidos, settings.repositorio_calificaciones)
end

def actualizar_proveedor_fecha(proveedor_fecha)
  Sinatra::Application.set :proveedor_fecha, proveedor_fecha
  Sinatra::Application.set :sistema_fiuflix, construir_sistema_fiuflix
  Sinatra::Application.set :sistema_catalogo, construir_sistema_catalogo
end

def actualizar_conector_clima(conector_clima)
  Sinatra::Application.set :conector_clima, conector_clima
  Sinatra::Application.set :sistema_fiuflix, construir_sistema_fiuflix
end

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :host_authorization, { permitted_hosts: [] }
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  use LogMiddleware
  set :test_features, ENV['TEST_FEATURES'] == 'true'
  set :views, File.join(__dir__, CARPETA_VISTAS)
end

configure do
  set :repositorio_chats, RepositorioChats.new
  set :repositorio_usuarios, RepositorioUsuarios.new(settings.repositorio_chats)
  set :repositorio_contenidos, RepositorioContenidos.new
  set :repositorio_mi_lista, RepositorioMiLista.new(settings.repositorio_usuarios,
                                                    settings.repositorio_contenidos)
  set :conector_catalogo, ConectorCatalogo.new(ENV['OMDB_API_KEY'])
  set :repositorio_visualizaciones, RepositorioVisualizaciones.new(settings.repositorio_usuarios,
                                                                   settings.repositorio_contenidos)
  set :conector_telegram, ConectorTelegram.new
  set :conector_clima, conector_clima_por_defecto
  set :proveedor_fecha, ProveedorFecha.new
  set :repositorio_calificaciones, RepositorioCalificaciones.new(settings.repositorio_usuarios,
                                                                 settings.repositorio_contenidos)
  set :repositorio_solicitudes_calificacion,
      RepositorioSolicitudesCalificacion.new(settings.repositorio_usuarios,
                                             settings.repositorio_contenidos)
  set :sistema_fiuflix, construir_sistema_fiuflix
  set :sistema_usuarios, construir_sistema_usuarios
  set :sistema_catalogo, construir_sistema_catalogo
  set :sistema_visualizaciones, construir_sistema_visualizaciones
  set :sistema_calificaciones, construir_sistema_calificaciones
  set :sistema_reportes, construir_sistema_reportes
  settings.logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, PATCH, DELETE, OPTIONS'
  response.headers['Access-Control-Allow-Headers'] =
    'Origin, Content-Type, Accept, Authorization, X-API-KEY'
end

before do
  habilitar_cors(response)
  validar_autorizacion

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @params = JSON.parse(request.body.read, symbolize_names: true)
  end
end

error StandardError do
  excepcion = env['sinatra.error']
  logger.error("Error inesperado: #{excepcion.class} - #{excepcion.message}")
  status STATUS_INTERNAL_SERVER_ERROR
  { error: MSJ_DE_ERROR_INTERNO }.to_json
end

def sistema_fiuflix
  settings.sistema_fiuflix
end

def sistema_usuarios
  settings.sistema_usuarios
end

def sistema_catalogo
  settings.sistema_catalogo
end

def sistema_visualizaciones
  settings.sistema_visualizaciones
end

def sistema_calificaciones
  settings.sistema_calificaciones
end

def sistema_reportes
  settings.sistema_reportes
end

options '*' do
  habilitar_cors(response)
  200
end

def servir_swagger
  erb :swagger
end

get '/version' do
  json({ version: Version.current, equipo: 'nogoya' })
end

get '/health' do
  DB.fetch('SELECT 1').first
  json({ status: 'ok' })
end

get '/openapi.json' do
  status 200
  send_file File.join(__dir__, FILEPATH_RELATIVO_OPENAPI)
end

get '/swagger' do
  content_type 'text/html'
  status 200
  servir_swagger
end

post '/reset' do
  logger.debug("POST /reset: #{@params}")
  validar_test_features

  settings.repositorio_chats.delete_all
  settings.repositorio_usuarios.delete_all
  settings.repositorio_contenidos.delete_all
  actualizar_conector_clima(conector_clima_por_defecto)
  actualizar_proveedor_fecha(ProveedorFecha.new)

  status :ok
end

post '/reset/fecha' do
  logger.debug("POST /reset/fecha: #{@params}")
  validar_test_features
  actualizar_proveedor_fecha(ProveedorFecha.new)

  status :ok
end

post '/reset/clima' do
  logger.debug("POST /reset/clima: #{@params}")
  validar_test_features
  actualizar_conector_clima(conector_clima_por_defecto)

  status :ok
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{@params}")
  validar_test_features
  usuarios = sistema_usuarios.usuarios
  respuesta = []
  usuarios.map { |u| respuesta << { email: u.email, id: u.id } }
  status 200
  json(respuesta)
end

post '/usuarios/:chat_id' do |chat_id|
  logger.debug("POST /usuarios/#{chat_id}: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  usuario = sistema_usuarios.crear_usuario(@params[:email], chat_id,
                                           @params[:nombre], @params[:apellido])

  status :created
  { id: usuario.id, email: usuario.email }.to_json
end

put '/usuarios/:chat_id' do |chat_id|
  logger.debug("PUT /usuarios/#{chat_id}: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  chat = sistema_usuarios.guardar_chat(chat_id, @params[:estado].to_sym, @params[:user_handle])

  status :ok
  { chat_id: chat.chat_id, estado: chat.estado, user_handle: chat.user_handle }.to_json
end

patch '/usuarios/:chat_id' do |chat_id|
  logger.debug("PATCH /usuarios/#{chat_id}: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  sistema_usuarios.registrar_usuario(chat_id, @params[:nombre], @params[:apellido],
                                     @params[:email], @params[:estado])

  status :ok
  {}.to_json
rescue StandardError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
end

get '/usuarios/:chat_id' do |chat_id|
  chat_id = pasar_a_entero(chat_id)
  usuario = sistema_usuarios.buscar_usuario(chat_id)
  responder_error(MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO, STATUS_NOT_FOUND) if usuario.nil?

  status :ok
  {
    chat_id: usuario.chat.chat_id,
    estado: usuario.chat.estado,
    nombre: usuario.nombre,
    apellido: usuario.apellido,
    email: usuario.email
  }.to_json
end

get '/usuarios/:chat_id/chat' do |chat_id|
  chat_id = pasar_a_entero(chat_id)
  chat = sistema_usuarios.buscar_chat(chat_id)
  responder_error(MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO, STATUS_NOT_FOUND) if chat.nil?

  status :ok
  { chat_id: chat.chat_id, estado: chat.estado, user_handle: chat.user_handle }.to_json
end

post '/usuarios/:chat_id/solicitudes-calificacion/pendiente' do |chat_id|
  logger.debug("POST /usuarios/#{chat_id}/solicitudes-calificacion/pendiente")
  chat_id = pasar_a_entero(chat_id)
  solicitud = sistema_calificaciones.reenviar_solicitud_de_calificacion_pendiente(chat_id)

  status :ok
  { chat_id:, id_contenido: solicitud.contenido.identificador }.to_json
rescue UsuarioNoRegistradoError, SinSolicitudesCalificacionPendientesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

post '/peliculas' do
  logger.debug("POST /peliculas: #{@params}")
  procesar_lote do |item|
    sistema_catalogo.cargar_pelicula(item[:id_pelicula], item[:titulo],
                                     item[:genero], item[:anio], item[:id_omdb])
  end
end

post '/series/episodios' do
  logger.debug("POST /series/episodios: #{@params}")
  procesar_lote do |item|
    sistema_catalogo.cargar_episodio_de_serie(datos_contenido(item), datos_episodio(item))
  end
end

post '/miniseries/episodios' do
  logger.debug("POST /miniseries/episodios: #{@params}")
  procesar_lote do |item|
    sistema_catalogo.cargar_episodio_de_miniserie(datos_contenido(item), datos_episodio(item))
  end
end

get '/peliculas/:identificador' do |identificador|
  contenido = procesar_obtencion_contenido(identificador, 'peliculas')

  status :ok
  {
    id: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen
  }.to_json
end

get '/series/:identificador' do |identificador|
  contenido = procesar_obtencion_contenido(identificador, 'series')

  status :ok
  {
    id: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen,
    temporadas: contenido.temporadas,
    episodios: contenido.episodios.map do |episodio|
      { id_episodio: episodio.identificador, numero_episodio: episodio.numero,
        nombre_capitulo: episodio.nombre, temporada: episodio.temporada,
        resumen: contenido.resumen }
    end
  }.to_json
end

get '/miniseries/:identificador' do |identificador|
  contenido = procesar_obtencion_contenido(identificador, 'miniseries')

  status :ok
  {
    id: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen,
    episodios: contenido.episodios.map do |episodio|
      { id_episodio: episodio.identificador, numero_episodio: episodio.numero,
        nombre_capitulo: episodio.nombre, resumen: contenido.resumen }
    end
  }.to_json
end

post '/visualizaciones' do
  logger.debug("POST /visualizaciones: #{@params}")
  sistema_visualizaciones.registrar_visualizacion(@params[:email], @params[:id_contenido])

  status STATUS_CREATED
  { email: @params[:email], id_contenido: @params[:id_contenido] }.to_json
rescue ContenidoNoExisteError, UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
rescue DebeSerEpisodioError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
end

post '/mi-lista' do
  logger.debug("POST /mi-lista: #{@params}")
  contenido = sistema_usuarios.agregar_a_mi_lista(@params[:email], @params[:nombre_contenido])

  status STATUS_CREATED
  { titulo: contenido.titulo }.to_json
rescue UsuarioNoRegistradoError, ContenidoNoExisteError => e
  responder_error(e.message, STATUS_NOT_FOUND)
rescue ContenidoYaEnMiListaError => e
  halt STATUS_CONFLICT, { error: e.message, titulo: e.contenido.titulo }.to_json
end

get '/visualizaciones' do
  logger.debug("GET /visualizaciones: #{params}")
  validar_test_features
  visualizaciones = if params[:email]
                      sistema_visualizaciones.visualizaciones_de(params[:email])
                    else
                      sistema_visualizaciones.visualizaciones
                    end

  status :ok
  visualizaciones.map do |visualizacion|
    { email: visualizacion.usuario.email, id_contenido: visualizacion.contenido.identificador }
  end.to_json
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

post '/calificaciones' do
  logger.debug("POST /calificaciones: #{@params}")
  sistema_calificaciones.calificar(@params[:email], @params[:id_contenido], @params[:puntaje])

  status STATUS_CREATED
  { email: @params[:email], id_contenido: @params[:id_contenido],
    puntaje: @params[:puntaje] }.to_json
rescue PuntajeInvalidoError, NoCalificableError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
rescue UsuarioNoRegistradoError, ContenidoNoExisteError, SolicitudCalificacionNoExisteError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/calificaciones' do
  logger.debug("GET /calificaciones: #{params}")
  validar_test_features
  if params[:id_contenido].nil?
    status :ok
    return sistema_calificaciones.calificaciones_de(params[:email]).map do |calificacion|
      { email: calificacion.usuario.email, id_contenido: calificacion.contenido.identificador,
        puntaje: calificacion.puntaje }
    end.to_json
  end

  calificacion = sistema_calificaciones.calificacion_de(params[:email], params[:id_contenido])
  responder_error(MSJ_DE_ERROR_CALIFICACION_NO_ENCONTRADA, STATUS_NOT_FOUND) if calificacion.nil?

  status :ok
  { email: calificacion.usuario.email, id_contenido: calificacion.contenido.identificador,
    puntaje: calificacion.puntaje }.to_json
rescue UsuarioNoRegistradoError, ContenidoNoExisteError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/reportes' do
  logger.debug("GET /reportes: #{params}")
  status :ok
  if params[:id_contenido].nil?
    reportes = sistema_reportes.armar_reporte
    return reportes.map { |reporte| datos_reporte(reporte) }.to_json
  end

  datos_reporte(sistema_reportes.armar_reporte_para(params[:id_contenido])).to_json
rescue ContenidoNoExisteError => e
  responder_error(e.message, STATUS_NOT_FOUND)
rescue ReporteSoloDeObrasError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
end

post '/clima' do
  logger.debug("POST /clima: #{@params}")
  validar_test_features
  conector_clima = ConectorClimaMock.new
  conector_clima.configurar_lluvia(@params[:lloviendo])
  actualizar_conector_clima(conector_clima)

  status :ok
  { lloviendo: settings.conector_clima.lloviendo? }.to_json
end

post '/fecha' do
  logger.debug("POST /fecha: #{@params}")
  validar_test_features
  fecha = Date.strptime(@params[:fecha].to_s, FORMATO_FECHA)
  actualizar_proveedor_fecha(ProveedorFechaMock.new(fecha))

  status :ok
  { fecha: settings.proveedor_fecha.hoy.strftime(FORMATO_FECHA) }.to_json
rescue Date::Error
  responder_error(MSJ_DE_ERROR_FECHA_INVALIDA, STATUS_BAD_REQUEST)
end

get '/novedades/peliculas' do
  logger.debug("GET /novedades/peliculas: #{params}")
  novedades = sistema_catalogo.novedades_para(Pelicula::TIPO)

  status :ok
  { novedades: novedades.map { |novedad| datos_novedad(novedad) } }.to_json
rescue SinNovedadesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/novedades/series' do
  logger.debug("GET /novedades/series: #{params}")
  novedades = sistema_catalogo.novedades_para(Serie::TIPO)

  status :ok
  { novedades: novedades.map { |novedad| datos_novedad(novedad) } }.to_json
rescue SinNovedadesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/novedades/miniseries' do
  logger.debug("GET /novedades/miniseries: #{params}")
  novedades = sistema_catalogo.novedades_para(Miniserie::TIPO)

  status :ok
  { novedades: novedades.map { |novedad| datos_novedad(novedad) } }.to_json
rescue SinNovedadesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/sugerencias/distender' do
  logger.debug("GET /sugerencias/distender: #{params}")
  contenidos = sistema_fiuflix.obtener_sugerencias_para_distenderse(params[:email])

  status :ok
  { sugerencias: contenidos.map(&:titulo) }.to_json
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/sugerencias/salir-de-confort' do
  logger.debug("GET /sugerencias/salir-de-confort: #{params}")
  contenidos = sistema_fiuflix.obtener_sugerencias_salir_de_confort(params[:email])

  status :ok
  { sugerencias: contenidos.map(&:titulo) }.to_json
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/sugerencias/juntarse' do
  logger.debug("GET /sugerencias/juntarse: #{params}")
  resultado = sistema_fiuflix.obtener_sugerencia_para_juntarse(params[:email],
                                                               params[:user_handle])

  status :ok
  { sugerencia: resultado.pelicula&.titulo, vio_contenido: resultado.vio_contenido }.to_json
rescue ArgumentError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

helpers do
  def datos_novedad(novedad)
    datos = { titulo: novedad.titulo }
    if novedad.is_a?(NovedadEpisodio)
      datos.merge!(nombre_episodio: novedad.nombre_episodio,
                   episodio: novedad.episodio,
                   temporada: novedad.temporada)
    end
    datos.compact
  end

  def datos_reporte(reporte)
    { tipo: reporte.tipo_contenido, identificador: reporte.identificador_contenido,
      titulo: reporte.titulo_contenido, likes: reporte.likes, dislikes: reporte.dislikes }
  end

  def procesar_lote
    total_esperado = @params[:total]
    items = @params[:contenidos] || []
    errores = []
    exitosos = 0

    items.each do |item|
      yield item
      exitosos += 1
    rescue StandardError => e
      errores << e.message
    end

    if errores.empty? && exitosos == total_esperado
      status STATUS_CREATED
      { procesados: exitosos, total: total_esperado }.to_json
    else
      status STATUS_BAD_REQUEST
      {
        error: errores.first || MSJ_DE_ERROR_NO_SE_PUEDE_PROCESAR_LOTE,
        errores: errores,
        procesados: exitosos,
        total: total_esperado
      }.to_json
    end
  end

  def procesar_obtencion_contenido(identificador, tipo_contenido)
    logger.debug("GET /#{tipo_contenido}/#{identificador}: #{@params}")
    validar_test_features
    contenido = sistema_catalogo.buscar_contenido(identificador)
    responder_error(MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO, STATUS_NOT_FOUND) if contenido.nil?
    unless coincide_tipo_contenido?(contenido, tipo_contenido)
      responder_error(MSJ_DE_ERROR_TIPO_INCORRECTO,
                      STATUS_BAD_REQUEST)
    end
    contenido
  end

  def coincide_tipo_contenido?(contenido, tipo_contenido)
    contenido.tipo == tipo_contenido.chomp('s')
  end

  def pasar_a_entero(posible_entero)
    Integer(posible_entero)
  rescue TypeError, ArgumentError
    responder_error(MSJ_DE_ERROR_CHAT_ID_INVALIDO, STATUS_BAD_REQUEST)
  end

  def validar_autorizacion
    return if %i[development test].include?(settings.environment)
    return if request.request_method == 'OPTIONS'

    ruta = request.path_info.chomp('/')
    return if RUTAS_PUBLICAS.include?(ruta.empty? ? '/' : ruta)
    return if coincide_api_key?(request.env[HEADER_API_KEY])

    halt STATUS_FORBIDDEN
  end

  def coincide_api_key?(api_key)
    api_key == API_KEY_VALIDA
  end

  def validar_test_features
    return if settings.test_features

    halt STATUS_FORBIDDEN
  end

  def responder_error(mensaje, status)
    halt status, { error: mensaje }.to_json
  end

  def datos_contenido(item)
    DatosContenido.new(item[:id_serie], item[:titulo_serie], item[:genero],
                       item[:anio_episodio], item[:id_omdb])
  end

  def datos_episodio(item)
    DatosEpisodio.new(item[:id_episodio], item[:numero_episodio],
                      item[:nombre_capitulo], item[:temporada])
  end
end
