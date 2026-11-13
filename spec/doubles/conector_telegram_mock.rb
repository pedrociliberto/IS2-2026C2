class ConectorTelegramMock
  attr_reader :solicitudes

  def initialize
    @solicitudes = []
  end

  def enviar_solicitud_de_calificacion(usuario, contenido)
    @solicitudes << { email: usuario.email, id_contenido: contenido.identificador }
  end
end
