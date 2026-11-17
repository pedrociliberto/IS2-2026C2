require_relative 'novedad_episodio'

class NovedadesMiniseries
  def initialize(miniseries)
    @miniseries = miniseries
  end

  def obtener
    novedades_de_episodios.max_by(&:fecha_carga)
  end

  private

  def novedades_de_episodios
    @miniseries.flat_map do |miniserie|
      miniserie.episodios.map { |episodio| NovedadEpisodio.new(miniserie, episodio) }
    end
  end
end
