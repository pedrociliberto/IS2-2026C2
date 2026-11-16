require 'spec_helper'

require "#{File.dirname(__FILE__)}/../dominio/generador_mensajes"

describe 'GeneradorMensajes' do
  it 'deberia generar mensaje de bienvenida' do
    expect(GeneradorMensajes.generar_mensaje_bienvenida).to eq(<<~TEXT)
      ¡Bienvenido a FiuFlix! 🎬🍿
      Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
      - Correo electrónico
      - Nombre
      - Apellido
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  it 'deberia generar mensaje de confirmacion de registro' do
    expect(GeneradorMensajes.generar_mensaje_confirmacion_registro).to eq('¡Has sido registrado exitosamente! 😃')
  end

  it 'deberia generar mensaje de error de registro por email invalido' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_email_invalido).to eq('El correo electrónico ingresado es inválido 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por nombre o apellido vacio' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_nombre_apellido_vacio)
      .to eq('Tanto el nombre como el apellido deben ser cadenas de texto 😁, ' \
             '¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por nombre o apellido con numeros' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_nombre_apellido_con_numeros)
      .to eq('Ni el nombre ni el apellido pueden contener números 😔, ' \
             '¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por email ya registrado' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_email_ya_registrado)
      .to eq('El correo electrónico ingresado ya fue utilizado 😳, ' \
             '¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por datos no reconocidos' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_datos_no_reconocidos).to eq(<<~TEXT)
      ¡Para empezar a disfrutar de FiuFlix primero tenés que registrarte! 🎬🍿
      Ingresá tu correo electrónico, nombre y apellido.
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  it 'deberia generar mensaje de error inesperado' do
    expect(GeneradorMensajes.generar_mensaje_error_inesperado).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia generar mensaje de saludo' do
    expect(GeneradorMensajes.generar_mensaje_saludo('Juan')).to eq('¡Hola Juan! ¿En qué puedo ayudarte? 😃')
  end

  it 'deberia generar mensaje de confirmacion de calificacion con puntaje' do
    expect(GeneradorMensajes.generar_mensaje_confirmacion_calificacion(4))
      .to eq('Gracias por tu calificación de 4 ⭐, ¡tu opinión es muy importante para nosotros!')
  end

  it 'deberia generar mensaje de tipos de sugerencias ofrecidos' do
    expect(GeneradorMensajes.generar_mensaje_tipos_de_sugerencias).to eq(<<~TEXT)
      ¡En FiuFlix 🎬 tu entretenimiento es nuestra prioridad #1!

      Podemos ofrecerte las siguientes sugerencias personalizadas:
      🌧️ Solo quiero distender: Ideal si no querés pensar qué ver hoy, nos basamos en el clima
      😉 Hoy elige... Ideal para tu próxima cita - PRÓXIMAMENTE
      👀 Quiero salir de mi zona de confort: Ideal para descubrir nuevo contenido - PRÓXIMAMENTE
    TEXT
  end

  it 'deberia generar mensaje de sugerencia para sugerencia "Solo quiero distender"' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_solo_quiero_distender(['El Padrino', 'La Vida es Bella', 'El Pianista'])).to eq(<<~TEXT)
      ¡Genial 😁! El contenido sugerido para distender hoy es...
      1. El Padrino
      2. La Vida es Bella
      3. El Pianista

      ¡Que lo disfrutes ⚡!
    TEXT
  end

  it 'deberia generar mensaje de que no hay nada para sugerir' do
    expect(GeneradorMensajes.generar_mensaje_sin_sugerencias)
      .to eq('No tengo nada para sugerirte hoy 😢')
  end

  it 'deberia generar la pregunta de tipo de novedades con un boton por tipo' do
    tipos = { 'novedades:peliculas' => 'películas', 'novedades:series' => 'series' }

    respuesta = GeneradorMensajes.generar_mensaje_pregunta_tipo_novedades(tipos)

    expect(respuesta.texto).to eq('¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️')
    expect(respuesta.opciones).to eq([%w[Películas novedades:peliculas], %w[Series novedades:series]])
  end
end
