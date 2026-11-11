require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require_relative './config/configuration'
require_relative './lib/version'
Dir[File.join(__dir__, 'dominio', '**', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '**', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'conectores', '**', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze

MSJ_DE_ERROR_CHAT_ID_INVALIDO = 'chat_id debe ser un número'.freeze
MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO = 'usuario no encontrado'.freeze
MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO = 'contenido no encontrado'.freeze
MSJ_DE_ERROR_NO_SE_PUEDE_PROCESAR_LOTE = 'No se pudo procesar el lote completo de contenidos'.freeze

STATUS_CREATED = 201
STATUS_BAD_REQUEST = 400
STATUS_NOT_FOUND = 404
STATUS_FORBIDDEN = 403

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :test_features, ENV['TEST_FEATURES'] == 'true'
  set :views, File.join(__dir__, CARPETA_VISTAS)
  set :repositorio_chats, RepositorioChats.new
  set :repositorio_usuarios, RepositorioUsuarios.new(settings.repositorio_chats)
  set :repositorio_episodios, RepositorioEpisodios.new
  set :repositorio_contenidos, RepositorioContenidos.new(settings.repositorio_episodios)
  set :conector_catalogo, ConectorCatalogo.new(ENV['OMDB_API_KEY'])
  set :sistema_fiuflix, SistemaFiuFlix.new(settings.repositorio_usuarios,
                                           settings.repositorio_chats,
                                           settings.repositorio_contenidos,
                                           settings.conector_catalogo)
  customer_logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS'
  response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization'
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @params = JSON.parse(request.body.read, symbolize_names: true)
  end
end

def sistema_fiuflix
  settings.sistema_fiuflix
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

  status :ok
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{@params}")
  usuarios = sistema_fiuflix.usuarios
  respuesta = []
  usuarios.map { |u| respuesta << { email: u.email, id: u.id } }
  status 200
  json(respuesta)
end

post '/usuarios/:chat_id' do |chat_id|
  logger.debug("POST /usuarios/#{chat_id}: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  usuario = sistema_fiuflix.crear_usuario(@params[:email], chat_id,
                                          @params[:nombre], @params[:apellido])

  status :created
  { id: usuario.id, email: usuario.email }.to_json
end

put '/usuarios/:chat_id' do |chat_id|
  logger.debug("PUT /usuarios/#{chat_id}: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  chat = sistema_fiuflix.guardar_chat(chat_id, @params[:estado].to_sym)

  status :ok
  { chat_id: chat.chat_id, estado: chat.estado }.to_json
end

patch '/usuarios/:chat_id' do |chat_id|
  logger.debug("PATCH /usuarios/#{chat_id}: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  sistema_fiuflix.registrar_usuario(chat_id, @params[:nombre], @params[:apellido],
                                    @params[:email], @params[:estado])

  status :ok
  {}.to_json
rescue StandardError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
end

get '/usuarios/:chat_id' do |chat_id|
  chat_id = pasar_a_entero(chat_id)
  usuario = sistema_fiuflix.buscar_usuario(chat_id)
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
  chat = sistema_fiuflix.buscar_chat(chat_id)
  responder_error(MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO, STATUS_NOT_FOUND) if chat.nil?

  status :ok
  { chat_id: chat.chat_id, estado: chat.estado }.to_json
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

post '/peliculas' do
  logger.debug("POST /peliculas: #{@params}")
  procesar_lote do |item|
    sistema_fiuflix.cargar_pelicula(item[:id_pelicula], item[:titulo],
                                    item[:genero], item[:anio], item[:id_omdb])
  end
end

post '/series/episodios' do
  logger.debug("POST /series/episodios: #{@params}")
  procesar_lote do |item|
    sistema_fiuflix.cargar_episodio_de_serie(datos_contenido(item), datos_episodio(item))
  end
end

post '/miniseries/episodios' do
  logger.debug("POST /miniseries/episodios: #{@params}")
  procesar_lote do |item|
    sistema_fiuflix.cargar_episodio_de_miniserie(datos_contenido(item), datos_episodio(item))
  end
end

# TODO: Ver que se hace con respecto a este endpoint porque la realidad es que
# al final no se va a usar
get '/contenidos/:identificador' do |identificador|
  contenido = sistema_fiuflix.buscar_contenido(identificador)
  responder_error(MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO, STATUS_NOT_FOUND) if contenido.nil?

  respuesta = {
    id: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen
  }
  if contenido.is_a?(ContenidoEpisodico)
    respuesta[:episodios] = contenido.episodios.map do |episodio|
      { id_episodio: episodio.identificador, numero_episodio: episodio.numero,
        nombre_capitulo: episodio.nombre, temporada: episodio.temporada,
        resumen: contenido.resumen }
    end
  end
  respuesta[:temporadas] = contenido.temporadas if contenido.is_a?(Serie)

  status :ok
  respuesta.to_json
end

get 'peliculas/:identificador' do |identificador|
  logger.debug("GET /peliculas/#{identificador}: #{@params}")
  validar_test_features

  contenido = sistema_fiuflix.buscar_contenido(identificador)
  responder_error(MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO, STATUS_NOT_FOUND) if contenido.nil?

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

get 'series/:identificador' do |identificador|
  logger.debug("GET /series/#{identificador}: #{@params}")
  validar_test_features

  contenido = sistema_fiuflix.buscar_contenido(identificador)
  responder_error(MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO, STATUS_NOT_FOUND) if contenido.nil?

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

get 'miniseries/:identificador' do |identificador|
  logger.debug("GET /miniseries/#{identificador}: #{@params}")
  validar_test_features

  contenido = sistema_fiuflix.buscar_contenido(identificador)
  responder_error(MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO, STATUS_NOT_FOUND) if contenido.nil?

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

helpers do
  def pasar_a_entero(posible_entero)
    Integer(posible_entero)
  rescue TypeError, ArgumentError
    responder_error(MSJ_DE_ERROR_CHAT_ID_INVALIDO, STATUS_BAD_REQUEST)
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
