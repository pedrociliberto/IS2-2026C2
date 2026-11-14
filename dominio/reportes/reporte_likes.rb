class ReporteLikes
  attr_reader :contenido, :likes

  UMBRAL_MINIMO = 4

  def self.crear_para_pelicula(pelicula, calificaciones)
    likes = calificaciones.count { |calificacion| calificacion.puntaje >= UMBRAL_MINIMO }
    new(pelicula, likes)
  end

  def self.crear_para_serie(serie, _calificaciones)
    new(serie, 0)
  end

  def initialize(contenido, likes)
    @contenido = contenido
    @likes = likes
  end

  def tipo_contenido
    @contenido.tipo
  end

  def identificador_contenido
    @contenido.identificador
  end

  def titulo_contenido
    @contenido.titulo
  end

  def ==(other)
    @contenido == other.contenido && @likes == other.likes
  end
end
