class ConectorApiMock
  def initialize
    @usuarios = {}
  end

  def recuperar_usuario_con_chat_id(chat_id)
    @usuarios[chat_id]
  end

  def guardar_usuario(usuario)
    @usuarios[usuario.chat_id] = usuario
  end

  def registrar_datos_usuario(usuario, _datos_registro)
    @usuarios[usuario.chat_id] = usuario
  end
end
