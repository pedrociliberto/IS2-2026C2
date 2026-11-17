class NovedadEpisodio
  def initialize(contenido, episodio)
    @contenido = contenido
    @episodio = episodio
  end

  def titulo
    @contenido.titulo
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
