require_relative 'generador_mensajes_abstracto'

class GeneradorMensajesMarkdown < GeneradorMensajesAbstracto
  PARSE_MODE = 'Markdown'.freeze

  attr_reader :texto

  def parse_mode
    PARSE_MODE
  end

  def self.generar_mensaje_saludo(nombre)
    new(<<~TEXT)
      ¡Hola #{nombre}! 😃 ¡Que bueno verte por acá! 🎬🍿

      En FiuFlix te podemos ayudar con estas cosas:

      ✨ *Sugerencias*: te recomiendo qué ver
      🆕 *Novedades*: te traigo lo último en pelis, series y miniseries
      📋 *Mi lista*: podés agregar o quitar contenido, y chusmearla por si querés elegir algo de ahí
      ⭐ *Calificar*: cada contenido que veas lo podrás puntuar, nos interesa tu opinión

      ¿Con qué querés arrancar hoy? 🚀
    TEXT
  end
end
