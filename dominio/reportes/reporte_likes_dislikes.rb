class ReporteLikesDislikes
  attr_reader :contenido, :likes, :dislikes

  UMBRAL_MINIMO_LIKE = 4
  UMBRAL_MAXIMO_DISLIKE = 2
  PORCENTAJE_MINIMO_CALIFICADO_MINISERIE = Rational(60, 100)

  def self.crear_para_pelicula(pelicula, calificaciones)
    puntajes = calificaciones.map(&:puntaje)
    new(pelicula, contar_likes(puntajes), contar_dislikes(puntajes))
  end

  def self.crear_para_serie(serie, calificaciones)
    puntajes = por_usuario(calificaciones).filter_map { |calif| puntaje_en_serie(serie, calif) }
    new(serie, contar_likes(puntajes), contar_dislikes(puntajes))
  end

  def self.crear_para_miniserie(miniserie, calificaciones)
    puntajes = por_usuario(calificaciones).filter_map do |calif|
      puntaje_en_miniserie(miniserie, calif)
    end
    new(miniserie, contar_likes(puntajes), contar_dislikes(puntajes))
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
  private_class_method :contar_likes

  def self.contar_dislikes(puntajes)
    puntajes.count { |puntaje| puntaje <= UMBRAL_MAXIMO_DISLIKE }
  end
  private_class_method :contar_dislikes

  def self.por_usuario(calificaciones)
    calificaciones.group_by { |calificacion| calificacion.usuario.email }.values
  end
  private_class_method :por_usuario

  def self.puntaje_en_serie(serie, calificaciones_usuario)
    episodios_calificados = calificaciones_usuario.map(&:contenido)
    temporadas_completas = serie.que_temporadas_complete_si_vi?(episodios_calificados)
    validas = calificaciones_usuario.select do |calificacion|
      temporadas_completas.include?(calificacion.contenido.temporada)
    end
    promedio_redondeado(validas) if validas.any?
  end
  private_class_method :puntaje_en_serie

  def self.puntaje_en_miniserie(miniserie, calificaciones_usuario)
    return unless califico_porcentaje_minimo?(miniserie, calificaciones_usuario)

    promedio_redondeado(calificaciones_usuario)
  end
  private_class_method :puntaje_en_miniserie

  def self.califico_porcentaje_minimo?(miniserie, calificaciones_usuario)
    calificaciones_usuario.size >=
      miniserie.episodios.size * PORCENTAJE_MINIMO_CALIFICADO_MINISERIE
  end
  private_class_method :califico_porcentaje_minimo?

  def self.promedio_redondeado(calificaciones)
    (calificaciones.sum(&:puntaje).to_f / calificaciones.size).round
  end
  private_class_method :promedio_redondeado
end
