require_relative '../../dominio/mi_lista'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'

describe 'MiLista' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) do
    Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
  end

  it 'deberia crearse vacia para un usuario' do
    mi_lista = MiLista.new(usuario)

    expect(mi_lista).to have_attributes(usuario:, contenidos: [])
  end

  it 'deberia agregar un contenido' do
    mi_lista = MiLista.new(usuario)

    mi_lista.agregar(pelicula)

    expect(mi_lista.contenidos).to eq([pelicula])
  end
end
