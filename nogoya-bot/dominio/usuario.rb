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

  def procesar_mensaje_segun_estado(mensaje, conector_api, proveedor_ia)
    @estado.procesar_mensaje(self, mensaje, conector_api, proveedor_ia)
  end
end
