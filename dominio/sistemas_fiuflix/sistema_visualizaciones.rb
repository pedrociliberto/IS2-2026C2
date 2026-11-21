require_relative '../errores/errores_contenido'

class SistemaVisualizaciones
  def initialize(repositorio_usuarios, repositorio_contenidos, repositorio_visualizaciones,
                 repositorio_solicitudes_calificacion, conector_telegram)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_contenidos = repositorio_contenidos
    @repositorio_visualizaciones = repositorio_visualizaciones
    @repositorio_solicitudes_calificacion = repositorio_solicitudes_calificacion
    @conector_telegram = conector_telegram
  end

  def registrar_visualizacion(email, id_contenido)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    contenido = @repositorio_contenidos.buscar_contenido_o_episodio(id_contenido)
    visualizacion = Visualizacion.new(usuario, contenido)
    enviar_solicitud_de_calificacion(usuario, contenido)
    @repositorio_visualizaciones.save(visualizacion)
  end

  def visualizaciones_de(email)
    usuario = recuperar_usuario(email)
    @repositorio_visualizaciones.buscar_por_usuario(usuario)
  end

  def visualizaciones
    @repositorio_visualizaciones.all
  end

  private

  def recuperar_usuario(email)
    @repositorio_usuarios.buscar_por_email(email) || raise(UsuarioNoRegistradoError)
  end

  def enviar_solicitud_de_calificacion(usuario, contenido)
    pendientes = obtener_solicitudes_de_calificacion_pendientes_para(usuario)
    return if hay_solicitud_pendiente_con_identificador?(pendientes, contenido.identificador)

    solicitud_calificacion = SolicitudCalificacion.new(usuario, contenido)
    @repositorio_solicitudes_calificacion.save(solicitud_calificacion)
    return unless pendientes.empty?

    enviar_solicitud(solicitud_calificacion)
  end

  def enviar_solicitud(solicitud)
    solicitud.enviar_notificacion(@conector_telegram)
    actualizar_estado(solicitud.usuario, :calificando)
  end

  def actualizar_estado(usuario, estado)
    usuario.actualizar_estado(estado)
    @repositorio_usuarios.save(usuario)
  end

  def obtener_solicitudes_de_calificacion_pendientes_para(usuario)
    @repositorio_solicitudes_calificacion
      .recuperar_por_usuario_en_orden_de_creacion(usuario)
  end

  def hay_solicitud_pendiente_con_identificador?(pendientes, identificador)
    pendientes.any? { |solicitud| solicitud.contenido.identificador == identificador }
  end
end
