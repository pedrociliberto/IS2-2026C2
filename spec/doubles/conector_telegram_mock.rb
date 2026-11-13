class ConectorTelegramMock
  attr_reader :solicitudes

  def initialize
    @solicitudes = Hash.new { |hash, key| hash[key] = Hash.new(0) }
  end

  def enviar_solicitud_de_calificacion(usuario, contenido, _opciones)
    @solicitudes[usuario.email][contenido.identificador] += 1
  end
end
