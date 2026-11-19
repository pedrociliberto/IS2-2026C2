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
    generos_vistos = obtener_generos_vistos
    peliculas = obtener_peliculas
    candidatas = peliculas.reject { |pelicula| generos_vistos.include?(pelicula.genero) }
    candidatas.sample(LIMITE_SUGERENCIAS)
  end

  private

  def obtener_generos_vistos
    @contenidos_vistos.map(&:genero).uniq
  end

  def obtener_peliculas
    @contenidos.select { |contenido| contenido.tipo == Pelicula::TIPO }
  end
end
