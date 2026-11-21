require_relative '../errores/errores_contenido'

class SistemaReportes
  def initialize(repositorio_contenidos, repositorio_calificaciones)
    @repositorio_contenidos = repositorio_contenidos
    @repositorio_calificaciones = repositorio_calificaciones
  end

  def armar_reporte_para(id_contenido)
    contenido = recuperar_contenido(id_contenido)
    contenido.reportar_likes_dislikes(@repositorio_calificaciones)
  end

  def armar_reporte
    contenidos_por_tipo = @repositorio_contenidos.all.group_by(&:tipo)
    orden_de_tipos_en_reporte
      .flat_map { |tipo| contenidos_por_tipo.fetch(tipo, []) }
      .map { |contenido| contenido.reportar_likes_dislikes(@repositorio_calificaciones) }
  end

  private

  def orden_de_tipos_en_reporte
    [Pelicula::TIPO, Serie::TIPO, Miniserie::TIPO]
  end

  def recuperar_contenido(identificador)
    @repositorio_contenidos.buscar_contenido_o_episodio(identificador) ||
      raise(ContenidoNoExisteError)
  end
end
