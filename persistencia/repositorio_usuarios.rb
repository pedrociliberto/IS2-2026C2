require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def buscar_por_chat_id(chat_id)
    load_object dataset.where(chat_id: chat_id).first
  end

  protected

  def load_object(a_hash)
    Usuario.new(a_hash[:email], a_hash[:chat_id], a_hash[:id])
  end

  def changeset(usuario)
    {
      email: usuario.email,
      chat_id: usuario.chat_id
    }
  end
end
