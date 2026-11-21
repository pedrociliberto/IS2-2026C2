class RepositoriosUsuario
  attr_reader :usuarios, :chats, :mi_lista

  def initialize(repositorio_usuarios, repositorio_chats, repositorio_mi_lista)
    @usuarios = repositorio_usuarios
    @chats = repositorio_chats
    @mi_lista = repositorio_mi_lista
  end
end
