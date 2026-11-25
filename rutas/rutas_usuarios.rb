require 'sinatra'

MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO = 'usuario no encontrado'.freeze

configure do
  set :sistema_usuarios,
      SistemaUsuarios.new(settings.repositorio_usuarios, settings.repositorio_chats,
                          settings.repositorio_mi_lista, settings.repositorio_contenidos,
                          settings.conector_telegram)
end

def sistema_usuarios
  settings.sistema_usuarios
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
rescue RegistroUsuarioInvalidoError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
end

get '/usuarios/:chat_id' do |chat_id|
  logger.debug("GET /usuarios/#{chat_id}: #{@params}")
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
  logger.debug("GET /usuarios/#{chat_id}/chat: #{@params}")
  chat_id = pasar_a_entero(chat_id)
  chat = sistema_usuarios.buscar_chat(chat_id)
  responder_error(MSJ_DE_ERROR_USUARIO_NO_ENCONTRADO, STATUS_NOT_FOUND) if chat.nil?

  status :ok
  { chat_id: chat.chat_id, estado: chat.estado, user_handle: chat.user_handle }.to_json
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

delete '/mi-lista' do
  logger.debug("DELETE /mi-lista: #{params}")
  contenido = sistema_usuarios.eliminar_de_mi_lista(params[:email], params[:nombre_contenido])
  status :ok
  { titulo: contenido.titulo }.to_json
rescue UsuarioNoRegistradoError, ContenidoNoEstaEnMiListaError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/mi-lista' do
  logger.debug("GET /mi-lista: #{params}")
  lista = sistema_usuarios.consultar_mi_lista_de(params[:email])

  status :ok
  { contenidos: lista.map(&:titulo) }.to_json
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

post '/recomendaciones' do
  logger.debug("POST /recomendaciones: #{@params}")
  contenido = sistema_usuarios.compartir_contenido(@params[:email], @params[:user_handle],
                                                   @params[:nombre_contenido])

  status STATUS_CREATED
  { titulo: contenido.titulo }.to_json
rescue UsuarioNoRegistradoError, ContenidoNoExisteError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end
