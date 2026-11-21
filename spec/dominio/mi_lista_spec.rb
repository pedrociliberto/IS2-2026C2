require_relative '../../dominio/mi_lista'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'

describe 'MiLista' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }

  it 'deberia crearse vacia para un usuario' do
    mi_lista = MiLista.new(usuario)

    expect(mi_lista).to have_attributes(usuario:, contenidos: [])
  end
end
