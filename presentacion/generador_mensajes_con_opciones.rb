class GeneradorMensajesConOpciones
  attr_reader :opciones

  def initialize(texto, opciones)
    @texto = texto
    @opciones = opciones
  end

  def generar
    @texto
  end

  def self.generar_mensaje_pregunta_tipo_novedades(tipos)
    opciones = tipos.map { |callback, nombre| [nombre.capitalize, callback] }
    new('¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️', opciones)
  end
end
