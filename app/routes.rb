require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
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

  on_message '/version' do |bot, message|
    respuesta = Version.current
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  end

  on_response_pattern(/¡Elegí un puntaje del 1 al 5!/) do |bot, message|
    desactivar_botones(bot, message)
    respuesta = @sistema_fiuflix.procesar_calificacion(message.message.chat.id, message.data)
    next if respuesta.nil?

    bot.api.send_message(chat_id: message.message.chat.id, text: respuesta.generar.strip)
    @sistema_fiuflix.enviar_solicitud_de_calificacion_pendiente(message.message.chat.id)
  end

  on_response_pattern(/¿De qué contenido te gustaría recibir novedades\?/) do |bot, message|
    desactivar_botones(bot, message)
    respuesta = @sistema_fiuflix.procesar_novedades(message.message.chat.id, message.data)
    bot.api.send_message(chat_id: message.message.chat.id, text: respuesta.generar.strip)
  end

  on_response_pattern(/te compartió un contenido/) do |bot, message|
    desactivar_botones(bot, message)
    respuesta = @sistema_fiuflix.procesar_decision_contenido_compartido(message.message.chat.id, message.data)
    bot.api.send_message(chat_id: message.message.chat.id, text: respuesta.generar.strip)
  end

  default do |bot, message|
    respuesta = @sistema_fiuflix.manejar_mensaje(message.chat.id, message.text, message.from.username)
    enviar_respuesta(bot, message.chat.id, respuesta) unless respuesta.nil?
  rescue NoHayProcesamientoParaEstadoError
    logger.info('No hay un procesamiento por parte del bot para el usuario en su estado actual.')
  end

  def self.enviar_respuesta(bot, chat_id, respuesta)
    return enviar_mensaje_texto(bot, chat_id, respuesta) unless respuesta.is_a?(GeneradorMensajesConOpciones)

    botones = respuesta.opciones.map do |texto, dato|
      Telegram::Bot::Types::InlineKeyboardButton.new(text: texto, callback_data: dato)
    end
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [botones])
    bot.api.send_message(chat_id: chat_id, text: respuesta.generar, reply_markup: markup)
  end

  def self.enviar_mensaje_texto(bot, chat_id, respuesta)
    bot.api.send_message(**{ chat_id: chat_id, text: respuesta.generar.strip, parse_mode: respuesta.parse_mode }.compact)
  end

  def self.desactivar_botones(bot, message)
    bot.api.edit_message_reply_markup(chat_id: message.message.chat.id, message_id: message.message.message_id, reply_markup: nil)
  rescue Telegram::Bot::Exceptions::ResponseError => e
    raise unless e.message.include?('message is not modified')
  end

  private_class_method :enviar_respuesta, :enviar_mensaje_texto, :desactivar_botones
end
