require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'

describe 'Visualizacion' do
  it 'deberia crearse con el usuario y el contenido que vio' do
    usuario = Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez')
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010)

    visualizacion = Visualizacion.new(usuario, pelicula)

    expect(visualizacion).to have_attributes(usuario:, contenido: pelicula)
  end
end
