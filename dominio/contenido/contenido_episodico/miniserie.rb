require_relative './contenido_episodico'
require_relative '../../reportes/reporte_likes'

class Miniserie < ContenidoEpisodico
  TIPO = 'miniserie'.freeze

  def reportar_likes(repositorio_calificaciones)
    calificaciones = episodios.flat_map do |episodio|
      repositorio_calificaciones.buscar_por_contenido(episodio)
    end
    ReporteLikes.crear_para_miniserie(self, calificaciones)
  end

  private

  def formatear_titulo_episodio(episodio)
    "Episodio #{episodio.numero}: #{episodio.nombre} - #{@titulo}"
  end
end
