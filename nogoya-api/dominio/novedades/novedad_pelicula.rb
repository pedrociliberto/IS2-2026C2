require_relative 'novedad'

class NovedadPelicula < Novedad
  def fecha_carga
    @contenido.fecha_carga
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
