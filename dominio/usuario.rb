class Usuario
  attr_reader :chat_id, :estado

  def initialize(chat_id, estado)
    @chat_id = chat_id
    @estado = estado
  end

  def actualizar_estado(nuevo_estado)
    @estado = nuevo_estado
  end
end
