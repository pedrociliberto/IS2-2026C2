require_relative './abstract_repository'

class RepositorioChats < AbstractRepository
  self.table_name = :chats
  self.model_class = 'Chat'

  def buscar_por_chat_id(chat_id)
    fila = dataset.where(chat_id:).first
    return nil if fila.nil?

    load_object(fila)
  end

  def buscar_por_user_handle(user_handle)
    fila = dataset.where(user_handle:).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(a_hash)
    chat = Chat.new(a_hash[:chat_id], a_hash[:user_handle])
    chat.actualizar_estado(a_hash[:estado].to_sym)
    chat.id = a_hash[:id]
    chat
  end

  def changeset(chat)
    {
      chat_id: chat.chat_id,
      estado: chat.estado.to_s,
      user_handle: chat.user_handle
    }
  end
end
