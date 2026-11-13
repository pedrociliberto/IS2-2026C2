class RepositorioSolicitudesCalificacionMock
  def initialize
    @solicitudes = Hash.new { |hash, key| hash[key] = [] }
  end

  def save(solicitud_calificacion)
    @solicitudes[solicitud_calificacion.usuario.email] << solicitud_calificacion
  end

  def recuperar_por_usuario(usuario)
    @solicitudes[usuario.email]
  end
end
