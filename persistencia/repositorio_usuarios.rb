require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def initialize(repositorio_chats)
    super()
    @repositorio_chats = repositorio_chats
    @repositorio_mi_lista = RepositorioMiLista.new(self,
                                                   RepositorioContenidos.new)
  end

  def save(usuario)
    @repositorio_chats.save(usuario.chat)
    super
  end

  def destroy(usuario)
    @repositorio_mi_lista.borrar_por_usuario(usuario)
    super
  end

  def delete_all
    @repositorio_mi_lista.delete_all
    super
  end

  def buscar_por_chat_id(chat_id)
    fila = dataset.where(chat_id: chat_id).first
    return nil if fila.nil?

    load_object(fila)
  end

  def buscar_por_email(email)
    fila = dataset.where(email: email).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(a_hash)
    chat = @repositorio_chats.buscar_por_chat_id(a_hash[:chat_id])
    usuario = Usuario.new(a_hash[:email], chat, a_hash[:nombre], a_hash[:apellido])
    usuario.id = a_hash[:id]
    usuario
  end

  def changeset(usuario)
    {
      email: usuario.email,
      chat_id: usuario.chat.chat_id,
      nombre: usuario.nombre,
      apellido: usuario.apellido
    }
  end
end
