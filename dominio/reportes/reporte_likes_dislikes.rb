class ReporteLikesDislikes
  attr_reader :contenido, :likes, :dislikes

  UMBRAL_MINIMO_LIKE = 4
  UMBRAL_MAXIMO_DISLIKE = 2

  def self.crear(contenido, puntajes)
    new(contenido, contar_likes(puntajes), contar_dislikes(puntajes))
  end

  def initialize(contenido, likes, dislikes)
    @contenido = contenido
    @likes = likes
    @dislikes = dislikes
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
    @contenido == other.contenido && @likes == other.likes && @dislikes == other.dislikes
  end

  def self.contar_likes(puntajes)
    puntajes.count { |puntaje| puntaje >= UMBRAL_MINIMO_LIKE }
  end

  def self.contar_dislikes(puntajes)
    puntajes.count { |puntaje| puntaje <= UMBRAL_MAXIMO_DISLIKE }
  end

  private_class_method :contar_likes, :contar_dislikes
end
