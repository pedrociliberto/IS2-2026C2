require 'faraday'
require 'semantic_logger'

class ConectorCatalogo
  include SemanticLogger::Loggable

  URL_BASE = (ENV['URL_BASE_API_CATALOGO'] || 'https://www.omdbapi.com').freeze
  SIN_DATO = 'N/A'.freeze

  def initialize(api_key)
    @api_key = api_key
    @cliente = crear_cliente
  end

  def resumen_de(id_externo)
    logger.info("Obteniendo resumen de la API de catalogo para el id externo #{id_externo}")
    respuesta = @cliente.get('/', { i: id_externo, apikey: @api_key })
    unless respuesta.success?
      logger.error("La API de catalogo respondio con status #{respuesta.status}")
      return nil
    end

    resumen = respuesta.body['Plot']
    resumen unless resumen == SIN_DATO
  rescue Faraday::Error => e
    logger.error("Error al conectar con la API de catalogo: #{e.message}")
    nil
  end

  private

  def crear_cliente
    Faraday.new(url: URL_BASE) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end
end
