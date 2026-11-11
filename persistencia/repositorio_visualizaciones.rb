require_relative './abstract_repository'

class RepositorioVisualizaciones < AbstractRepository
  self.table_name = :visualizaciones
  self.model_class = 'Visualizacion'

  def initialize(repositorio_usuarios, repositorio_contenidos)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_contenidos = repositorio_contenidos
  end

  def buscar_por_usuario(usuario)
    load_collection(dataset.where(usuario_id: usuario.id).order(:id).all)
  end

  protected

  def load_object(fila)
    usuario = @repositorio_usuarios.find(fila[:usuario_id])
    contenido = @repositorio_contenidos.buscar_contenido_o_episodio(fila[:id_contenido])
    visualizacion = Visualizacion.new(usuario, contenido)
    visualizacion.id = fila[:id]
    visualizacion
  end

  def changeset(visualizacion)
    {
      usuario_id: visualizacion.usuario.id,
      id_contenido: visualizacion.contenido.identificador
    }
  end
end
