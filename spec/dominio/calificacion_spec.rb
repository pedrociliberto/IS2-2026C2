require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'

describe 'Calificacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) { Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010) }

  it 'deberia crearse con el usuario, el contenido calificado y el puntaje' do
    calificacion = Calificacion.new(usuario, pelicula, 4)

    expect(calificacion).to have_attributes(usuario:, contenido: pelicula, puntaje: 4)
  end
end
