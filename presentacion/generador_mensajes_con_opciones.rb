require_relative 'generador_mensajes_abstracto'

class GeneradorMensajesConOpciones < GeneradorMensajesAbstracto
  attr_reader :texto, :opciones

  def initialize(texto, opciones)
    super(texto)
    @opciones = opciones
  end

  def self.generar_mensaje_pregunta_tipo_novedades(tipos)
    opciones = tipos.map { |callback, nombre| [nombre.capitalize, callback] }
    new('¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️', opciones)
  end
end
