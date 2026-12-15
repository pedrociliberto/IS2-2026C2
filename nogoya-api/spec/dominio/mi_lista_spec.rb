require_relative '../../dominio/mi_lista'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/errores/errores_mi_lista'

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

  it 'deberia fallar al agregar un contenido que ya tiene' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)
    misma_pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                  Date.new(2020, 1, 1))

    expect do
      mi_lista.agregar(misma_pelicula)
    end.to raise_error(ContenidoYaEnMiListaError, 'El contenido ya se encuentra en tu lista')
  end

  it 'deberia informar el contenido que ya tiene al fallar' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)

    expect do
      mi_lista.agregar(pelicula)
    end.to raise_error(an_instance_of(ContenidoYaEnMiListaError)
                         .and(having_attributes(contenido: pelicula)))
  end

  it 'deberia retornar una lista vacia cuando no tiene contenidos agregados' do
    mi_lista = MiLista.new(usuario)

    expect(mi_lista.obtener_contenidos).to be_empty
  end

  it 'deberia retornar el contenido que posee en su lista' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)

    expect(mi_lista.obtener_contenidos).to eq([pelicula])
  end

  it 'deberia eliminar un contenido que tiene por su nombre' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)

    mi_lista.eliminar('Inception')

    expect(mi_lista.obtener_contenidos).to be_empty
  end

  it 'deberia devolver el contenido eliminado' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)

    expect(mi_lista.eliminar('Inception')).to eq(pelicula)
  end

  it 'deberia eliminar un contenido sin distinguir mayusculas y minusculas' do
    mi_lista = MiLista.new(usuario)
    mi_lista.agregar(pelicula)

    mi_lista.eliminar('iNcEpTiOn')

    expect(mi_lista.obtener_contenidos).to be_empty
  end

  it 'deberia fallar al eliminar un contenido que no tiene' do
    mi_lista = MiLista.new(usuario)

    expect do
      mi_lista.eliminar('Inception')
    end.to raise_error(ContenidoNoEstaEnMiListaError, 'El contenido no se encuentra en tu lista')
  end
end
