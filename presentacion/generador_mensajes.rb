require_relative 'generador_mensajes_abstracto'

class GeneradorMensajes < GeneradorMensajesAbstracto
  attr_reader :parse_mode

  def self.generar_mensaje_bienvenida
    new(<<~TEXT)
      ¡Bienvenido a FiuFlix! 🎬🍿
      Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
      - Correo electrónico
      - Nombre
      - Apellido
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  def self.generar_mensaje_confirmacion_registro
    new('¡Has sido registrado exitosamente! 😃')
  end

  def self.generar_mensaje_confirmacion_calificacion(puntaje)
    new("Gracias por tu calificación de #{puntaje} ⭐, ¡tu opinión es muy importante para nosotros!")
  end

  def self.generar_mensaje_error_registro_email_invalido
    new('El correo electrónico ingresado es inválido 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  def self.generar_mensaje_error_registro_nombre_apellido_vacio
    new('Tanto el nombre como el apellido deben ser cadenas de texto 😁, ¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  def self.generar_mensaje_error_registro_nombre_apellido_con_numeros
    new('Ni el nombre ni el apellido pueden contener números 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  def self.generar_mensaje_error_registro_email_ya_registrado
    new('El correo electrónico ingresado ya fue utilizado 😳, ¡Ingresá los datos correctamente para poder finalizar el registro!')
  end

  def self.generar_mensaje_error_registro_datos_no_reconocidos
    new(<<~TEXT)
      ¡Para empezar a disfrutar de FiuFlix primero tenés que registrarte! 🎬🍿
      Ingresá tu correo electrónico, nombre y apellido.
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  def self.generar_mensaje_error_inesperado
    new('¡Ups! Algo salió mal 😓, por favor intentá nuevamente.')
  end

  def self.generar_mensaje_mucha_demanda
    new('¡Ups! Estamos con mucha demanda en este momento 😓, por favor intentá nuevamente en un ratito.')
  end

  def self.generar_mensaje_no_entendido
    new(<<~TEXT)
      ¡Ups! No te entendí 😅
      Saludame (por ejemplo, decime "¡Hola!" 👋) y te cuento todo lo que puedo hacer por vos 🎬🍿
    TEXT
  end

  def self.generar_mensaje_tipos_de_sugerencias
    new(<<~TEXT)
      ¡En FiuFlix 🎬 tu entretenimiento es nuestra prioridad #1!

      Podemos ofrecerte las siguientes sugerencias personalizadas:

      🌧️ Solo quiero distender: Ideal si no querés pensar qué ver hoy, nos basamos en el clima

      👀 Quiero salir de mi zona de confort: Ideal para descubrir nuevo contenido

      😉 Hoy elige... Ideal para tu próxima cita
    TEXT
  end

  def self.generar_mensaje_sugerencia_solo_quiero_distender(sugerencias)
    generar_mensaje_con_listado(
      '¡Genial 😁! El contenido sugerido para distender hoy es...',
      sugerencias,
      cierre: '¡Que lo disfrutes ⚡!'
    )
  end

  def self.generar_mensaje_sugerencia_salir_de_confort(sugerencias)
    generar_mensaje_con_listado(
      '¡Excelente 😎! El contenido sugerido para salir de tu zona de confort hoy es...',
      sugerencias,
      cierre: '¡Que lo disfrutes ✨!'
    )
  end

  def self.generar_mensaje_sugerencia_juntarse(user_handle, titulo)
    new(<<~TEXT)
      ¡Perfecto 🤩! Si vas a ver a @#{user_handle}, de seguro le gustará ver #{titulo}.
      ¡Que la disfrutes 🥰!
    TEXT
  end

  def self.generar_mensaje_sugerencia_juntarse_sin_peliculas_vistas(titulo)
    new(<<~TEXT)
      El usuario no ha visto ninguna película. 🤭 De todos modos, te recomendamos la última película añadida a FiuFlix:
      - #{titulo}

      ¡Que la disfrutes 🥰!
    TEXT
  end

  def self.generar_mensaje_sugerencia_juntarse_sin_otro_usuario
    new(<<~TEXT)
      No ingresaste el otro usuario. 😔
      ¡Recomendamos que revises la lista de sugerencias!
    TEXT
  end

  def self.generar_mensaje_sugerencia_juntarse_usuario_no_registrado
    new('Este usuario no se encuentra registrado. 😔')
  end

  def self.generar_mensaje_sin_sugerencias
    new('No tengo nada para sugerirte hoy 😢')
  end

  def self.generar_mensaje_novedades(nombre_tipo, novedades)
    generar_mensaje_con_listado(
      "¡Excelente decisión! 🙂 Las novedades de #{nombre_tipo} son:",
      novedades
    )
  end

  def self.generar_mensaje_sin_novedades
    new('Actualmente no tenemos novedades de este tipo de contenido. 😔')
  end

  def self.generar_mensaje_contenido_agregado_a_mi_lista(titulo)
    new("¡Buenísimo 😝! #{titulo} fue agregada a tu lista 🚀")
  end

  def self.generar_mensaje_contenido_ya_en_mi_lista(titulo)
    new("¡#{titulo} ya fue agregada a tu lista anteriormente ☝️🤓! ¡Que la disfrutes!")
  end

  def self.generar_mensaje_contenido_compartido_ahora_no(titulo)
    new("¡Está bien 👌! Si más adelante te interesa, podés buscar #{titulo} en FiuFlix y agregarla a tu lista 📋")
  end

  def self.generar_mensaje_contenido_no_disponible_para_mi_lista
    new('¡Solo podés agregar a tu lista contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
  end

  def self.generar_mensaje_contenido_eliminado_de_mi_lista(titulo)
    new("¡Listo 🗑️! #{titulo} fue eliminada de tu lista")
  end

  def self.generar_mensaje_contenido_no_esta_en_mi_lista
    new('Ese contenido no se encuentra en tu lista 🤔 ¡Revisá el nombre e intentá de nuevo!')
  end

  def self.generar_mensaje_contenido_a_eliminar_no_indicado
    new('No indicaste qué contenido querés eliminar 😅 ¡Decime el nombre y lo saco de tu lista!')
  end

  def self.generar_mensaje_mi_lista(contenidos)
    generar_mensaje_con_listado(
      '📋 Estos son los contenidos guardados en tu lista:',
      contenidos
    )
  end

  def self.generar_mensaje_mi_lista_vacia
    new('Todavía no tenés contenidos agregados a tu lista. 📭')
  end

  def self.generar_mensaje_contenido_compartido(user_handle, titulo)
    new("¡@#{user_handle} recibió tu recomendación de #{titulo} correctamente! ¡Ojalá le guste! 😋🍿")
  end

  def self.generar_mensaje_compartir_usuario_no_registrado
    new('Este usuario no se encuentra registrado. 😔')
  end

  def self.generar_mensaje_compartir_sin_otro_usuario
    new('No ingresaste el otro usuario. 😔')
  end

  def self.generar_mensaje_contenido_no_disponible_para_compartir
    new('¡Solo podés compartir contenido disponible en FiuFlix 🎥🍿! Probá con otro contenido 😁')
  end

  def self.generar_mensaje_con_listado(encabezado, items, cierre: nil)
    listado = items.each_with_index.map { |item, i| "#{i + 1}. #{item}" }.join("\n")
    partes = [encabezado, listado]
    partes << "\n#{cierre}" if cierre
    new("#{partes.join("\n")}\n")
  end
end
