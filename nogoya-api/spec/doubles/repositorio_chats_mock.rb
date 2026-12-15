class RepositorioChatsMock
  def initialize
    @chats = []
  end

  def save(chat)
    if chat.id.nil?
      chat.id = @chats.size + 1
      @chats << chat
    end
    chat
  end

  def buscar_por_chat_id(chat_id)
    @chats.find { |chat| chat.chat_id == chat_id }
  end

  def buscar_por_user_handle(user_handle)
    @chats.find { |chat| chat.user_handle == user_handle }
  end
end
