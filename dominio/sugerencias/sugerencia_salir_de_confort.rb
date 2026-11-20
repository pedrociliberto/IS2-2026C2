require_relative 'sugerencia'

class SugerenciaSalirDeConfort < Sugerencia
  def sugerir
    peliculas = obtener_peliculas_no_vistas
    return [] if peliculas.empty?

    _, candidatas = peliculas.group_by(&:genero)
                             .min_by { |genero, _| vistas_por_genero.fetch(genero, 0) }
    candidatas.sample(LIMITE_SUGERENCIAS)
  end

  private

  def vistas_por_genero
    @contenidos_vistos.group_by(&:genero).transform_values(&:size)
  end

  def obtener_peliculas(contenido)
    contenido.select { |c| c.tipo == Pelicula::TIPO }
  end

  def obtener_peliculas_catalogo
    obtener_peliculas(@contenidos)
  end

  def obtener_peliculas_no_vistas
    filtrar_no_vistos(obtener_peliculas_catalogo, @contenidos_vistos)
  end
end
