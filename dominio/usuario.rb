class Usuario
  attr_reader :chat_id, :estado

  def initialize(chat_id, estado)
    @chat_id = chat_id
    @estado = estado
  end
end
