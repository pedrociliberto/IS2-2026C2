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

  def reportar_likes(_repositorio_calificaciones)
    # calificaciones = buscar_calificaciones_por_episodio(repositorio_calificaciones)
    ReporteLikes.crear_para_serie(self, calificaciones)
  end
end
