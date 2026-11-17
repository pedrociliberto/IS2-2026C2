class Novedad
  MSJ_RESPONSABILIDAD_DE_SUBCLASE = 'Debe ser implementado por las subclases'.freeze

  def initialize(contenido)
    @contenido = contenido
  end

  def titulo
    @contenido.titulo
  end

  def fecha_carga
    raise NotImplementedError, MSJ_RESPONSABILIDAD_DE_SUBCLASE
  end
end
