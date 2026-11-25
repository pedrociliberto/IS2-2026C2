class GeneradorMensajesAbstracto
  def initialize(texto)
    @texto = texto
  end

  def generar
    @texto
  end

  def opciones
    []
  end

  def parse_mode
    nil
  end
end
