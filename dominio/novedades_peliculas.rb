require_relative 'novedades'
require_relative 'novedad_pelicula'

class NovedadesPeliculas < Novedades
  private

  def candidatas
    @contenidos.map { |pelicula| NovedadPelicula.new(pelicula) }
  end
end
