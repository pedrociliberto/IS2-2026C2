class Sugerencia
  MSJ_RESPONSABILIDAD_DE_SUBCLASE = 'Debe ser implementado por las subclases'.freeze
  LIMITE_SUGERENCIAS = 3

  def self.sugerir(...)
    new(...).sugerir
  end

  def initialize(contenidos, contenidos_vistos)
    @contenidos = contenidos
    @contenidos_vistos = contenidos_vistos
  end

  def sugerir
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end

  private

  def seleccionar_peliculas(contenidos)
    contenidos.select(&:pelicula?)
  end

  def filtrar_no_vistos(contenidos, vistos)
    ids_vistos = vistos.to_set(&:identificador)
    contenidos.reject { |contenido| ids_vistos.include?(contenido.identificador) }
  end
end
