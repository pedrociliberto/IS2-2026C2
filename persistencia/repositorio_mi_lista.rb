require_relative './abstract_repository'

class RepositorioMiLista < AbstractRepository
  self.table_name = :mis_listas
  self.model_class = 'MiLista'

  def initialize(repositorio_usuarios, repositorio_contenidos)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_contenidos = repositorio_contenidos
  end

  def save(mi_lista)
    super
    guardar_contenidos(mi_lista)
    mi_lista
  end

  def buscar_por_usuario(usuario)
    fila = dataset.where(usuario_id: usuario.id).first
    return MiLista.new(usuario) if fila.nil?

    load_object(fila)
  end

  def borrar_por_usuario(usuario)
    dataset.where(usuario_id: usuario.id).delete
  end

  protected

  def load_object(fila)
    usuario = @repositorio_usuarios.find(fila[:usuario_id])
    mi_lista = MiLista.new(usuario)
    mi_lista.id = fila[:id]
    cargar_contenidos(mi_lista)
    mi_lista
  end

  def changeset(mi_lista)
    { usuario_id: mi_lista.usuario.id }
  end

  private

  def guardar_contenidos(mi_lista)
    borrar_contenidos_eliminados(mi_lista)
    contenidos_sin_guardar(mi_lista).each do |contenido|
      items.insert(mi_lista_id: mi_lista.id, id_contenido: contenido.identificador,
                   created_on: Date.today)
    end
  end

  def borrar_contenidos_eliminados(mi_lista)
    vigentes = mi_lista.contenidos.map(&:identificador)
    items.where(mi_lista_id: mi_lista.id).exclude(id_contenido: vigentes).delete
  end

  def contenidos_sin_guardar(mi_lista)
    guardados = items.where(mi_lista_id: mi_lista.id).select_map(:id_contenido)
    mi_lista.contenidos.reject { |contenido| guardados.include?(contenido.identificador) }
  end

  def cargar_contenidos(mi_lista)
    items.where(mi_lista_id: mi_lista.id).order(:id).select_map(:id_contenido).each do |id|
      mi_lista.agregar(@repositorio_contenidos.buscar_por_identificador(id))
    end
  end

  def items
    DB[:items_mi_lista]
  end
end
