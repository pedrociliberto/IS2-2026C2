require_relative '../../../dominio/agrupadores/repositorios_usuario'

describe 'RepositoriosUsuario' do
  it 'deberia instanciarse con un repositorio de usuarios, uno de chats y uno de Mi Lista' do
    repositorio_usuarios = double('RepositorioUsuarios')
    repositorio_chats = double('RepositorioChats')
    repositorio_mi_lista = double('RepositorioMiLista')

    agrupador = RepositoriosUsuario.new(repositorio_usuarios, repositorio_chats,
                                        repositorio_mi_lista)

    expect(agrupador.usuarios).to eq(repositorio_usuarios)
    expect(agrupador.chats).to eq(repositorio_chats)
    expect(agrupador.mi_lista).to eq(repositorio_mi_lista)
  end
end
