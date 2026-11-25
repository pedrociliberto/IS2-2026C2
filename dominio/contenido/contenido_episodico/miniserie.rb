require_relative './contenido_episodico'

class Miniserie < ContenidoEpisodico
  TIPO = 'miniserie'.freeze
  PORCENTAJE_MINIMO_CALIFICADO = Rational(60, 100)

  private

  def puntaje_de_usuario(calificaciones_usuario)
    return unless califico_porcentaje_minimo?(calificaciones_usuario)

    promedio_redondeado(calificaciones_usuario)
  end

  def califico_porcentaje_minimo?(calificaciones_usuario)
    calificaciones_usuario.size >= episodios.size * PORCENTAJE_MINIMO_CALIFICADO
  end

  def formatear_titulo_episodio(episodio)
    "Episodio #{episodio.numero}: #{episodio.nombre} - #{@titulo}"
  end
end
