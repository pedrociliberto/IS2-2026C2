require 'telegram/bot'
require "#{File.dirname(__FILE__)}/../app/routes"
require "#{File.dirname(__FILE__)}/../app/logger_configurator"

class BotClient
  def initialize(token = ENV['TELEGRAM_TOKEN'], log_level = ENV['LOG_LEVEL'] || 'error', log_url = ENV['LOG_URL'], sistema: nil)
    @token = token
    @username = ENV['TELEGRAM_USERNAME']
    @sistema_fiuflix = sistema

    LoggerConfigurator.configure(log_level, log_url, ENV['LOG_TOKEN'])
    @logger = SemanticLogger['BotClient']
  end

  def start
    @logger.info "Starting bot at version:#{Version.current}"
    @logger.info "username is #{@username}"
    @logger.info "token is #{@token}"
    run_client do |bot|
      bot.listen do |message|
        correlation_id = correlation_id_de(message)
        Thread.current[:cid] = correlation_id
        SemanticLogger.tagged(correlation_id) do
          handle_message(message, bot)
        end
      end
    rescue StandardError => e
      @logger.fatal e.message
    end
  end

  def run_once
    run_client do |bot|
      bot.fetch_updates { |message| handle_message(message, bot) }
    end
  end

  private

  def run_client(&block)
    Telegram::Bot::Client.run(@token, logger: @logger) { |bot| block.call bot }
  end

  def correlation_id_de(message)
    mensaje = message.is_a?(Telegram::Bot::Types::CallbackQuery) ? message.message : message
    message_id = mensaje.respond_to?(:message_id) ? mensaje.message_id : 'sin-id'
    "cid:#{mensaje.chat.id}-#{message_id}"
  end

  def handle_message(message, bot)
    @logger.debug "From: @#{message.from.username}, message: #{message.inspect}"

    Routes.sistema_fiuflix = @sistema_fiuflix if @sistema_fiuflix
    Routes.new.handle(bot, message)
  end
end
