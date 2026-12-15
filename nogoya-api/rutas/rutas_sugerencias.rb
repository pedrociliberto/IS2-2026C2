require 'sinatra'

def construir_repositorios_contenido_sugerencias
  RepositoriosContenido.new(settings.repositorio_contenidos,
                            settings.repositorio_visualizaciones,
                            settings.repositorio_solicitudes_calificacion,
                            settings.repositorio_calificaciones)
end

def construir_sistema_sugerencias
  SistemaSugerencias.new(
    RepositoriosUsuario.new(settings.repositorio_usuarios, settings.repositorio_chats,
                            settings.repositorio_mi_lista),
    construir_repositorios_contenido_sugerencias,
    settings.conector_clima
  )
end

configure do
  set :sistema_sugerencias, construir_sistema_sugerencias
end

def sistema_sugerencias
  settings.sistema_sugerencias
end

# "Solo quiero 'distender'" es el nombre de la sugerencia, no un verbo.
get '/sugerencias/distender' do
  logger.debug("GET /sugerencias/distender: #{params}")
  contenidos = sistema_sugerencias.obtener_sugerencias_para_distenderse(params[:email])

  status :ok
  { sugerencias: contenidos.map(&:titulo) }.to_json
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/sugerencias/salir-de-confort' do
  logger.debug("GET /sugerencias/salir-de-confort: #{params}")
  contenidos = sistema_sugerencias.obtener_sugerencias_salir_de_confort(params[:email])

  status :ok
  { sugerencias: contenidos.map(&:titulo) }.to_json
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/sugerencias/juntarse' do
  logger.debug("GET /sugerencias/juntarse: #{params}")
  resultado = sistema_sugerencias.obtener_sugerencia_para_juntarse(params[:email],
                                                                   params[:user_handle])

  status :ok
  { sugerencia: resultado.pelicula&.titulo, vio_contenido: resultado.vio_contenido }.to_json
rescue UserHandleFaltanteError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end
