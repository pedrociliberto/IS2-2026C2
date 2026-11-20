require_relative 'sugerencia'
require_relative 'resultado_sugerencia_juntarse'

class SugerenciaJuntarse < Sugerencia
  PUNTAJE_MINIMO_LIKE = 4

  def initialize(contenidos, contenidos_vistos, calificaciones)
    super(contenidos, contenidos_vistos)
    @calificaciones = calificaciones
  end

  def sugerir
    pelicula = elegir_pelicula
    ResultadoSugerenciaJuntarse.new(pelicula, !@contenidos_vistos.empty?)
  end

  private

  def elegir_pelicula
    peliculas = obtener_peliculas(@contenidos)
    return nil if peliculas.empty?

    genero_ganador = obtener_genero_mas_likeado
    return ultima_pelicula_cargada(peliculas) if genero_ganador.nil?

    peliculas.select { |pelicula| pelicula.genero == genero_ganador }.sample
  end

  def obtener_peliculas(contenidos)
    contenidos.select { |c| c.is_a?(Pelicula) }
  end

  def obtener_genero_mas_likeado
    likes_peliculas = @calificaciones.select do |calificacion|
      calificacion.contenido.is_a?(Pelicula) &&
        calificacion.puntaje >= PUNTAJE_MINIMO_LIKE
    end

    likes_peliculas.group_by { |calificacion| calificacion.contenido.genero }
                   .max_by { |_genero, califs| califs.size }
                   &.first
  end

  def ultima_pelicula_cargada(peliculas)
    peliculas.max_by(&:fecha_carga)
  end
end
