class Sistema
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def crear_usuario(email, chat_id)
    usuario = Usuario.new(email, chat_id)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def buscar_usuario(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end
end
