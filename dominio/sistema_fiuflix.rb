require_relative '../dominio/generador_mensajes'

class SistemaFiuFlix
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def manejar_mensaje(chat_id, _mensaje)
    usuario = @conector_api.obtener_usuario_con_chat_id(chat_id)
    GeneradorMensajes.generar_mensaje_bienvenida if usuario.nil?
  end
end
