require_relative 'novedad'

class NovedadEpisodio < Novedad
  def initialize(contenido, episodio)
    super(contenido)
    @episodio = episodio
  end

  def nombre_episodio
    @episodio.nombre
  end

  def episodio
    @episodio.numero
  end

  def temporada
    @episodio.temporada
  end

  def fecha_carga
    @episodio.fecha_carga
  end
end
