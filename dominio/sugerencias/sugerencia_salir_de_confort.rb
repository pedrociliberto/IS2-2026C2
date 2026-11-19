class SugerenciaSalirDeConfort
  def initialize(contenidos, contenidos_vistos)
    @contenidos = contenidos
    @contenidos_vistos = contenidos_vistos
  end

  def sugerir
    generos_vistos = obtener_generos_vistos
    @contenidos.reject { |contenido| generos_vistos.include?(contenido.genero) }
  end

  private

  def obtener_generos_vistos
    @contenidos_vistos.map(&:genero).uniq
  end
end
