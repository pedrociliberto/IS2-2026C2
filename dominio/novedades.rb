class Novedades
  MSJ_RESPONSABILIDAD_DE_SUBCLASE = 'Debe ser implementado por las subclases'.freeze

  def initialize(contenidos)
    @contenidos = contenidos
  end

  def obtener
    candidatas.max_by(&:fecha_carga)
  end

  private

  def candidatas
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end
end
