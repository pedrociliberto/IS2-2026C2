require_relative '../../../dominio/agrupadores/repositorios_usuario'

describe 'RepositoriosUsuario' do
  it 'deberia instanciase con con un repositorio de usuarios y un repositorio de chats' do
    repositorio_usuarios = double('RepositorioUsuarios')
    repositorio_chats = double('RepositorioChats')

    agrupador = RepositoriosUsuario.new(repositorio_usuarios, repositorio_chats)

    expect(agrupador.usuarios).to eq(repositorio_usuarios)
    expect(agrupador.chats).to eq(repositorio_chats)
  end
end
