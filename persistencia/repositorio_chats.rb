require_relative './abstract_repository'

class RepositorioChats < AbstractRepository
  self.table_name = :chats
  self.model_class = 'Chat'

  def buscar_por_chat_id(chat_id)
    load_object(dataset.where(chat_id:).first)
  end

  protected

  def load_object(a_hash)
    chat = Chat.new(a_hash[:chat_id])
    chat.actualizar_estado(a_hash[:estado])
    chat.id = a_hash[:id]
    chat
  end

  def changeset(chat)
    {
      chat_id: chat.chat_id,
      estado: chat.estado
    }
  end
end
