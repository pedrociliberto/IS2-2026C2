class RepositorioUsuariosMock
  def initialize(repositorio_chats)
    @repositorio_chats = repositorio_chats
    @usuarios = []
  end

  def save(usuario)
    @repositorio_chats.save(usuario.chat)
    if usuario.id.nil?
      usuario.id = @usuarios.size + 1
      @usuarios << usuario
    end
    usuario
  end

  def all
    @usuarios
  end

  def buscar_por_chat_id(chat_id)
    @usuarios.find { |usuario| usuario.chat.chat_id == chat_id }
  end

  def buscar_por_email(email)
    @usuarios.find { |usuario| usuario.email == email }
  end
end
