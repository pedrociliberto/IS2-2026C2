require_relative '../errores/errores_contenido'

class Novedades
  MSJ_RESPONSABILIDAD_DE_SUBCLASE = 'Debe ser implementado por las subclases'.freeze
  CANTIDAD_MAXIMA = 10

  def initialize(contenidos)
    @contenidos = contenidos
  end

  def obtener
    novedades = candidatas
    raise SinNovedadesError if novedades.empty?

    novedades.sort_by { |novedad| [novedad.fecha_carga, rand] }.reverse.first(CANTIDAD_MAXIMA)
  end

  private

  def candidatas
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end
end
