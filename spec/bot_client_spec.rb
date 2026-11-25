require 'spec_helper'
require 'web_mock'
# Uncomment to use VCR
# require 'vcr_helper'

require "#{File.dirname(__FILE__)}/../app/bot_client"
require "#{File.dirname(__FILE__)}/../dominio/sistema_fiuflix"
require "#{File.dirname(__FILE__)}/doubles/conector_api_mock"
require "#{File.dirname(__FILE__)}/doubles/proveedor_ia_mock"

def when_i_send_text(token, message_text)
  body = { "ok": true, "result": [{ "update_id": 693_981_718,
                                    "message": { "message_id": 11,
                                                 "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                                                 "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                                                 "date": 1_557_782_998, "text": message_text,
                                                 "entities": [{ "offset": 0, "length": 6, "type": 'bot_command' }] } }] }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def when_i_send_keyboard_updates(token, message_text, inline_selection)
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": { "id": '608740940475689651', "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                          "message": {
                            "message_id": 626,
                            "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                            "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                            "date": 1_595_282_006,
                            "text": message_text,
                            "reply_markup": {
                              "inline_keyboard": [
                                [{ "text": 'Jon Snow', "callback_data": '1' }],
                                [{ "text": 'Daenerys Targaryen', "callback_data": '2' }],
                                [{ "text": 'Ned Stark', "callback_data": '3' }]
                              ]
                            }
                          },
                          "chat_instance": '2671782303129352872',
                          "data": inline_selection }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def then_i_get_text(token, message_text, parse_mode: nil)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  expected_body = { 'chat_id' => '141733544', 'text' => message_text }
  expected_body['parse_mode'] = parse_mode if parse_mode

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: expected_body)
    .to_return(status: 200, body: body.to_json, headers: {})
end

def then_i_get_keyboard_message(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544',
              'reply_markup' => '{"inline_keyboard":[[{"text":"Jon Snow","callback_data":"1"},{"text":"Daenerys Targaryen","callback_data":"2"},{"text":"Ned Stark","callback_data":"3"}]]}',
              'text' => 'Quien se queda con el trono?' }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def when_i_send_text_from_chat(token, message_text, chat_id)
  body = {
    "ok": true,
    "result": [{
      "update_id": 693_981_719,
      "message": {
        "message_id": 15,
        "from": { "id": chat_id, "is_bot": false, "first_name": 'Otro', "last_name": 'Usuario' },
        "chat": { "id": chat_id, "first_name": 'Otro', "last_name": 'Usuario', "type": 'private' },
        "date": 1_557_782_998,
        "text": message_text
      }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => '3' })
end

def then_i_get_text_for_chat(token, message_text, chat_id)
  body = {
    "ok": true,
    "result": {
      "message_id": 16,
      "date": 1_557_782_999,
      "chat": { "id": chat_id, "type": 'private' },
      "text": message_text
    }
  }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: { 'chat_id' => chat_id.to_s, 'text' => message_text })
    .to_return(status: 200, body: body.to_json, headers: {})
end

def procesar_mensaje_de_registro(token)
  when_i_send_text(token, 'Hola, buenas tardes')
  then_i_get_text(token, "¡Bienvenido a FiuFlix! 🎬🍿\nPara continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:\n- Correo electrónico\n- Nombre\n- Apellido\nEjemplo: \"usuario@ejemplo.com Nombre Apellido\"")

  app = BotClient.new(token)
  app.run_once
end

