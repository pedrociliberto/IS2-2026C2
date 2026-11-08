require_relative '../../dominio/usuario'
require_relative '../../dominio/sistema'
require_relative '../doubles/repositorio_usuarios_mock'

describe 'Sistema' do
  let(:sistema) { Sistema.new(RepositorioUsuariosMock.new) }

  it 'deberia encontrar a un usuario registrado por su chat_id' do
    usuario = sistema.crear_usuario('juan@test.com', 123)

    expect(sistema.buscar_usuario(123)).to eq(usuario)
  end
end
