require 'sinatra'

MSJ_DE_ERROR_CALIFICACION_NO_ENCONTRADA = 'calificación no encontrada'.freeze

configure do
  set :sistema_calificaciones,
      SistemaCalificaciones.new(settings.repositorio_usuarios, settings.repositorio_contenidos,
                                settings.repositorio_solicitudes_calificacion,
                                settings.repositorio_calificaciones, settings.conector_telegram)
end

def sistema_calificaciones
  settings.sistema_calificaciones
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
