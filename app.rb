require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require_relative './config/configuration'
require_relative './lib/version'
Dir[File.join(__dir__, 'dominio', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :views, File.join(__dir__, CARPETA_VISTAS)
  set :repositorio_chats, RepositorioChats.new
  set :sistema, Sistema.new(RepositorioUsuarios.new(settings.repositorio_chats),
                            settings.repositorio_chats)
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

def sistema
  settings.sistema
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
  status 200
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{@params}")
  usuarios = sistema.usuarios
  respuesta = []
  usuarios.map { |u| respuesta << { email: u.email, id: u.id } }
  status 200
  json(respuesta)
end

post '/usuarios/:chat_id' do |chat_id|
  logger.debug("POST /usuarios/#{chat_id}: #{@params}")
  usuario = sistema.crear_usuario(@params[:email], chat_id.to_i,
                                  @params[:nombre], @params[:apellido])
  status 201
  { id: usuario.id, email: usuario.email }.to_json
end

put '/usuarios/:chat_id' do |chat_id|
  logger.debug("PUT /usuarios/#{chat_id}: #{@params}")
  chat = sistema.guardar_chat(chat_id.to_i, @params[:estado])
  status 200
  { chat_id: chat.chat_id, estado: chat.estado }.to_json
end

patch '/usuarios/:chat_id' do |chat_id|
  logger.debug("PATCH /usuarios/#{chat_id}: #{@params}")
  sistema.registrar_usuario(chat_id.to_i, @params[:nombre], @params[:apellido],
                            @params[:email], @params[:estado])
  status 200
  {}.to_json
end

get '/usuarios/:chat_id' do |chat_id|
  chat_id = chat_id.to_i
  chat = sistema.buscar_chat(chat_id)
  halt 404, { error: 'usuario no encontrado' }.to_json if chat.nil?

  usuario = sistema.buscar_usuario(chat_id)
  status 200
  {
    chat_id: chat.chat_id,
    estado: chat.estado,
    nombre: usuario&.nombre,
    apellido: usuario&.apellido,
    email: usuario&.email
  }.to_json
end
