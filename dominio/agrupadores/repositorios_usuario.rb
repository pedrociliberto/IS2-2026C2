class RepositoriosUsuario
  attr_reader :usuarios, :chats

  def initialize(repositorio_usuarios, repositorio_chats)
    @usuarios = repositorio_usuarios
    @chats = repositorio_chats
  end
end
