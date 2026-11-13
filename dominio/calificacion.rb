class Calificacion
  attr_reader :usuario, :contenido, :puntaje

  def initialize(usuario, contenido, puntaje)
    @usuario = usuario
    @contenido = contenido
    @puntaje = puntaje
  end
end
