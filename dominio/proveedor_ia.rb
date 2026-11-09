require 'faraday'
require 'json'
require 'semantic_logger'
require_relative 'datos_registro'

class ProveedorIA
  include SemanticLogger::Loggable

  URL_BASE_IA = ENV['URL_BASE_IA'].freeze
  MODELO_IA = ENV['MODELO_IA'].freeze
  API_KEY_IA = ENV['API_KEY_IA'].freeze

  def initialize(url_base = URL_BASE_IA)
    @cliente = Faraday.new(url: url_base) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end

  def parsear_datos_registro(mensaje)
    logger.info('Consultando IA para parsear datos de registro...')
    # TODO: agregar manejo de errores y validaciones para US6 en la instrucción y schema

    instruccion = <<~INSTRUCCION
      Eres un extractor de datos de registro para la plataforma FiuFlix.
      Tu tarea es analizar el mensaje del usuario y extraer:
      - nombre
      - apellido
      - email
    INSTRUCCION

    schema = {
      type: 'OBJECT',
      properties: {
        nombre: { type: 'STRING' },
        apellido: { type: 'STRING' },
        email: { type: 'STRING' }
      }
    }

    resultado = consultar_modelo(mensaje, instruccion, schema)
    validar_y_construir_datos_registro(resultado)
  end

  private

  def consultar_modelo(prompt, system_instruction, schema)
    payload = {
      contents: [
        { parts: [{ text: prompt }] }
      ],
      system_instruction: {
        parts: [{ text: system_instruction }]
      },
      generationConfig: {
        response_mime_type: 'application/json',
        response_schema: schema
      }
    }

    logger.debug('Enviando solicitud a la API del modelo de IA...')
    respuesta = @cliente.post("models/#{MODELO_IA}:generateContent") do |req|
      req.headers['x-goog-api-key'] = API_KEY_IA
      req.headers['Content-Type'] = 'application/json'
      req.body = payload
    end

    procesar_respuesta_gemini(respuesta)
  end

  def procesar_respuesta_gemini(respuesta)
    unless respuesta.success?
      mensaje_error = respuesta.body.dig('error', 'message') || "HTTP #{respuesta.status}"
      logger.error("Error en la respuesta de la API de IA: #{mensaje_error}")
      raise ArgumentError, "Error de la API de IA: #{mensaje_error}"
    end

    cuerpo = respuesta.body
    texto_generado = cuerpo.dig('candidates', 0, 'content', 'parts', 0, 'text')
    raise ArgumentError, 'Respuesta vacía o bloqueada por políticas de seguridad' if texto_generado.nil?

    logger.info('Respuesta de la API de IA recibida correctamente.')
    JSON.parse(texto_generado)
  end

  def validar_y_construir_datos_registro(resultado)
    # TODO: Revisar resultados para US6

    nombre = resultado['nombre']&.strip
    apellido = resultado['apellido']&.strip
    email = resultado['email']&.strip

    DatosRegistro.new(nombre, apellido, email)
  end
end
