require_relative './contenido_episodico'

class Serie < ContenidoEpisodico
  TIPO = 'serie'.freeze

  def agregar_episodio(episodio)
    episodio.validar_temporada_requerida!
    super
  end

  def temporadas
    episodios.map(&:temporada).uniq.sort
  end

  def reportar_likes(repositorio_calificaciones)
    calificaciones = obtener_calificaciones_episodios(repositorio_calificaciones)
    ReporteLikes.crear_para_serie(self, calificaciones)
  end

  private

  def obtener_calificaciones_episodios(repositorio_calificaciones)
    episodios.flat_map do |episodio|
      repositorio_calificaciones.buscar_por_contenido(episodio)
    end
  end
end
