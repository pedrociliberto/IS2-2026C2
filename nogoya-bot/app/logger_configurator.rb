require 'semantic_logger'

class LoggerConfigurator
  def self.configure(log_level = ENV['LOG_LEVEL'], log_url = ENV['LOG_URL'], log_token = ENV['LOG_TOKEN'])
    return if @logger_initialized

    nivel = (log_level || 'error').to_sym
    SemanticLogger.default_level = nivel
    SemanticLogger.add_appender(io: $stdout, formatter: :color)

    if log_url && !log_url.empty?
      SemanticLogger.add_appender(
        appender: :http,
        url: log_url,
        application: 'bot',
        header: {
          'Authorization' => "Bearer #{log_token}",
          'Content-Type' => 'application/x-ndjson'
        }
      )
    end

    @logger_initialized = true
  end
end
