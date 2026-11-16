require 'webmock/rspec'
require_relative '../../conectores/conector_telegram'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'

describe 'ConectorTelegram' do
  let(:conector) { ConectorTelegram.new(1, 'https://api.telegram.org') }

  it 'deberia solicitar la calificacion del contenido al usuario y enviar el mensaje con el teclado\
      de calificacion' do
    usuario = Usuario.new('juan@ejemplo.com', Chat.new(123), 'Juan', 'Perez')
    contenido = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    opciones = [1, 2, 3]

    stub_request(:post, 'https://api.telegram.org/bot1/sendMessage')
      .with(body: {
        chat_id: usuario.chat.chat_id,
        text: conector.send(:generar_mensaje_solicitud_de_calificacion, contenido.titulo),
        reply_markup: {
          inline_keyboard: [
            opciones.map do |puntaje|
              {
                text: "#{puntaje} ⭐",
                callback_data: "calificar:#{contenido.identificador}:#{puntaje}"
              }
            end
          ]
        }
      }.to_json)

    conector.enviar_solicitud_de_calificacion(usuario, contenido, opciones)
    expect(a_request(:post, 'https://api.telegram.org/bot1/sendMessage')).to have_been_made.once
  end
end
