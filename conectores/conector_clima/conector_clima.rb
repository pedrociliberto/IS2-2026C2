require 'faraday'
require 'semantic_logger'

class ConectorClima
  include SemanticLogger::Loggable

  URL_BASE = ENV['URL_BASE_API_CLIMA'].freeze
  LATITUD_CABA = -34.6037
  LONGITUD_CABA = -58.3816
  RUTA_PRONOSTICO = '/v1/forecast'.freeze
  SIN_PRECIPITACIONES = 0.0

  def initialize(url_base = URL_BASE,
                 latitud = LATITUD_CABA,
                 longitud = LONGITUD_CABA)
    @url_base = url_base
    @latitud = latitud
    @longitud = longitud
    @cliente = crear_cliente
  end

  def lloviendo?
    respuesta = obtener_pronostico
    unless respuesta.success?
      logger.error("La API de clima respondio con status #{respuesta.status}")
      return false
    end

    precipitaciones_actuales = respuesta.body.dig('current', 'precipitation')
    !precipitaciones_actuales.nil? && precipitaciones_actuales > SIN_PRECIPITACIONES
  rescue Faraday::Error => e
    logger.error("Error al conectar con la API de clima: #{e.message}")
    false
  end

  private

  def obtener_pronostico
    logger.info("Obteniendo pronostico de la API de clima para (#{@latitud}, #{@longitud})")
    @cliente.get(RUTA_PRONOSTICO, { latitude: @latitud, longitude: @longitud, current: 'precipitation' })
  end

  def crear_cliente
    Faraday.new(url: @url_base) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end
end
