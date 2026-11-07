require 'faraday'
require 'json'
require_relative 'datos_registro'

class ProveedorIA
  URL_BASE_GEMINI = 'https://generativelanguage.googleapis.com/v1beta'.freeze
  MODELO_POR_DEFECTO = ENV['MODELO'].freeze
  API_KEY = ENV['GEMINI_API_KEY'].freeze

  def initialize(url_base = URL_BASE_GEMINI)
    @cliente = Faraday.new(url: url_base) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end

  def parsear_datos_registro(_mensaje)
    # TODO: agregar manejo de errores y validaciones para US6 en la instrucción y schema

    _instruccion = <<~INSTRUCCION
      Eres un extractor de datos de registro para la plataforma FiuFlix.
      Tu tarea es analizar el mensaje del usuario y extraer:
      - nombre
      - apellido
      - email
    INSTRUCCION

    _schema = {
      type: 'OBJECT',
      properties: {
        nombre: { type: 'STRING' },
        apellido: { type: 'STRING' },
        email: { type: 'STRING' }
      }
    }

    # resultado = consultar_modelo(mensaje, instruccion, schema)
    # validar_y_construir_datos_registro(resultado)
  end
end
