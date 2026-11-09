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

  def self.generar_mensaje_saludo(nombre)
    "¡Hola #{nombre}! ¿En qué puedo ayudarte? 😃"
  end
end
