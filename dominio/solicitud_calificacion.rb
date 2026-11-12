class SolicitudCalificacion
  attr_reader :usuario, :contenido

  def initialize(usuario, contenido)
    @usuario = usuario
    @contenido = contenido
  end
end
