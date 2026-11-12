require_relative '../../dominio/solicitud_calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/contenido/pelicula'

describe 'SolicitudCalificacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) { Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010) }

  it 'deberia crearse con el usuario y el contenido que vio' do
    solicitud = SolicitudCalificacion.new(usuario, pelicula)

    expect(solicitud).to have_attributes(usuario:, contenido: pelicula)
  end
end
