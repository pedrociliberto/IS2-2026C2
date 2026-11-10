require_relative './contenido_episodico'

class Serie < ContenidoEpisodico
  TIPO = 'serie'.freeze

  def temporadas
    episodios.map(&:temporada).uniq.sort
  end
end
