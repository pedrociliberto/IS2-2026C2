class Sistema
  def initialize(repositorio_usuarios, repositorio_chats)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_chats = repositorio_chats
  end

  def guardar_chat(chat_id, estado)
    chat = @repositorio_chats.buscar_por_chat_id(chat_id) || Chat.new(chat_id)
    chat.actualizar_estado(estado)
    @repositorio_chats.save(chat)
  end

  def buscar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id)
  end

  def registrar_usuario(chat_id, nombre, apellido, email, estado)
    chat = guardar_chat(chat_id, estado)
    @repositorio_usuarios.save(Usuario.new(email, chat, nombre, apellido))
  end

  def crear_usuario(email, chat_id, nombre, apellido)
    chat = buscar_chat(chat_id) || @repositorio_chats.save(Chat.new(chat_id))
    usuario = Usuario.new(email, chat, nombre, apellido)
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
