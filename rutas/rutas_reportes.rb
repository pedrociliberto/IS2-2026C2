require 'sinatra'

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
