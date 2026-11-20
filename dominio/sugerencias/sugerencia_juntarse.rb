require_relative 'sugerencia'

class SugerenciaJuntarse < Sugerencia
  PUNTAJE_MINIMO_LIKE = 4

  def initialize(contenidos, contenidos_vistos, calificaciones)
    super(contenidos, contenidos_vistos)
    @calificaciones = calificaciones
  end

  def sugerir
    peliculas = obtener_peliculas(@contenidos)
    genero_ganador = obtener_genero_mas_likeado
    peliculas.select { |pelicula| pelicula.genero == genero_ganador }.sample
  end

  private

  def obtener_peliculas(contenidos)
    contenidos.select { |contenido| contenido.tipo == Pelicula::TIPO }
  end

  def obtener_genero_mas_likeado
    likes_peliculas = @calificaciones.select do |calificacion|
      calificacion.contenido.tipo == Pelicula::TIPO &&
        calificacion.puntaje >= PUNTAJE_MINIMO_LIKE
    end

    likes_peliculas.group_by { |calificacion| calificacion.contenido.genero }
                   .max_by { |_genero, califs| califs.size }
                   &.first
  end
end
