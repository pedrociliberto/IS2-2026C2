class SolicitudCalificacion
  attr_reader :usuario, :contenido

  def initialize(usuario, contenido)
    @usuario = usuario
    @contenido = contenido
  end

  def enviar_notificacion(conector)
    conector.enviar_solicitud_de_calificacion(@usuario, @contenido)
    @usuario.actualizar_estado(:calificando)
  end
end
