require_relative 'respuesta_con_opciones'

class GeneradorMensajes
  def self.generar_mensaje_bienvenida
    <<~TEXT
      ¡Bienvenido a FiuFlix! 🎬🍿
      Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
      - Correo electrónico
      - Nombre
      - Apellido
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  def self.generar_mensaje_confirmacion_registro
    '¡Has sido registrado exitosamente! 😃'
  end

  def self.generar_mensaje_confirmacion_calificacion(puntaje)
    "Gracias por tu calificación de #{puntaje} ⭐, ¡tu opinión es muy importante para nosotros!"
  end

  def self.generar_mensaje_error_registro_email_invalido
    'El correo electrónico ingresado es inválido 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!'
  end

  def self.generar_mensaje_error_registro_nombre_apellido_vacio
    'Tanto el nombre como el apellido deben ser cadenas de texto 😁, ¡Ingresá los datos correctamente para poder finalizar el registro!'
  end

  def self.generar_mensaje_error_registro_nombre_apellido_con_numeros
    'Ni el nombre ni el apellido pueden contener números 😔, ¡Ingresá los datos correctamente para poder finalizar el registro!'
  end

  def self.generar_mensaje_error_registro_email_ya_registrado
    'El correo electrónico ingresado ya fue utilizado 😳, ¡Ingresá los datos correctamente para poder finalizar el registro!'
  end

  def self.generar_mensaje_error_registro_datos_no_reconocidos
    <<~TEXT
      ¡Para empezar a disfrutar de FiuFlix primero tenés que registrarte! 🎬🍿
      Ingresá tu correo electrónico, nombre y apellido.
      Ejemplo: "usuario@ejemplo.com Nombre Apellido"
    TEXT
  end

  def self.generar_mensaje_error_inesperado
    '¡Ups! Algo salió mal 😓, por favor intentá nuevamente.'
  end

  def self.generar_mensaje_saludo(nombre)
    "¡Hola #{nombre}! ¿En qué puedo ayudarte? 😃"
  end

  def self.generar_mensaje_tipos_de_sugerencias
    <<~TEXT
      ¡En FiuFlix 🎬 tu entretenimiento es nuestra prioridad #1!

      Podemos ofrecerte las siguientes sugerencias personalizadas:
      🌧️ Solo quiero distender: Ideal si no querés pensar qué ver hoy, nos basamos en el clima
      😉 Hoy elige... Ideal para tu próxima cita - PRÓXIMAMENTE
      👀 Quiero salir de mi zona de confort: Ideal para descubrir nuevo contenido - PRÓXIMAMENTE
    TEXT
  end

  def self.generar_mensaje_sugerencia_solo_quiero_distender(sugerencias)
    listado = sugerencias.each_with_index.map { |titulo, i| "#{i + 1}. #{titulo}" }.join("\n")
    <<~TEXT
      ¡Genial 😁! El contenido sugerido para distender hoy es...
      #{listado}

      ¡Que lo disfrutes ⚡!
    TEXT
  end

  def self.generar_mensaje_sin_sugerencias
    'No tengo nada para sugerirte hoy 😢'
  end

  def self.generar_mensaje_pregunta_tipo_novedades(tipos)
    opciones = tipos.map { |callback, nombre| [nombre.capitalize, callback] }
    RespuestaConOpciones.new('¡Excelente! 😁 ¿De qué contenido te gustaría recibir novedades? 📽️', opciones)
  end

  def self.generar_mensaje_novedades(nombre_tipo, novedades)
    listado = novedades.each_with_index.map { |novedad, i| "#{i + 1}. #{novedad}" }.join("\n")
    <<~TEXT
      ¡Excelente decisión! 🙂 Las novedades de #{nombre_tipo} son:
      #{listado}
    TEXT
  end

  def self.generar_mensaje_sin_novedades
    'Actualmente no tenemos novedades de este tipo de contenido. 😔'
  end
end
