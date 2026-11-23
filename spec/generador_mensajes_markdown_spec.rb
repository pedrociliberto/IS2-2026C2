require 'spec_helper'

require "#{File.dirname(__FILE__)}/../presentacion/generador_mensajes_markdown"

describe 'GeneradorMensajesMarkdown' do
  it 'deberia generar mensaje de saludo con la lista de acciones y parse_mode Markdown' do
    mensaje = GeneradorMensajesMarkdown.generar_mensaje_saludo('Juan')

    expect(mensaje.parse_mode).to eq('Markdown')
    expect(mensaje.generar).to eq(<<~TEXT)
      ¡Hola Juan! 😃 ¡Que bueno verte por acá! 🎬🍿

      En FiuFlix te podemos ayudar con estas cosas:

      ✨ *Sugerencias*: te recomiendo qué ver
      🆕 *Novedades*: te traigo lo último en pelis, series y miniseries
      📋 *Mi lista*: podés agregar o quitar contenido, y chusmearla por si querés elegir algo de ahí
      ⭐ *Calificar*: cada contenido que veas lo podrás puntuar, nos interesa tu opinión

      ¿Con qué querés arrancar hoy? 🚀
    TEXT
  end
end
