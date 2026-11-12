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

  xit 'deberia enviar la notificacion de solicitud de calificacion y cambiar el estado del usuario
  a calificando' do
    conector_mock = double('ConectorTelegram')
    solicitud = SolicitudCalificacion.new(usuario, pelicula)

    expect(conector_mock).to receive(:enviar_solicitud_de_calificacion).with(usuario)
    expect(usuario).to receive(:actualizar_estado).with(:calificando)

    solicitud.enviar_notificacion(conector_mock)
    expect(usuario.estado).to eq(:calificando)
  end
end
