require 'faraday'
require 'semantic_logger'

class ConectorTelegram
  include SemanticLogger::Loggable

  URL_BASE_API_TELEGRAM = ENV['URL_BASE_API_TELEGRAM']
  TELEGRAM_BOT_TOKEN = ENV['TELEGRAM_BOT_TOKEN']

  def initialize(token = TELEGRAM_BOT_TOKEN, url_base = URL_BASE_API_TELEGRAM)
    @token = token
    @cliente = crear_cliente(url_base)
  end

  def enviar_solicitud_de_calificacion(usuario, contenido, opciones)
    texto = generar_mensaje_solicitud_de_calificacion(contenido.titulo)
    teclado = {
      inline_keyboard: [
        opciones.map do |puntaje|
          {
            text: "#{puntaje} ⭐",
            callback_data: "calificar:#{contenido.identificador}:#{puntaje}"
          }
        end
      ]
    }

    enviar_mensaje(usuario, texto, teclado)
  end

  BOTONES_CONTENIDO_COMPARTIDO = {
    'Agregar' => { texto: '✅ Agregar', accion: 'agregar' },
    'Ahora no' => { texto: '⏰ Ahora no', accion: 'ahora_no' }
  }.freeze

  def enviar_contenido_compartido(usuario_destino, usuario_origen, contenido, opciones = [])
    texto = generar_mensaje_contenido_compartido(usuario_origen, contenido)
    enviar_mensaje(usuario_destino, texto, teclado_contenido_compartido(contenido, opciones))
  end

  private

  def crear_cliente(url_base)
    Faraday.new(url: url_base) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end

  def enviar_mensaje(usuario, texto, reply_markup = nil)
    payload = {
      chat_id: usuario.chat.chat_id,
      text: texto
    }
    payload[:reply_markup] = reply_markup if reply_markup

    logger.info("Enviando mensaje de Telegram al chat_id #{usuario.chat.chat_id}")
    respuesta = @cliente.post("/bot#{@token}/sendMessage", payload)
    unless respuesta.success?
      logger.error("La API de Telegram respondio con status #{respuesta.status}")
    end
    respuesta
  rescue Faraday::Error => e
    logger.error("Error al conectar con la API de Telegram: #{e.message}")
    nil
  end

  def generar_mensaje_solicitud_de_calificacion(titulo)
    <<~TEXT
      ¿Qué te pareció #{titulo} 🎬?
      Nos gustaría conocer tu opinión para poder ofrecerte una mejor experiencia 😊

      ¡Elegí un puntaje del 1 al 5!
    TEXT
  end

  def generar_mensaje_contenido_compartido(usuario_origen, contenido)
    <<~TEXT
      ¡@#{usuario_origen.chat.user_handle} te compartió un contenido 💌!

      🍿 #{contenido.titulo}#{linea_resumen(contenido)}

      Si te interesa, podés pedirme que agregue #{contenido.titulo} a tu lista 📋
    TEXT
  end

  def teclado_contenido_compartido(contenido, opciones)
    return nil if opciones.empty?

    botones = opciones.map do |opcion|
      boton = BOTONES_CONTENIDO_COMPARTIDO.fetch(opcion)
      { text: boton[:texto], callback_data: "#{boton[:accion]}:#{contenido.titulo}" }
    end
    { inline_keyboard: [botones] }
  end

  def linea_resumen(contenido)
    return '' if contenido.resumen.nil?

    "\n📝 #{contenido.resumen}"
  end
end
