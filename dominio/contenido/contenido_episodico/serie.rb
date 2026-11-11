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

  def es_individualmente_visualizable?
    false
  end
end
