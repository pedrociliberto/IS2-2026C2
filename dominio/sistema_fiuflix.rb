class SistemaFiuFlix
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def manejar_mensaje(chat_id, _mensaje)
    usuario = @conector_api.obtener_usuario_con_chat_id(chat_id)
    if usuario.nil?
      <<~TEXT
        ¡Bienvenido a FiuFlix! 🎬🍿
        Para continuar, tenés que registrarte en la plataforma. Ingresá los siguientes datos:
        - Correo electrónico
        - Nombre
        - Apellido
        Ejemplo: "usuario@ejemplo.com Nombre Apellido"
      TEXT
    end
  end
end
