class RepositorioCalificacionesMock
  def initialize
    @calificaciones = []
  end

  def save(calificacion)
    @calificaciones << calificacion unless @calificaciones.include?(calificacion)
    calificacion
  end

  def buscar_por_usuario(usuario)
    @calificaciones.select { |calificacion| calificacion.usuario == usuario }
  end

  def buscar_por_contenido(id_contenido)
    @calificaciones.select { |calificacion| calificacion.contenido.identificador == id_contenido }
  end

  def buscar_por_usuario_y_contenido(usuario, id_contenido)
    @calificaciones.find do |calificacion|
      calificacion.usuario == usuario && calificacion.contenido.identificador == id_contenido
    end
  end
end
