class Novedades
  def initialize(peliculas)
    @peliculas = peliculas
  end

  def obtener
    @peliculas.max_by(&:fecha_carga)
  end
end
