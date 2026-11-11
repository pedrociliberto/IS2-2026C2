require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'
require_relative '../doubles/repositorio_chats_mock'
require_relative '../doubles/repositorio_usuarios_mock'
require_relative '../doubles/repositorio_contenidos_mock'

describe 'Visualizacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) { Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010) }

  it 'deberia crearse con el usuario y el contenido que vio' do
    visualizacion = Visualizacion.new(usuario, pelicula)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
  end

  it 'deberia crearse para el mail de un usuario y el identificador de un contenido' do
    repositorio_usuarios = RepositorioUsuariosMock.new(RepositorioChatsMock.new)
    repositorio_contenidos = RepositorioContenidosMock.new
    repositorio_usuarios.save(usuario)
    repositorio_contenidos.save(pelicula)

    visualizacion = Visualizacion.crear_para('juan@mail.com', 'PELI001',
                                             repositorio_usuarios, repositorio_contenidos)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
  end
end
