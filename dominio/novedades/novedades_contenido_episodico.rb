require_relative 'novedades'
require_relative 'novedad_episodio'

class NovedadesContenidoEpisodico < Novedades
  private

  def candidatas
    @contenidos.flat_map do |contenido|
      contenido.episodios.map { |episodio| NovedadEpisodio.new(contenido, episodio) }
    end
  end
end
