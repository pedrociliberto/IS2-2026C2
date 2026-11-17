class NovedadPelicula
  def initialize(pelicula)
    @pelicula = pelicula
  end

  def titulo
    @pelicula.titulo
  end

  def fecha_carga
    @pelicula.fecha_carga
  end

  def nombre_episodio
    nil
  end

  def episodio
    nil
  end

  def temporada
    nil
  end
end
