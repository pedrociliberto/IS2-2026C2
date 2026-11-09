class Chat
  attr_reader :chat_id, :estado, :updated_on, :created_on
  attr_accessor :id

  ESTADO_INICIAL = :registrando

  def initialize(chat_id)
    @chat_id = chat_id
    @estado = ESTADO_INICIAL
  end

  def actualizar_estado(nuevo_estado)
    @estado = nuevo_estado
  end
end
