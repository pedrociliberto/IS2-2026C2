require_relative 'novedad'

class NovedadPelicula < Novedad
  def fecha_carga
    @contenido.fecha_carga
  end
end
