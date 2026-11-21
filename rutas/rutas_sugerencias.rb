require 'sinatra'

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
rescue ArgumentError => e
  responder_error(e.message, STATUS_BAD_REQUEST)
rescue UsuarioNoRegistradoError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end
