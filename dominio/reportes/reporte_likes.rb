class ReporteLikes
  attr_reader :contenido, :likes

  def initialize(contenido, _calificaciones)
    @contenido = contenido
    @likes = 0
  end

  def ==(other)
    @contenido == other.contenido && @likes == other.likes
  end
end
