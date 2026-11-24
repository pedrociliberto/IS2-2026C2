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

  it 'deberia enviar un mensaje a Telegram con el titulo, resumen y remitente del contenido' do
    chat_origen = Chat.new(111, '@juan')
    usuario_origen = Usuario.new('juan@mail.com', chat_origen, 'Juan', 'Perez')
    chat_destino = Chat.new(222, '@ana')
    usuario_destino = Usuario.new('ana@mail.com', chat_destino, 'Ana', 'Gomez')
    contenido = instance_double('ContenidoCatalogo', titulo: 'Inception',
                                                     resumen: 'A thief who steals corporate ' \
                                                     "secrets by entering people's dreams.")

    texto_esperado = <<~TEXT
      ¡@juan te compartió un contenido 💌!

      🍿 Inception
      📝 A thief who steals corporate secrets by entering people's dreams.

      Si te interesa, podés pedirme que agregue Inception a tu lista 📋
    TEXT

    stub = stub_request(:post, 'https://api.telegram.org/bot1/sendMessage')
           .with(body: { chat_id: 222, text: texto_esperado }.to_json)
           .to_return(status: 200, body: { ok: true }.to_json)

    conector.enviar_contenido_compartido(usuario_destino, usuario_origen, contenido)

    expect(stub).to have_been_requested
  end

  it 'deberia enviar el contenido compartido sin resumen cuando el contenido no lo tiene' do
    chat_origen = Chat.new(111, '@juan')
    usuario_origen = Usuario.new('juan@mail.com', chat_origen, 'Juan', 'Perez')
    chat_destino = Chat.new(222, '@ana')
    usuario_destino = Usuario.new('ana@mail.com', chat_destino, 'Ana', 'Gomez')
    contenido = instance_double('ContenidoCatalogo', titulo: 'Inception', resumen: nil)

    texto_esperado = <<~TEXT
      ¡@juan te compartió un contenido 💌!

      🍿 Inception

      Si te interesa, podés pedirme que agregue Inception a tu lista 📋
    TEXT

    stub = stub_request(:post, 'https://api.telegram.org/bot1/sendMessage')
           .with(body: { chat_id: 222, text: texto_esperado }.to_json)
           .to_return(status: 200, body: { ok: true }.to_json)

    conector.enviar_contenido_compartido(usuario_destino, usuario_origen, contenido)

    expect(stub).to have_been_requested
  end

  it 'deberia enviar el contenido compartido con los botones de agregar o no a la lista' do
    chat_origen = Chat.new(111, '@juan')
    usuario_origen = Usuario.new('juan@mail.com', chat_origen, 'Juan', 'Perez')
    chat_destino = Chat.new(222, '@ana')
    usuario_destino = Usuario.new('ana@mail.com', chat_destino, 'Ana', 'Gomez')
    contenido = instance_double('ContenidoCatalogo', titulo: 'Inception', resumen: nil)
    teclado_esperado = {
      inline_keyboard: [[
        { text: '✅ Agregar', callback_data: 'agregar:Inception' },
        { text: '⏰ Ahora no', callback_data: 'ahora_no:Inception' }
      ]]
    }

    stub = stub_request(:post, 'https://api.telegram.org/bot1/sendMessage')
           .with(body: hash_including(reply_markup: teclado_esperado))
           .to_return(status: 200, body: { ok: true }.to_json)

    conector.enviar_contenido_compartido(usuario_destino, usuario_origen, contenido,
                                         ['Agregar', 'Ahora no'])

    expect(stub).to have_been_requested
  end
end
