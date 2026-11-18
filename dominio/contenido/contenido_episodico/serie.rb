require_relative './contenido_episodico'
require_relative '../../reportes/reporte_likes_dislikes'

class Serie < ContenidoEpisodico
  TIPO = 'serie'.freeze

  def agregar_episodio(episodio)
    episodio.validar_temporada_requerida!
    super
  end

  def temporadas
    episodios.map(&:temporada).uniq.sort
  end

  def que_temporadas_complete_si_vi?(episodios_vistos)
    ids_vistos = episodios_vistos.map(&:identificador)
    temporadas.select do |temporada|
      episodios.select { |episodio| episodio.temporada == temporada }
               .all? { |episodio| ids_vistos.include?(episodio.identificador) }
    end
  end

  def reportar_likes_dislikes(repositorio_calificaciones)
    calificaciones = episodios.flat_map do |episodio|
      repositorio_calificaciones.buscar_por_contenido(episodio)
    end
    ReporteLikesDislikes.crear_para_serie(self, calificaciones)
  end

  private

  def formatear_titulo_episodio(episodio)
    "Episodio #{episodio.numero}: #{episodio.nombre} - Temporada #{episodio.temporada} - #{@titulo}"
  end
end
