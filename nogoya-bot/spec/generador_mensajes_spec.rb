require 'spec_helper'

require "#{File.dirname(__FILE__)}/../presentacion/generador_mensajes"

describe 'GeneradorMensajes' do
  it 'deberia generar mensajes sin opciones ni parse_mode' do
    mensaje = GeneradorMensajes.generar_mensaje_confirmacion_registro

    expect(mensaje).to have_attributes(opciones: [], parse_mode: nil)
  end

  it 'deberia generar mensaje de bienvenida' do
    expect(GeneradorMensajes.generar_mensaje_bienvenida.generar).to eq(<<~TEXT)
      ¡Bienvenido a FiuFlix! 🎬🍿
      Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
      - Correo electrónico
      - Nombre
      - Apellido
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  it 'deberia generar mensaje de confirmacion de registro' do
    expect(GeneradorMensajes.generar_mensaje_confirmacion_registro.generar).to eq('¡Has sido registrado exitosamente! 😃')
  end

  it 'deberia generar mensaje de error de registro por email invalido' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_email_invalido.generar)
      .to eq('El correo electrónico ingresado es inválido 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por nombre o apellido vacio' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_nombre_apellido_vacio.generar)
      .to eq('Tanto el nombre como el apellido deben ser cadenas de texto 😁, ' \
             '¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por nombre o apellido con numeros' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_nombre_apellido_con_numeros.generar)
      .to eq('Ni el nombre ni el apellido pueden contener números 😔, ' \
             '¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por email ya registrado' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_email_ya_registrado.generar)
      .to eq('El correo electrónico ingresado ya fue utilizado 😳, ' \
             '¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  it 'deberia generar mensaje de error de registro por datos no reconocidos' do
    expect(GeneradorMensajes.generar_mensaje_error_registro_datos_no_reconocidos.generar).to eq(<<~TEXT)
      ¡Para empezar a disfrutar de FiuFlix primero tenés que registrarte! 🎬🍿
      Ingresá tu correo electrónico, nombre y apellido.
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  it 'deberia generar mensaje de error inesperado' do
    expect(GeneradorMensajes.generar_mensaje_error_inesperado.generar).to eq('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  it 'deberia generar mensaje de mucha demanda' do
    expect(GeneradorMensajes.generar_mensaje_mucha_demanda.generar)
      .to eq('¡Ups! Estamos con mucha demanda en este momento 😓, por favor intentá nuevamente en un ratito.')
  end

  it 'deberia generar mensaje de confirmacion de calificacion con puntaje' do
    expect(GeneradorMensajes.generar_mensaje_confirmacion_calificacion(4).generar)
      .to eq('Gracias por tu calificación de 4 ⭐, ¡tu opinión es muy importante para nosotros!')
  end

  it 'deberia generar mensaje de tipos de sugerencias ofrecidos' do
    expect(GeneradorMensajes.generar_mensaje_tipos_de_sugerencias.generar).to eq(<<~TEXT)
      ¡En FiuFlix 🎬 tu entretenimiento es nuestra prioridad #1!

      Podemos ofrecerte las siguientes sugerencias personalizadas:

      🌧️ Solo quiero distender: Ideal si no querés pensar qué ver hoy, nos basamos en el clima

      👀 Quiero salir de mi zona de confort: Ideal para descubrir nuevo contenido

      😉 Hoy elige... Ideal para tu próxima cita
    TEXT
  end

  it 'deberia generar mensaje de sugerencia para sugerencia "Solo quiero distender"' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_solo_quiero_distender(['El Padrino', 'La Vida es Bella', 'El Pianista']).generar).to eq(<<~TEXT)
      ¡Genial 😁! El contenido sugerido para distender hoy es...
      1. El Padrino
      2. La Vida es Bella
      3. El Pianista

      ¡Que lo disfrutes ⚡!
    TEXT
  end

  it 'deberia generar mensaje de que no hay nada para sugerir' do
    expect(GeneradorMensajes.generar_mensaje_sin_sugerencias.generar)
      .to eq('No tengo nada para sugerirte hoy 😢')
  end

  it 'deberia generar mensaje de novedades' do
    expect(GeneradorMensajes.generar_mensaje_novedades('películas', %w[Inception Interstellar]).generar).to eq(<<~TEXT)
      ¡Excelente decisión! 🙂 Las novedades de películas son:
      1. Inception
      2. Interstellar
    TEXT
  end

  it 'deberia generar mensaje de sin novedades' do
    expect(GeneradorMensajes.generar_mensaje_sin_novedades.generar)
      .to eq('Actualmente no tenemos novedades de este tipo de contenido. 😔')
  end

  it 'deberia generar mensaje de sugerencia para sugerencia "Salir de mi zona de confort"' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_salir_de_confort(['La Naranja Mecánica', 'El Club de la Pelea', 'Memento']).generar).to eq(<<~TEXT)
      ¡Excelente 😎! El contenido sugerido para salir de tu zona de confort hoy es...
      1. La Naranja Mecánica
      2. El Club de la Pelea
      3. Memento

      ¡Que lo disfrutes ✨!
    TEXT
  end

  it 'deberia generar mensaje de sugerencia para juntarse con otro usuario' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_juntarse('juan', 'Harry Potter').generar).to eq(<<~TEXT)
      ¡Perfecto 🤩! Si vas a ver a @juan, de seguro le gustará ver Harry Potter.
      ¡Que la disfrutes 🥰!
    TEXT
  end

  it 'deberia generar mensaje de sugerencia para juntarse cuando el otro usuario no vio ninguna pelicula' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_peliculas_vistas('El Señor de los Anillos').generar).to eq(<<~TEXT)
      El usuario no ha visto ninguna película. 🤭 De todos modos, te recomendamos la última película añadida a FiuFlix:
      - El Señor de los Anillos

      ¡Que la disfrutes 🥰!
    TEXT
  end

  it 'deberia generar mensaje de sugerencia para juntarse sin otro usuario ingresado' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_juntarse_sin_otro_usuario.generar).to eq(<<~TEXT)
      No ingresaste el otro usuario. 😔
      ¡Recomendamos que revises la lista de sugerencias!
    TEXT
  end

  it 'deberia generar mensaje de sugerencia para juntarse con un usuario no registrado' do
    expect(GeneradorMensajes.generar_mensaje_sugerencia_juntarse_usuario_no_registrado.generar)
      .to eq('Este usuario no se encuentra registrado. 😔')
  end

  it 'deberia generar mensaje de contenido agregado a Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_contenido_agregado_a_mi_lista('El Padrino').generar)
      .to eq('¡Buenísimo 😝! El Padrino fue agregada a tu lista 🚀')
  end

  it 'deberia generar mensaje de contenido que ya estaba en Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_contenido_ya_en_mi_lista('El Padrino').generar)
      .to eq('¡El Padrino ya fue agregada a tu lista anteriormente ☝️🤓! ¡Que la disfrutes!')
  end

  it 'deberia generar mensaje de contenido no disponible para Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_contenido_no_disponible_para_mi_lista.generar)
      .to eq('¡Solo podés agregar a tu lista contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
  end

  it 'deberia generar mensaje con los contenidos de Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_mi_lista(['Inception', 'Breaking Bad', 'Chernobyl']).generar).to eq(<<~TEXT)
      📋 Estos son los contenidos guardados en tu lista:
      1. Inception
      2. Breaking Bad
      3. Chernobyl
    TEXT
  end

  it 'deberia generar mensaje cuando Mi Lista esta vacia' do
    expect(GeneradorMensajes.generar_mensaje_mi_lista_vacia.generar)
      .to eq('Todavía no tenés contenidos agregados a tu lista. 📭')
  end

  it 'deberia generar mensaje de contenido eliminado de Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_contenido_eliminado_de_mi_lista('Inception').generar)
      .to eq('¡Listo 🗑️! Inception fue eliminada de tu lista')
  end

  it 'deberia generar mensaje de contenido que no se encuentra en Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_contenido_no_esta_en_mi_lista.generar)
      .to eq('Ese contenido no se encuentra en tu lista 🤔 ¡Revisá el nombre e intentá de nuevo!')
  end

  it 'deberia generar mensaje cuando no se indica el contenido a eliminar de Mi Lista' do
    expect(GeneradorMensajes.generar_mensaje_contenido_a_eliminar_no_indicado.generar)
      .to eq('No indicaste qué contenido querés eliminar 😅 ¡Decime el nombre y lo saco de tu lista!')
  end

  it 'deberia generar mensaje cuando no entiende el mensaje del usuario' do
    expect(GeneradorMensajes.generar_mensaje_no_entendido.generar).to eq(<<~TEXT)
      ¡Ups! No te entendí 😅
      Saludame (por ejemplo, decime "¡Hola!" 👋) y te cuento todo lo que puedo hacer por vos 🎬🍿
    TEXT
  end

  it 'deberia generar mensaje cuando no agrega a Mi Lista un contenido compartido' do
    expect(GeneradorMensajes.generar_mensaje_contenido_compartido_ahora_no('Inception').generar)
      .to eq('¡Está bien 👌! Si más adelante te interesa, podés buscar Inception en FiuFlix y agregarla a tu lista 📋')
  end

  it 'deberia generar mensaje de confirmacion de contenido compartido' do
    expect(GeneradorMensajes.generar_mensaje_contenido_compartido('messi', 'Inception').generar)
      .to eq('¡@messi recibió tu recomendación de Inception correctamente! ¡Ojalá le guste! 😋🍿')
  end

  it 'deberia generar mensaje de error al compartir cuando el usuario destino no esta registrado' do
    expect(GeneradorMensajes.generar_mensaje_compartir_usuario_no_registrado.generar)
      .to eq('Este usuario no se encuentra registrado. 😔')
  end

  it 'deberia generar mensaje de error al compartir cuando no se ingresa el otro usuario' do
    expect(GeneradorMensajes.generar_mensaje_compartir_sin_otro_usuario.generar)
      .to eq('No ingresaste el otro usuario. 😔')
  end

  it 'deberia generar mensaje de error al compartir un contenido no disponible en FiuFlix' do
    expect(GeneradorMensajes.generar_mensaje_contenido_no_disponible_para_compartir.generar)
      .to eq('¡Solo podés compartir contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
  end
end
