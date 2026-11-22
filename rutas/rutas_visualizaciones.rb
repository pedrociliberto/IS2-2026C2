require 'sinatra'

configure do
  set :sistema_visualizaciones,
      SistemaVisualizaciones.new(settings.repositorio_usuarios, settings.repositorio_contenidos,
                                 settings.repositorio_visualizaciones,
                                 settings.repositorio_solicitudes_calificacion,
                                 settings.conector_telegram)
end

def sistema_visualizaciones
  settings.sistema_visualizaciones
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
