require_relative '../dominio/generador_mensajes'
require_relative '../dominio/usuario'

class SistemaFiuFlix
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def manejar_mensaje(chat_id, _mensaje)
    usuario = @conector_api.recuperar_usuario_con_chat_id(chat_id)
    if es_primer_mensaje?(usuario)
      @conector_api.guardar_usuario(Usuario.new(chat_id, nil))
      GeneradorMensajes.generar_mensaje_bienvenida
    end
  end

  private

  def es_primer_mensaje?(usuario)
    usuario.nil?
  end
end
