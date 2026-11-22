require 'sinatra'

configure do
  set :sistema_reportes,
      SistemaReportes.new(settings.repositorio_contenidos, settings.repositorio_calificaciones)
end

def sistema_reportes
  settings.sistema_reportes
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

helpers do
  def datos_reporte(reporte)
    { tipo: reporte.tipo_contenido, identificador: reporte.identificador_contenido,
      titulo: reporte.titulo_contenido, likes: reporte.likes, dislikes: reporte.dislikes }
  end
end
