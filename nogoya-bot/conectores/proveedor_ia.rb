require 'faraday'
require 'json'
require 'semantic_logger'
require_relative '../dominio/datos_registro'
require_relative '../dominio/errores/errores_ia'

class ProveedorIA
  include SemanticLogger::Loggable

  URL_BASE_IA = ENV['URL_BASE_IA'].freeze
  MODELO_IA = ENV['MODELO_IA'].freeze
  API_KEY_IA = ENV['API_KEY_IA'].freeze

  PROCESAMIENTO_TIPOS_DE_SUGERENCIAS = :procesar_mensaje_tipos_de_sugerencias
  PROCESAMIENTO_SOLO_QUIERO_DISTENDER = :procesar_mensaje_sugerencia_solo_quiero_distender
  PROCESAMIENTO_SALIR_DE_CONFORT = :procesar_mensaje_sugerencia_salir_de_confort
  PROCESAMIENTO_JUNTARSE = :procesar_mensaje_sugerencia_juntarse
  PROCESAMIENTO_NOVEDADES = :procesar_mensaje_novedades
  PROCESAMIENTO_AGREGAR_A_MI_LISTA = :procesar_mensaje_agregar_a_mi_lista
  PROCESAMIENTO_CONSULTAR_MI_LISTA = :procesar_mensaje_consultar_mi_lista
  PROCESAMIENTO_ELIMINAR_DE_MI_LISTA = :procesar_mensaje_eliminar_de_mi_lista
  PROCESAMIENTO_COMPARTIR_CONTENIDO = :procesar_mensaje_compartir_contenido
  PROCESAMIENTO_SALUDO = :procesar_mensaje_saludo
  PROCESAMIENTO_NO_ENTENDIDO = :procesar_mensaje_no_entendido
  PROCESAMIENTOS_INTENCION = [PROCESAMIENTO_TIPOS_DE_SUGERENCIAS, PROCESAMIENTO_SOLO_QUIERO_DISTENDER,
                              PROCESAMIENTO_SALIR_DE_CONFORT, PROCESAMIENTO_JUNTARSE,
                              PROCESAMIENTO_NOVEDADES, PROCESAMIENTO_AGREGAR_A_MI_LISTA,
                              PROCESAMIENTO_CONSULTAR_MI_LISTA, PROCESAMIENTO_ELIMINAR_DE_MI_LISTA,
                              PROCESAMIENTO_COMPARTIR_CONTENIDO, PROCESAMIENTO_SALUDO,
                              PROCESAMIENTO_NO_ENTENDIDO].freeze

  def initialize(url_base = URL_BASE_IA)
    @cliente = Faraday.new(url: url_base) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end

  def parsear_datos_registro(mensaje)
    logger.info('Consultando IA para parsear datos de registro...')

    resultado = consultar_modelo(mensaje, instruccion_registro, schema_registro)
    validar_y_construir_datos_registro(resultado)
  end

  def interpretar_intencion(mensaje)
    logger.info('Consultando IA para interpretar intencion del usuario...')

    resultado = consultar_modelo(mensaje, instruccion_intencion, schema_intencion)
    resultado['intencion'].to_sym
  end

  def extraer_nombre_contenido(mensaje)
    logger.info('Consultando IA para extraer el nombre del contenido...')

    resultado = consultar_modelo(mensaje, instruccion_nombre_contenido, schema_nombre_contenido)
    resultado['nombre_contenido']&.strip
  end

  private

  def instruccion_registro
    <<~INSTRUCCION
      Eres un extractor de datos de registro para la plataforma FiuFlix.
      El usuario debe enviar su nombre, apellido y email para registrarse.

      Primero decide si el mensaje es un intento de registro:
      - es_intento_de_registro = true si el usuario intenta enviar sus datos personales,
        aunque falten datos o tengan errores de formato (por ejemplo "Juan juan@").
      - es_intento_de_registro = false si el mensaje no tiene relación con enviar sus datos
        (saludos, preguntas, pedidos de películas, texto sin sentido, etc.).

      Luego extrae:
      - nombre
      - apellido
      - email

      Reglas:
      - Extrae los datos tal cual aparecen en el mensaje, sin corregirlos ni validarlos.
      - Si un dato no aparece en el mensaje, devuelve null. Nunca inventes datos.
      - Si es_intento_de_registro es false, devuelve null en nombre, apellido y email.
    INSTRUCCION
  end

  def schema_registro
    {
      type: 'OBJECT',
      properties: {
        es_intento_de_registro: { type: 'BOOLEAN' },
        nombre: { type: 'STRING', nullable: true },
        apellido: { type: 'STRING', nullable: true },
        email: { type: 'STRING', nullable: true }
      },
      required: %w[es_intento_de_registro nombre apellido email],
      propertyOrdering: %w[es_intento_de_registro nombre apellido email]
    }
  end

  def instruccion_intencion
    <<~INSTRUCCION
      Eres un clasificador de intenciones para la plataforma FiuFlix.
      Analiza el mensaje del usuario y clasifica su intención en una de las siguientes categorías:

      - "#{PROCESAMIENTO_TIPOS_DE_SUGERENCIAS}": el usuario pregunta qué tipos de sugerencias, recomendaciones o modos de recomendación ofrece el sistema (por ejemplo: "¿Qué tipos de sugerencias hay?", "¿Qué recomendaciones ofrecen?").
      - "#{PROCESAMIENTO_SOLO_QUIERO_DISTENDER}": el usuario pide una recomendación o sugerencia de contenido porque quiere distenderse, relajarse, pasar el rato, o hace referencia al clima / día feo / lluvia / quedarse en casa para ver algo (por ejemplo: "Solo quiero distenderme", "Sugerime algo para relajarme", "Hoy el clima está re feo, no voy a salir de casa. Sugeríme en base a eso", "Está lloviendo, ¿qué puedo ver?").
      - "#{PROCESAMIENTO_SALIR_DE_CONFORT}": el usuario pide una recomendación o sugerencia de contenido porque quiere salir de su zona de confort, descubrir algo nuevo, ver algo diferente o arriesgarse a ver algo que normalmente no elegiría (por ejemplo: "Quiero salir de mi zona de confort", "Sugerime algo que normalmente no vería", "Quiero ver algo diferente").
      - "#{PROCESAMIENTO_JUNTARSE}": el usuario pide una sugerencia de contenido para ver con otra persona y quiere que la elija o se base en los gustos de esa persona, la mencione o no con su usuario de Telegram (por ejemplo: "Quiero que hoy elija @juan, porque tenemos un plan", "Sugerime lo que quiera @ana", "¡Hoy mis sugerencias las elige mi pareja!").
      - "#{PROCESAMIENTO_NOVEDADES}": el usuario quiere conocer las novedades, los últimos estrenos o el contenido agregado recientemente al catálogo (por ejemplo: "¿Qué novedades hay?", "¿Qué hay de nuevo?", "Quiero ver lo último que agregaron").
      - "#{PROCESAMIENTO_AGREGAR_A_MI_LISTA}": el usuario quiere agregar o guardar una película, serie o miniserie en su lista, nombrando el contenido (por ejemplo: "Quiero agregar El Padrino a mi lista", "Agregá Breaking Bad a mi lista", "Guardame Chernobyl en mi lista").
      - "#{PROCESAMIENTO_CONSULTAR_MI_LISTA}": el usuario quiere consultar o ver los contenidos que ya agregó a su lista (por ejemplo: "Quiero ver mi lista", "Mostrame lo que agregué a mi lista", "¿Qué hay en mi lista?").
      - "#{PROCESAMIENTO_ELIMINAR_DE_MI_LISTA}": el usuario quiere eliminar, sacar o quitar una película, serie o miniserie de su lista, nombre o no el contenido (por ejemplo: "Ya vi Inception, sacala de mi lista", "Eliminá El Padrino de mi lista", "Quiero sacar algo de mi lista").
      - "#{PROCESAMIENTO_COMPARTIR_CONTENIDO}": el usuario quiere compartirle, recomendarle o avisarle a otra persona (mencionada o no con su usuario de Telegram @) que vea una película, serie o miniserie concreta (por ejemplo: "Che, avisale a @ana que vea Inception", "Compartile Breaking Bad a @juan", "Recomendale Chernobyl a @ana", "Quiero compartir Inception a un amigo").
      - "#{PROCESAMIENTO_SALUDO}": el usuario envía un saludo (por ejemplo: "Hola", "Buenas tardes", "¿Cómo estás?", "Buen día", "¿Qué tal?").
      - "#{PROCESAMIENTO_NO_ENTENDIDO}": cualquier otro mensaje que no corresponda a un saludo ni a ninguna de las intenciones anteriores (charla casual, temas ajenos a películas/series/miniseries, texto sin sentido, etc.).

      Reglas:
      - Si el usuario pregunta cuáles son las opciones disponibles sin pedir todavía una recomendación concreta, elige "#{PROCESAMIENTO_TIPOS_DE_SUGERENCIAS}".
      - Si el usuario ya está pidiendo que le recomiendes o sugieras contenido para distenderse o según el clima/día, elige "#{PROCESAMIENTO_SOLO_QUIERO_DISTENDER}".
      - Si el usuario quiere salir de su zona de confort o descubrir algo nuevo, elige "#{PROCESAMIENTO_SALIR_DE_CONFORT}".
      - Si el usuario quiere que otra persona elija lo que va a ver, o pide una sugerencia en base a los gustos de otra persona, elige "#{PROCESAMIENTO_JUNTARSE}", aunque no indique su usuario de Telegram.
      - Si el usuario nombra un contenido concreto para que lo vea otro usuario, elige "#{PROCESAMIENTO_COMPARTIR_CONTENIDO}" y no "#{PROCESAMIENTO_JUNTARSE}".
    INSTRUCCION
  end

  def schema_intencion
    {
      type: 'OBJECT',
      properties: {
        intencion: {
          type: 'STRING',
          enum: PROCESAMIENTOS_INTENCION
        }
      },
      required: %w[intencion],
      propertyOrdering: %w[intencion]
    }
  end

  def instruccion_nombre_contenido
    <<~INSTRUCCION
      Eres un extractor del nombre de un contenido para la plataforma FiuFlix.
      El usuario pide agregar una película, serie o miniserie a su lista, eliminarla de ella, o compartirla con otro usuario.

      Extrae únicamente el nombre del contenido que quiere agregar, eliminar o compartir.

      Reglas:
      - Extrae el nombre tal cual aparece en el mensaje, sin corregirlo ni cambiar mayúsculas y minúsculas.
      - No incluyas comillas ni palabras que no formen parte del nombre (por ejemplo "agregá", "sacala", "a mi lista", "de mi lista", "avisale", "que vea").
      - No incluyas menciones a usuarios de Telegram (por ejemplo "@ana").
      - Si el mensaje no nombra ningún contenido, devuelve null. Nunca inventes un nombre.
    INSTRUCCION
  end

  def schema_nombre_contenido
    {
      type: 'OBJECT',
      properties: {
        nombre_contenido: { type: 'STRING', nullable: true }
      },
      required: %w[nombre_contenido],
      propertyOrdering: %w[nombre_contenido]
    }
  end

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
  rescue Faraday::Error => e
    logger.error("Error al conectar con la API de IA: #{e.message}")
    raise IaNoDisponibleError, "Error al conectar con la API de IA: #{e.message}"
  end

  def procesar_respuesta_gemini(respuesta)
    unless respuesta.success?
      mensaje_error = respuesta.body.dig('error', 'message') || "HTTP #{respuesta.status}"
      logger.error("Error en la respuesta de la API de IA: #{mensaje_error}")
      raise IaNoDisponibleError, "Error de la API de IA: #{mensaje_error}"
    end

    cuerpo = respuesta.body
    texto_generado = cuerpo.dig('candidates', 0, 'content', 'parts', 0, 'text')
    raise RespuestaIaVaciaError, 'Respuesta vacía o bloqueada por políticas de seguridad' if texto_generado.nil?

    logger.info('Respuesta de la API de IA recibida correctamente.')
    JSON.parse(texto_generado)
  end

  def validar_y_construir_datos_registro(resultado)
    raise DatosRegistroNoReconocidosError unless resultado['es_intento_de_registro']

    nombre = resultado['nombre']&.strip
    apellido = resultado['apellido']&.strip
    email = resultado['email']&.strip

    DatosRegistro.new(nombre, apellido, email)
  end
end
