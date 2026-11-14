require_relative './abstract_repository'

class RepositorioCalificaciones < AbstractRepository
  self.table_name = :calificaciones
  self.model_class = 'Calificacion'

  def initialize(repositorio_usuarios, repositorio_contenidos)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_contenidos = repositorio_contenidos
  end

  def buscar_por_usuario(usuario)
    load_collection(dataset.where(usuario_id: usuario.id).all)
  end

  def buscar_por_contenido(contenido)
    load_collection(dataset.where(id_contenido: contenido.identificador).all)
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
    calificacion = Calificacion.new(usuario, contenido, fila[:puntaje])
    calificacion.id = fila[:id]
    calificacion
  end

  def changeset(calificacion)
    {
      usuario_id: calificacion.usuario.id,
      id_contenido: calificacion.contenido.identificador,
      puntaje: calificacion.puntaje
    }
  end
end
