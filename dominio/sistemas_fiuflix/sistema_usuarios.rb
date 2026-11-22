require_relative '../errores/errores_contenido'

class SistemaUsuarios
  def initialize(repositorio_usuarios, repositorio_chats, repositorio_mi_lista,
                 repositorio_contenidos)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_chats = repositorio_chats
    @repositorio_mi_lista = repositorio_mi_lista
    @repositorio_contenidos = repositorio_contenidos
  end

  def consultar_mi_lista_de(email)
    usuario = recuperar_usuario(email)
    lista = @repositorio_mi_lista.buscar_por_usuario(usuario)
    lista.obtener_contenidos
  end

  def agregar_a_mi_lista(email, nombre_contenido)
    usuario = recuperar_usuario(email)
    contenido = recuperar_contenido_por_nombre_case_insensitive(nombre_contenido)

    mi_lista = @repositorio_mi_lista.buscar_por_usuario(usuario)
    mi_lista.agregar(contenido)
    @repositorio_mi_lista.save(mi_lista)
    contenido
  end

  def eliminar_de_mi_lista(email, nombre_contenido)
    usuario = recuperar_usuario(email)
    mi_lista = @repositorio_mi_lista.buscar_por_usuario(usuario)
    contenido = mi_lista.eliminar(nombre_contenido)
    @repositorio_mi_lista.save(mi_lista)
    contenido
  end

  def guardar_chat(chat_id, estado, user_handle = nil)
    chat = recuperar_chat(chat_id)
    chat.actualizar_estado(estado)
    chat.actualizar_user_handle(user_handle) unless user_handle.nil?
    @repositorio_chats.save(chat)
  end

  def buscar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id)
  end

  def registrar_usuario(chat_id, nombre, apellido, email, estado)
    chat = recuperar_chat(chat_id)
    chat.actualizar_estado(estado)
    usuario = Usuario.crear_para(email, chat, nombre, apellido, @repositorio_usuarios)
    guardar_usuario(usuario)
  end

  def crear_usuario(email, chat_id, nombre, apellido, user_handle = nil)
    chat = recuperar_chat(chat_id)
    chat.actualizar_user_handle(user_handle) unless user_handle.nil?
    usuario = Usuario.crear_para(email, chat, nombre, apellido, @repositorio_usuarios)
    guardar_usuario(usuario)
    usuario
  end

  def buscar_usuario(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end

  private

  def recuperar_chat(chat_id)
    @repositorio_chats.buscar_por_chat_id(chat_id) || Chat.new(chat_id)
  end

  def recuperar_usuario(email)
    @repositorio_usuarios.buscar_por_email(email) || raise(UsuarioNoRegistradoError)
  end

  def recuperar_contenido_por_nombre_case_insensitive(nombre_contenido)
    @repositorio_contenidos.all.find do |c|
      c.se_llama_case_insensitive?(nombre_contenido)
    end || raise(ContenidoNoExisteError)
  end

  def guardar_usuario(usuario)
    @repositorio_usuarios.save(usuario)
  end
end