describe 'BotClient' do
  let(:conector_api) { ConectorApiMock.new }
  let(:proveedor_ia) { ProveedorIAMock.new }

  before(:each) do
    Routes.sistema_fiuflix = SistemaFiuFlix.new(conector_api, proveedor_ia)
  end

  it 'should get a /version message and respond with current version' do
    token = 'fake_token'

    when_i_send_text(token, '/version')
    then_i_get_text(token, Version.current)

    app = BotClient.new(token)

    app.run_once
  end

  it 'deberia obtener mensaje de saludo y responder con mensaje de registro' do
    token = 'fake_token'
    procesar_mensaje_de_registro(token)
  end

  it 'deberia guardar al usuario con el user handle de su mensaje de telegram' do
    token = 'fake_token'
    procesar_mensaje_de_registro(token)

    expect(conector_api.recuperar_usuario_con_chat_id(141_733_544).user_handle).to eq('egutter')
  end

  it 'deberia obtener datos de registro validos y responder con mensaje de confirmacion' do
    token = 'fake_token'

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, 'juanperez@gmail.com Juan Pérez')
    then_i_get_text(token, '¡Has sido registrado exitosamente! 😃')

    app = BotClient.new(token)

    app.run_once
  end

  it 'deberia responder con error cuando el email tiene formato inválido' do
    token = 'fake_token'

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, 'correo_invalido Juan Pérez')
    then_i_get_text(token, 'El correo electrónico ingresado es inválido 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!')

    app = BotClient.new(token)
    app.run_once
  end

  it 'deberia responder con error cuando el nombre o apellido no se ingresan' do
    token = 'fake_token'

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, 'juanperez@gmail.com  Perez')
    then_i_get_text(token, 'Tanto el nombre como el apellido deben ser cadenas de texto 😁, ¡Ingresá los datos correctamente para poder finalizar el registro!')

    app = BotClient.new(token)
    app.run_once
  end

  it 'deberia responder con error cuando el nombre o apellido contiene números' do
    token = 'fake_token'

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, 'juanperez@gmail.com Juan1 Pérez')
    then_i_get_text(token, 'Ni el nombre ni el apellido pueden contener números 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!')

    app = BotClient.new(token)
    app.run_once
  end

  it 'deberia pedir que repita los datos cuando el mensaje no es de registro' do
    token = 'fake_token'

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, '¿Qué películas tienen?')
    then_i_get_text(token, "¡Para empezar a disfrutar de FiuFlix primero tenés que registrarte! 🎬🍿\nIngresá tu correo electrónico, nombre y apellido.\nEjemplo: \"usuario@ejemplo.com Nombre Apellido\"")

    app = BotClient.new(token)
    app.run_once
  end

  it 'deberia permitir registrarse luego de un mensaje que no es de registro' do
    token = 'fake_token'

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, '¿Qué películas tienen?')
    then_i_get_text(token, GeneradorMensajes.generar_mensaje_error_registro_datos_no_reconocidos.generar.strip)
    BotClient.new(token).run_once

    when_i_send_text(token, 'juanperez@gmail.com Juan Pérez')
    then_i_get_text(token, '¡Has sido registrado exitosamente! 😃')
    BotClient.new(token).run_once
  end

  it 'deberia responder con un mensaje generico cuando la api devuelve un error inesperado durante el registro' do
    token = 'fake_token'
    conector_api = ConectorApiMock.new
    allow(conector_api).to receive(:registrar_datos_usuario).and_raise(ErrorInesperadoApiError)
    Routes.sistema_fiuflix = SistemaFiuFlix.new(conector_api, ProveedorIAMock.new)

    procesar_mensaje_de_registro(token)
    when_i_send_text(token, 'juanperez@gmail.com Juan Pérez')
    then_i_get_text(token, '¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')

    BotClient.new(token).run_once
  end

  def primer_usuario_puede_registrarse(token)
    procesar_mensaje_de_registro(token)
    when_i_send_text(token, 'juanperez@gmail.com Juan Perez')
    then_i_get_text(token, '¡Has sido registrado exitosamente! 😃')
    BotClient.new(token).run_once
  end

  def segundo_usuario_no_puede_registrarse(token, segundo_chat_id)
    when_i_send_text_from_chat(token, 'Hola', segundo_chat_id)
    then_i_get_text_for_chat(token, GeneradorMensajes.generar_mensaje_bienvenida.generar.strip, segundo_chat_id)
    BotClient.new(token).run_once

    when_i_send_text_from_chat(token, 'juanperez@gmail.com Pedro Gomez', segundo_chat_id)
    mensaje_esperado = 'El correo electrónico ingresado ya fue utilizado 😳, ' \
                       '¡Ingresá los datos correctamente para poder finalizar el registro!'
    then_i_get_text_for_chat(token, mensaje_esperado, segundo_chat_id)
    BotClient.new(token).run_once
  end

  it 'deberia responder con error cuando el email ya esta registrado' do
    token = 'fake_token'
    segundo_chat_id = 999_999_999
    primer_usuario_puede_registrarse(token)
    segundo_usuario_no_puede_registrarse(token, segundo_chat_id)
  end

  it 'deberia procesar la calificacion al presionar un boton de puntaje' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    texto_solicitud = "¿Qué te pareció Inception 🎬?\nNos gustaría conocer tu opinión para poder ofrecerte una mejor experiencia 😊\n\n¡Elegí un puntaje del 1 al 5!"
    when_i_send_keyboard_updates(token, texto_solicitud, 'calificar:PELI001:4')
    then_i_get_text(token, GeneradorMensajes.generar_mensaje_confirmacion_calificacion(4).generar.strip)
    stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
      .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once
  end

  it 'deberia responder los tipos de sugerencias ofrecidos si un usuario disponible lo solicita' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡En FiuFlix 🎬 tu entretenimiento es nuestra prioridad #1!

      Podemos ofrecerte las siguientes sugerencias personalizadas:

      🌧️ Solo quiero distender: Ideal si no querés pensar qué ver hoy, nos basamos en el clima

      👀 Quiero salir de mi zona de confort: Ideal para descubrir nuevo contenido

      😉 Hoy elige... Ideal para tu próxima cita
    TEXT

    when_i_send_text(token, '¿Qué tipos de sugerencias ofrecen?')
    then_i_get_text(token, respuesta_esperada)

    BotClient.new(token).run_once
  end

  it 'deberia responder con contenio sugerido por sugerencia solo quiero distender' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Genial 😁! El contenido sugerido para distender hoy es...
      1. El Padrino
      2. La Vida es Bella
      3. El Pianista

      ¡Que lo disfrutes ⚡!
    TEXT

    when_i_send_text(token, 'Quiero distenderme')
    then_i_get_text(token, respuesta_esperada)

    BotClient.new(token).run_once
  end

  it 'deberia preguntar el tipo de contenido con botones cuando un usuario disponible pide novedades' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    when_i_send_text(token, 'Quiero ver las novedades')
    respuesta_telegram = { ok: true, result: { message_id: 12, date: 1_557_782_999, chat: { id: 141_733_544, type: 'private' } } }
    stub = stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
           .with(body: { 'chat_id' => '141733544',
                         'text' => '¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️',
                         'reply_markup' => { inline_keyboard: [[
                           { text: 'Películas', callback_data: 'novedades:peliculas' },
                           { text: 'Series', callback_data: 'novedades:series' },
                           { text: 'Miniseries', callback_data: 'novedades:miniseries' }
                         ]] }.to_json })
           .to_return(status: 200, body: respuesta_telegram.to_json)

    BotClient.new(token).run_once

    expect(stub).to have_been_requested
  end

  it 'deberia responder las novedades de peliculas al presionar el boton peliculas' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Excelente decisión! 🙂 Las novedades de películas son:
      1. Inception
      2. Interstellar
    TEXT
    texto_pregunta = '¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️'
    when_i_send_keyboard_updates(token, texto_pregunta, 'novedades:peliculas')
    then_i_get_text(token, respuesta_esperada)
    stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
      .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once
  end

  it 'deberia responder las novedades de series al presionar el boton series' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Excelente decisión! 🙂 Las novedades de series son:
      1. Episodio 1: Verdades - Temporada 2 - Dark
      2. Episodio 14: Ozymandias - Temporada 5 - Breaking Bad
    TEXT
    texto_pregunta = '¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️'
    when_i_send_keyboard_updates(token, texto_pregunta, 'novedades:series')
    then_i_get_text(token, respuesta_esperada)
    stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
      .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once
  end

  it 'deberia responder las novedades de miniseries al presionar el boton miniseries' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Excelente decisión! 🙂 Las novedades de miniseries son:
      1. Episodio 1: 1:23:45 - Chernobyl
    TEXT
    texto_pregunta = '¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️'
    when_i_send_keyboard_updates(token, texto_pregunta, 'novedades:miniseries')
    then_i_get_text(token, respuesta_esperada)
    stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
      .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once
  end

  it 'deberia avisar que no hay novedades al presionar un boton sin contenido de ese tipo' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)
    allow(conector_api).to receive(:obtener_novedades_para).and_raise(SinNovedadesError)

    texto_pregunta = '¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️'
    when_i_send_keyboard_updates(token, texto_pregunta, 'novedades:peliculas')
    then_i_get_text(token, 'Actualmente no tenemos novedades de este tipo de contenido. 😔')
    stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
      .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once
  end

  it 'no deberia responder nada si el usuario está en estado calificando' do
    token = 'fake_token'

    conector_api.guardar_usuario(Usuario.new(141_733_544, EstadoCalificando.new))
    when_i_send_text(token, 'Hola, buenas tardes')

    expect(WebMock).not_to have_requested(:post, "https://api.telegram.org/bot#{token}/sendMessage")

    app = BotClient.new(token)
    app.run_once
  end

  it 'deberia responder "Hola, [nombre]" al mensaje /start' do
    token = 'fake_token'

    when_i_send_text(token, '/start')
    then_i_get_text(token, 'Hola, Emilio')

    app = BotClient.new(token)

    app.run_once
  end

  it 'deberia responder con contenio sugerido por sugerencia salir de zona de confort' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Excelente 😎! El contenido sugerido para salir de tu zona de confort hoy es...
      1. El Padrino
      2. La Vida es Bella
      3. El Pianista

      ¡Que lo disfrutes ✨!
    TEXT

    when_i_send_text(token, 'Quiero salir de mi zona de confort')
    then_i_get_text(token, respuesta_esperada)

    BotClient.new(token).run_once
  end

  it 'deberia responder con la sugerencia para juntarse con el usuario indicado' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Perfecto 🤩! Si vas a ver a @juan, de seguro le gustará ver Harry Potter.
      ¡Que la disfrutes 🥰!
    TEXT

    when_i_send_text(token, 'Quiero que hoy elija @juan, porque tenemos un plan.')
    then_i_get_text(token, respuesta_esperada)

    BotClient.new(token).run_once
  end

  it 'deberia responder que el contenido fue agregado a Mi Lista' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    when_i_send_text(token, 'Quiero agregar El Padrino a mi lista')
    then_i_get_text(token, '¡Buenísimo 😝! El Padrino fue agregada a tu lista 🚀')

    BotClient.new(token).run_once
  end

  it 'deberia pedir que se registre cuando un usuario no registrado consulta Mi Lista' do
    token = 'fake_token'

    when_i_send_text(token, '¿Qué tengo en mi lista?')
    then_i_get_text(token, GeneradorMensajes.generar_mensaje_bienvenida.generar.strip)

    BotClient.new(token).run_once
  end

  it 'deberia avisar cuando el usuario consulta Mi Lista y esta vacia' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    when_i_send_text(token, '¿Qué tengo en mi lista?')
    then_i_get_text(token, 'Todavía no tenés contenidos agregados a tu lista. 📭')

    BotClient.new(token).run_once
  end

  def agregar_contenido_a_mi_lista(token, titulo)
    when_i_send_text(token, "Quiero agregar #{titulo} a mi lista")
    then_i_get_text(token, "¡Buenísimo 😝! #{titulo} fue agregada a tu lista 🚀")
    BotClient.new(token).run_once
  end

  it 'deberia responder con los contenidos guardados al consultar Mi Lista' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)
    agregar_contenido_a_mi_lista(token, 'El Padrino')
    agregar_contenido_a_mi_lista(token, 'Inception')

    respuesta_esperada = <<~TEXT.strip
      📋 Estos son los contenidos guardados en tu lista:
      1. El Padrino
      2. Inception
    TEXT

    when_i_send_text(token, '¿Qué tengo en mi lista?')
    then_i_get_text(token, respuesta_esperada)
    BotClient.new(token).run_once
  end

  it 'deberia responder que el contenido fue eliminado de Mi Lista' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)
    agregar_contenido_a_mi_lista(token, 'Inception')

    when_i_send_text(token, 'Quiero eliminar Inception de mi lista')
    then_i_get_text(token, '¡Listo 🗑️! Inception fue eliminada de tu lista')
    BotClient.new(token).run_once
  end

  it 'deberia responder que el contenido no se encuentra en Mi Lista al querer eliminarlo' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    when_i_send_text(token, 'Quiero eliminar El Padrino de mi lista')
    then_i_get_text(token, 'Ese contenido no se encuentra en tu lista 🤔 ¡Revisá el nombre e intentá de nuevo!')
    BotClient.new(token).run_once
  end

  it 'deberia responder con el saludo y la lista de acciones cuando un usuario registrado saluda' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Hola Juan! 😃 ¡Que bueno verte por acá! 🎬🍿

      En FiuFlix te podemos ayudar con estas cosas:

      ✨ *Sugerencias*: te recomiendo qué ver
      🆕 *Novedades*: te traigo lo último en pelis, series y miniseries
      📋 *Mi lista*: podés agregar o quitar contenido, y chusmearla por si querés elegir algo de ahí
      ⭐ *Calificar*: cada contenido que veas lo podrás puntuar, nos interesa tu opinión

      ¿Con qué querés arrancar hoy? 🚀
    TEXT

    when_i_send_text(token, 'Buenas tardes, ¿cómo estás?')
    then_i_get_text(token, respuesta_esperada, parse_mode: 'Markdown')
    BotClient.new(token).run_once
  end

  it 'deberia responder que no entendio cuando un usuario registrado envia un mensaje desconocido' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    respuesta_esperada = <<~TEXT.strip
      ¡Ups! No te entendí 😅
      Saludame (por ejemplo, decime "¡Hola!" 👋) y te cuento todo lo que puedo hacer por vos 🎬🍿
    TEXT

    when_i_send_text(token, 'Me compré unas zapatillas nuevas')
    then_i_get_text(token, respuesta_esperada)
    BotClient.new(token).run_once
  end

  it 'deberia agregar a Mi Lista el contenido compartido y deshabilitar los botones al elegir agregar' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    texto_compartido = "¡@juan te compartió un contenido 💌!\n\n🍿 Inception\n\n" \
                       'Si te interesa, podés pedirme que agregue Inception a tu lista 📋'
    when_i_send_keyboard_updates(token, texto_compartido, 'agregar:Inception')
    then_i_get_text(token, '¡Buenísimo 😝! Inception fue agregada a tu lista 🚀')
    desactivar_botones = stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
                         .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once

    expect(desactivar_botones).to have_been_requested
  end

  it 'no deberia agregar a Mi Lista el contenido compartido y deberia deshabilitar los botones al elegir ahora no' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    texto_compartido = "¡@juan te compartió un contenido 💌!\n\n🍿 Inception\n\n" \
                       'Si te interesa, podés pedirme que agregue Inception a tu lista 📋'
    when_i_send_keyboard_updates(token, texto_compartido, 'ahora_no:Inception')
    then_i_get_text(token, '¡Está bien 👌! Si más adelante te interesa, podés buscar Inception en FiuFlix ' \
                           'y agregarla a tu lista 📋')
    desactivar_botones = stub_request(:post, "https://api.telegram.org/bot#{token}/editMessageReplyMarkup")
                         .to_return(status: 200, body: { ok: true, result: true }.to_json, headers: {})

    BotClient.new(token).run_once

    expect(desactivar_botones).to have_been_requested
  end

  it 'deberia confirmar al usuario que el contenido fue compartido' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)
    conector_api.guardar_usuario(Usuario.new(2, EstadoDisponible.new, 'ana'))

    when_i_send_text(token, 'Che, avisale a @ana que vea Inception')
    then_i_get_text(token, '¡@ana recibió tu recomendación de Inception correctamente! ¡Ojalá le guste! 😋🍿')
    BotClient.new(token).run_once
  end

  it 'deberia informar que falta el otro usuario al compartir sin indicarlo' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    when_i_send_text(token, 'Quiero compartir Inception a un amigo')
    then_i_get_text(token, 'No ingresaste el otro usuario. 😔')
    BotClient.new(token).run_once
  end

  it 'deberia informar que el usuario destino no esta registrado al compartir' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)

    when_i_send_text(token, 'Che, avisale a @NoRegistrado que vea Inception')
    then_i_get_text(token, 'Este usuario no se encuentra registrado. 😔')
    BotClient.new(token).run_once
  end

  it 'deberia informar que solo se puede compartir contenido disponible al compartir uno inexistente' do
    token = 'fake_token'
    primer_usuario_puede_registrarse(token)
    conector_api.guardar_usuario(Usuario.new(2, EstadoDisponible.new, 'ana'))

    when_i_send_text(token, 'Che, avisale a @ana que vea Contenido no existente')
    then_i_get_text(token, '¡Solo podés compartir contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
    BotClient.new(token).run_once
  end
end
