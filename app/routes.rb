require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/tv/series"
require "#{File.dirname(__FILE__)}/../dominio/sistema_fiuflix"
require "#{File.dirname(__FILE__)}/../conectores/proveedor_ia"
require "#{File.dirname(__FILE__)}/../conectores/conector_api"
require "#{File.dirname(__FILE__)}/../dominio/errores/errores_sistema_fiuflix"
require 'semantic_logger'

class Routes
  include Routing
  include SemanticLogger::Loggable

  class << self
    attr_accessor :sistema_fiuflix
  end

  @sistema_fiuflix = SistemaFiuFlix.new(ConectorApi.new, ProveedorIA.new)

  on_message '/start' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{message.from.first_name}")
  end

  on_message_pattern %r{/say_hi (?<name>.*)} do |bot, message, args|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{args['name']}")
  end

  on_message '/stop' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Chau, #{message.from.username}")
  end

  on_message '/time' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "La hora es, #{Time.now}")
  end

  on_message '/tv' do |bot, message|
    kb = [Tv::Series.all.map do |tv_serie|
      Telegram::Bot::Types::InlineKeyboardButton.new(text: tv_serie.name, callback_data: tv_serie.id.to_s)
    end]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(chat_id: message.chat.id, text: 'Quien se queda con el trono?', reply_markup: markup)
  end

  on_message '/busqueda_centro' do |bot, message|
    kb = [[
      Telegram::Bot::Types::KeyboardButton.new(text: 'Compartime tu ubicacion', request_location: true)
    ]]
    markup = Telegram::Bot::Types::ReplyKeyboardMarkup.new(keyboard: kb)
    bot.api.send_message(chat_id: message.chat.id, text: 'Busqueda por ubicacion', reply_markup: markup)
  end

  on_location_response do |bot, message|
    response = "Ubicacion es Lat:#{message.location.latitude} - Long:#{message.location.longitude}"
    puts response
    bot.api.send_message(chat_id: message.chat.id, text: response)
  end

  on_response_to 'Quien se queda con el trono?' do |bot, message|
    response = Tv::Series.handle_response message.data
    bot.api.send_message(chat_id: message.message.chat.id, text: response)
  end

  on_message '/version' do |bot, message|
    respuesta = Version.current
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  end

  on_message '/toapi' do |bot, message|
    require 'faraday'
    correlation_id = Thread.current[:cid]
    Faraday.get('http://localhost:3000/version', {}, { 'cid' => correlation_id })
    respuesta = Version.current
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  rescue StandardError => e
    bot.logger.error(e.message)
  end

  on_response_pattern(/¡Elegí un puntaje del 1 al 5!/) do |bot, message|
    enviado = false
    respuesta = @sistema_fiuflix.procesar_calificacion(message.message.chat.id, message.data) do |texto|
      bot.api.send_message(chat_id: message.message.chat.id, text: texto.strip)
      enviado = true
    end
    bot.api.send_message(chat_id: message.message.chat.id, text: respuesta.strip) unless enviado
    bot.api.edit_message_reply_markup(chat_id: message.message.chat.id, message_id: message.message.message_id, reply_markup: nil)
  end

  on_response_pattern(/¿De qué contenido te gustaría recibir novedades\?/) do |bot, message|
    respuesta = @sistema_fiuflix.procesar_novedades(message.message.chat.id, message.data)
    bot.api.send_message(chat_id: message.message.chat.id, text: respuesta.strip)
    bot.api.edit_message_reply_markup(chat_id: message.message.chat.id, message_id: message.message.message_id, reply_markup: nil)
  end

  default do |bot, message|
    respuesta = @sistema_fiuflix.manejar_mensaje(message.chat.id, message.text)
    enviar_respuesta(bot, message.chat.id, respuesta) unless respuesta.nil?
  rescue NoHayProcesamientoParaEstadoError
    logger.info('No hay un procesamiento por parte del bot para el usuario en su estado actual.')
  end

  def self.enviar_respuesta(bot, chat_id, respuesta)
    # esto no se si esta muy bien
    return bot.api.send_message(chat_id: chat_id, text: respuesta.strip) unless respuesta.is_a?(RespuestaConOpciones)

    botones = respuesta.opciones.map do |texto, dato|
      Telegram::Bot::Types::InlineKeyboardButton.new(text: texto, callback_data: dato)
    end
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [botones])
    bot.api.send_message(chat_id: chat_id, text: respuesta.texto, reply_markup: markup)
  end
end
