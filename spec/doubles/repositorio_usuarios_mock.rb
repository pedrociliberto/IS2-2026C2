class RepositorioUsuariosMock
  def initialize
    @usuarios = []
  end

  def save(usuario)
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
end
