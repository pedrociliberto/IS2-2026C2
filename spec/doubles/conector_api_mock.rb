class ConectorApiMock
  def initialize
    @usuarios = {}
    @datos_usuario = {}
  end

  def recuperar_usuario_con_chat_id(chat_id)
    @usuarios[chat_id]
  end

  def recuperar_datos_usuario(usuario)
    @datos_usuario[usuario.chat_id]
  end

  def guardar_usuario(usuario)
    @usuarios[usuario.chat_id] = usuario
  end

  def registrar_datos_usuario(usuario, datos_registro)
    @datos_usuario[usuario.chat_id] = datos_registro
  end
end
