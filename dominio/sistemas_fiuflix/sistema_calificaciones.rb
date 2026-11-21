require_relative '../errores/errores_contenido'
require_relative '../errores/errores_calificacion'

class SistemaCalificaciones
  def initialize(repositorio_usuarios, repositorio_contenidos,
                 repositorio_solicitudes_calificacion, repositorio_calificaciones,
                 conector_telegram)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_contenidos = repositorio_contenidos
    @repositorio_solicitudes_calificacion = repositorio_solicitudes_calificacion
    @repositorio_calificaciones = repositorio_calificaciones
    @conector_telegram = conector_telegram
  end

  def calificar(email, id_contenido, puntaje)
    usuario = recuperar_usuario(email)
    contenido = recuperar_contenido(id_contenido)
    solicitud = @repositorio_solicitudes_calificacion.buscar_por_usuario_y_contenido(usuario,
                                                                                     id_contenido)
    raise SolicitudCalificacionNoExisteError if solicitud.nil?

    calificacion = @repositorio_calificaciones.buscar_por_usuario_y_contenido(usuario, id_contenido)
    if calificacion.nil?
      calificacion = Calificacion.new(usuario, contenido, puntaje)
    else
      calificacion.cambiar_puntaje(puntaje)
    end
    @repositorio_calificaciones.save(calificacion)
    eliminar_solicitud_de_calificacion(solicitud)
    calificacion
  end

  def calificaciones_de(email)
    usuario = recuperar_usuario(email)
    @repositorio_calificaciones.buscar_por_usuario(usuario)
  end

  def calificacion_de(email, id_contenido)
    usuario = recuperar_usuario(email)
    recuperar_contenido(id_contenido)
    @repositorio_calificaciones.buscar_por_usuario_y_contenido(usuario, id_contenido)
  end

  def reenviar_solicitud_de_calificacion_pendiente(chat_id)
    usuario = @repositorio_usuarios.buscar_por_chat_id(chat_id) || raise(UsuarioNoRegistradoError)
    solicitud = obtener_solicitudes_de_calificacion_pendientes_para(usuario).first
    raise SinSolicitudesCalificacionPendientesError if solicitud.nil?

    solicitud.enviar_notificacion(@conector_telegram)
    solicitud
  end

  private

  def recuperar_usuario(email)
    @repositorio_usuarios.buscar_por_email(email) || raise(UsuarioNoRegistradoError)
  end

  def recuperar_contenido(identificador)
    @repositorio_contenidos.buscar_contenido_o_episodio(identificador) ||
      raise(ContenidoNoExisteError)
  end

  def eliminar_solicitud_de_calificacion(solicitud)
    @repositorio_solicitudes_calificacion.destroy(solicitud)
    pendientes = obtener_solicitudes_de_calificacion_pendientes_para(solicitud.usuario)
    actualizar_estado(solicitud.usuario, :disponible) if pendientes.empty?
  end

  def actualizar_estado(usuario, estado)
    usuario.actualizar_estado(estado)
    @repositorio_usuarios.save(usuario)
  end

  def obtener_solicitudes_de_calificacion_pendientes_para(usuario)
    @repositorio_solicitudes_calificacion
      .recuperar_por_usuario_en_orden_de_creacion(usuario)
  end
end
