class RespuestaConOpciones
  attr_reader :texto, :opciones

  def initialize(texto, opciones)
    @texto = texto
    @opciones = opciones
  end
end
