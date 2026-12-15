require_relative 'errores/errores_calificacion'

class Calificacion
  attr_reader :usuario, :contenido, :puntaje, :updated_on, :created_on
  attr_accessor :id

  PUNTAJES_VALIDOS = (1..5)

  def initialize(usuario, contenido, puntaje)
    validar_contenido(contenido)
    validar_puntaje(puntaje)

    @usuario = usuario
    @contenido = contenido
    @puntaje = puntaje
  end

  def cambiar_puntaje(puntaje)
    validar_puntaje(puntaje)
    @puntaje = puntaje
  end

  private

  def validar_contenido(contenido)
    raise NoCalificableError unless contenido.es_individualmente_visualizable?
  end

  def validar_puntaje(puntaje)
    raise PuntajeInvalidoError unless puntaje.is_a?(Integer) && PUNTAJES_VALIDOS.include?(puntaje)
  end
end
