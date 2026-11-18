class ReporteLikesDislikes
  attr_reader :contenido, :likes, :dislikes

  UMBRAL_MINIMO_LIKE = 4
  UMBRAL_MAXIMO_DISLIKE = 2
  PORCENTAJE_MINIMO_CALIFICADO_MINISERIE = Rational(60, 100)

  def self.crear_para_pelicula(pelicula, calificaciones)
    likes = calificaciones.count { |calificacion| calificacion.puntaje >= UMBRAL_MINIMO_LIKE }
    dislikes = calificaciones.count { |calificacion| calificacion.puntaje <= UMBRAL_MAXIMO_DISLIKE }
    new(pelicula, likes, dislikes)
  end

  def self.crear_para_serie(serie, calificaciones)
    likes = calificaciones.group_by { |c| c.usuario.email }.count do |_email, califs_usuario|
      dio_like_a_serie?(serie, califs_usuario)
    end
    new(serie, likes)
  end

  def self.crear_para_miniserie(miniserie, calificaciones)
    likes = calificaciones.group_by { |c| c.usuario.email }.count do |_email, califs_usuario|
      califico_porcentaje_minimo?(miniserie, califs_usuario) &&
        promedio_redondeado(califs_usuario) >= UMBRAL_MINIMO_LIKE
    end
    new(miniserie, likes)
  end

  def initialize(contenido, likes, dislikes = 0)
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
    @contenido == other.contenido && @likes == other.likes
  end

  def self.dio_like_a_serie?(serie, calificaciones_usuario)
    episodios_calificados = calificaciones_usuario.map(&:contenido)
    temporadas_completas = serie.que_temporadas_complete_si_vi?(episodios_calificados)
    validas = calificaciones_usuario.select do |calificacion|
      temporadas_completas.include?(calificacion.contenido.temporada)
    end
    validas.any? && promedio_redondeado(validas) >= UMBRAL_MINIMO_LIKE
  end
  private_class_method :dio_like_a_serie?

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
