class Chat
  attr_reader :chat_id, :estado, :user_handle, :updated_on, :created_on
  attr_accessor :id

  ESTADO_INICIAL = :registrando
  PREFIJO_USER_HANDLE = '@'.freeze

  def self.normalizar_user_handle(user_handle)
    user_handle&.delete_prefix(PREFIJO_USER_HANDLE)
  end

  def initialize(chat_id, user_handle = nil)
    @chat_id = chat_id
    @estado = ESTADO_INICIAL
    @user_handle = self.class.normalizar_user_handle(user_handle)
  end

  def actualizar_estado(nuevo_estado)
    @estado = nuevo_estado
  end

  def actualizar_user_handle(nuevo_user_handle)
    @user_handle = self.class.normalizar_user_handle(nuevo_user_handle)
  end
end
