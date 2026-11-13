require_relative '../../dominio/solicitud_calificacion'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'
require_relative '../../dominio/contenido/pelicula'
require_relative '../doubles/conector_telegram_mock'

describe 'SolicitudCalificacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) { Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010) }

  it 'deberia crearse con el usuario y el contenido que vio' do
    solicitud = SolicitudCalificacion.new(usuario, pelicula)

    expect(solicitud).to have_attributes(usuario:, contenido: pelicula)
  end

  it 'deberia enviar la notificacion de solicitud de calificacion y cambiar el estado del usuario
  a calificando' do
    conector_mock = ConectorTelegramMock.new
    solicitud = SolicitudCalificacion.new(usuario, pelicula)

    solicitud.enviar_notificacion(conector_mock)
    expect(usuario.estado).to eq(:calificando)
  end

  it 'deberia enviar las opciones de calificacion del 1 al 5 al notificar' do
    conector = double('conector')
    solicitud = SolicitudCalificacion.new(usuario, pelicula)

    expect(conector).to receive(:enviar_solicitud_de_calificacion)
      .with(usuario, pelicula, [1, 2, 3, 4, 5])

    solicitud.enviar_notificacion(conector)
  end
end
