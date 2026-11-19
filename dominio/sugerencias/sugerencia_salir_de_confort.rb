class SugerenciaSalirDeConfort
  LIMITE_SUGERENCIAS = 3

  def self.sugerir(contenidos, contenidos_vistos)
    new(contenidos, contenidos_vistos).sugerir
  end

  def initialize(contenidos, contenidos_vistos)
    @contenidos = contenidos
    @contenidos_vistos = contenidos_vistos
  end

  def sugerir
    peliculas = obtener_peliculas_no_vistas
    return [] if peliculas.empty?

    _, candidatas = peliculas.group_by(&:genero)
                             .min_by { |genero, _| vistas_por_genero.fetch(genero, 0) }
    candidatas.sample(LIMITE_SUGERENCIAS)
  end

  private

  def vistas_por_genero
    obtener_peliculas_vistas.group_by(&:genero).transform_values(&:size)
  end

  def obtener_peliculas(contenido)
    contenido.select { |c| c.tipo == Pelicula::TIPO }
  end

  def obtener_peliculas_catalogo
    obtener_peliculas(@contenidos)
  end

  def obtener_peliculas_vistas
    obtener_peliculas(@contenidos_vistos)
  end

  def obtener_peliculas_no_vistas
    ids_vistos = obtener_peliculas_vistas.to_set(&:identificador)
    obtener_peliculas_catalogo.reject { |pelicula| ids_vistos.include?(pelicula.identificador) }
  end
end
