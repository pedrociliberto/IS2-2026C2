require 'spec_helper'

require "#{File.dirname(__FILE__)}/../presentacion/generador_mensajes_con_opciones"

describe 'GeneradorMensajesConOpciones' do
  it 'deberia generar la pregunta de tipo de novedades con un boton por tipo' do
    tipos = { 'novedades:peliculas' => 'películas', 'novedades:series' => 'series' }

    respuesta = GeneradorMensajesConOpciones.generar_mensaje_pregunta_tipo_novedades(tipos)

    expect(respuesta).to be_a(GeneradorMensajesConOpciones)
    expect(respuesta.generar).to eq('¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️')
    expect(respuesta.opciones).to eq([%w[Películas novedades:peliculas], %w[Series novedades:series]])
  end
end
