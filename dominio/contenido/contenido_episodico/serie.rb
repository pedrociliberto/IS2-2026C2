require_relative './contenido_episodico'

class Serie < ContenidoEpisodico
  TIPO = 'serie'.freeze

  def agregar_episodio(episodio)
    episodio.validar_temporada_requerida!
    super
  end

  def temporadas
    episodios.map(&:temporada).uniq.sort
  end

  def que_temporadas_complete_si_vi?(episodios_vistos)
    ids_vistos = episodios_vistos.map(&:identificador)
    temporadas.select do |temporada|
      episodios.select { |episodio| episodio.temporada == temporada }
               .all? { |episodio| ids_vistos.include?(episodio.identificador) }
    end
  end

  private

  def puntaje_de_usuario(calificaciones_usuario)
    temporadas_completas = que_temporadas_complete_si_vi?(calificaciones_usuario.map(&:contenido))
    validas = calificaciones_usuario.select do |calificacion|
      temporadas_completas.include?(calificacion.contenido.temporada)
    end
    promedio_redondeado(validas) if validas.any?
  end

  def formatear_titulo_episodio(episodio)
    "Episodio #{episodio.numero}: #{episodio.nombre} - Temporada #{episodio.temporada} - #{@titulo}"
  end
end
