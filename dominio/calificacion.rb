class Calificacion
  attr_reader :usuario, :contenido, :puntaje, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario, contenido, puntaje)
    @usuario = usuario
    @contenido = contenido
    @puntaje = puntaje
  end
end
