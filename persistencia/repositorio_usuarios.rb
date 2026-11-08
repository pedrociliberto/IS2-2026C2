require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def buscar_por_chat_id(chat_id)
    fila = dataset.where(chat_id: chat_id).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(a_hash)
    usuario = Usuario.new(a_hash[:email], a_hash[:chat_id], a_hash[:nombre], a_hash[:apellido])
    usuario.id = a_hash[:id]
    usuario
  end

  def changeset(usuario)
    {
      email: usuario.email,
      chat_id: usuario.chat_id,
      nombre: usuario.nombre,
      apellido: usuario.apellido
    }
  end
end
