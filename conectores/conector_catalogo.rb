require 'faraday'

class ConectorCatalogo
  URL_BASE = (ENV['URL_BASE_API_CATALOGO'] || 'https://www.omdbapi.com').freeze
  SIN_DATO = 'N/A'.freeze

  def initialize(api_key)
    @api_key = api_key
    @cliente = crear_cliente
  end

  def resumen_de(id_externo)
    respuesta = @cliente.get('/', { i: id_externo, apikey: @api_key })
    resumen = respuesta.body['Plot']
    resumen unless resumen == SIN_DATO
  rescue Faraday::Error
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
