require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../doubles/repositorio_chats_mock'
require_relative '../doubles/repositorio_usuarios_mock'
require_relative '../doubles/repositorio_contenidos_mock'

describe 'Visualizacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) do
    Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
  end

  it 'deberia crearse con el usuario y el contenido que vio' do
    visualizacion = Visualizacion.new(usuario, pelicula)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
  end

  it 'deberia rechazar crearse para un usuario que no existe' do
    expect do
      Visualizacion.new(nil, pelicula)
    end.to raise_error(UsuarioNoRegistradoError, 'El usuario no está registrado')
  end

  it 'deberia rechazar crearse para un contenido que no existe' do
    expect do
      Visualizacion.new(usuario, nil)
    end.to raise_error(ContenidoNoExisteError, 'El contenido no existe')
  end

  it 'deberia rechazar crearse con series/miniseries' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    expect do
      Visualizacion.new(usuario, serie)
    end.to raise_error(DebeSerEpisodioError,
                       'Se debe notificar un capítulo, no una serie o miniserie completa')
  end
end
