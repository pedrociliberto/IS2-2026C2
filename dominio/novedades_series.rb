require_relative 'novedad_episodio'

class NovedadesSeries
  def initialize(series)
    @series = series
  end

  def obtener
    novedades_de_episodios.max_by(&:fecha_carga)
  end

  private

  def novedades_de_episodios
    @series.flat_map do |serie|
      serie.episodios.map { |episodio| NovedadEpisodio.new(serie, episodio) }
    end
  end
end
