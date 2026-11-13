class RepositorioCalificacionesMock
  def initialize
    @calificaciones = []
  end

  def save(calificacion)
    @calificaciones << calificacion
    calificacion
  end

  def buscar_por_usuario_y_contenido(usuario, id_contenido)
    @calificaciones.find do |calificacion|
      calificacion.usuario == usuario && calificacion.contenido.identificador == id_contenido
    end
  end
end
