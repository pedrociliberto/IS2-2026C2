require_relative './abstract_repository'

class RepositorioSolicitudesCalificacion < AbstractRepository
  self.table_name = :solicitudes_calificacion
  self.model_class = 'SolicitudCalificacion'

  def initialize(repositorio_usuarios, repositorio_contenidos)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_contenidos = repositorio_contenidos
  end

  def recuperar_por_usuario_en_orden_de_creacion(usuario)
    return [] if usuario.nil?

    load_collection(dataset.where(usuario_id: usuario.id).order(:id).all)
  end

  def buscar_por_usuario_y_contenido(usuario, id_contenido)
    fila = dataset.where(usuario_id: usuario.id, id_contenido:).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(fila)
    usuario = @repositorio_usuarios.find(fila[:usuario_id])
    contenido = @repositorio_contenidos.buscar_contenido_o_episodio(fila[:id_contenido])
    solicitud = SolicitudCalificacion.new(usuario, contenido)
    solicitud.id = fila[:id]
    solicitud
  end

  def changeset(solicitud)
    {
      usuario_id: solicitud.usuario.id,
      id_contenido: solicitud.contenido.identificador
    }
  end
end
