class RepositorioSolicitudesCalificacionMock
  def initialize
    @solicitudes = Hash.new { |hash, key| hash[key] = [] }
  end

  def save(solicitud_calificacion)
    @solicitudes[solicitud_calificacion.usuario.email] << solicitud_calificacion
  end

  def recuperar_por_usuario_en_orden_de_creacion(usuario)
    return [] if usuario.nil?

    @solicitudes[usuario.email].dup
  end

  def buscar_por_usuario_y_contenido(usuario, id_contenido)
    @solicitudes[usuario.email].find do |solicitud|
      solicitud.contenido.identificador == id_contenido
    end
  end

  def destroy(solicitud_calificacion)
    @solicitudes[solicitud_calificacion.usuario.email].delete(solicitud_calificacion)
  end
end
