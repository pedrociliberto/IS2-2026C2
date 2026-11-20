class Usuario
  attr_reader :chat_id, :estado, :user_handle

  def initialize(chat_id, estado, user_handle = nil)
    @chat_id = chat_id
    @estado = estado
    @user_handle = user_handle
  end

  def actualizar_estado(nuevo_estado)
    @estado = nuevo_estado
  end
end
