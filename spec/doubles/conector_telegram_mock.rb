class ConectorTelegramMock
  attr_reader :solicitudes, :opciones_de_calificacion

  def initialize
    @solicitudes = Hash.new { |hash, key| hash[key] = Hash.new(0) }
    @opciones_de_calificacion = {}
  end

  def enviar_solicitud_de_calificacion(usuario, contenido, opciones)
    @solicitudes[usuario.email][contenido.identificador] += 1
    @opciones_de_calificacion[usuario.email] = opciones
  end
end
