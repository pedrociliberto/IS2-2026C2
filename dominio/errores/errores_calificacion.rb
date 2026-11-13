class PuntajeInvalidoError < StandardError
  def initialize
    super('La calificación debe ser un puntaje del 1 al 5')
  end
end
