require_relative 'errores/errores_calificacion'

class Calificacion
  attr_reader :usuario, :contenido, :puntaje, :updated_on, :created_on
  attr_accessor :id

  PUNTAJES_VALIDOS = (1..5)

  def initialize(usuario, contenido, puntaje)
    raise PuntajeInvalidoError unless puntaje.is_a?(Integer) && PUNTAJES_VALIDOS.include?(puntaje)

    @usuario = usuario
    @contenido = contenido
    @puntaje = puntaje
  end
end
