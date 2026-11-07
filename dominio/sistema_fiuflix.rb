require_relative '../dominio/generador_mensajes'
require_relative '../dominio/usuario'

class SistemaFiuFlix
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def manejar_mensaje(chat_id, mensaje)
    usuario = @conector_api.recuperar_usuario_con_chat_id(chat_id)
    if es_primer_mensaje?(usuario)
      @conector_api.guardar_usuario(Usuario.new(chat_id, :registrando))
      return GeneradorMensajes.generar_mensaje_bienvenida
    end

    procesar_mensaje_de(usuario, mensaje)
  end

  private

  def es_primer_mensaje?(usuario)
    usuario.nil?
  end

  def procesar_mensaje_de(usuario, mensaje)
    procesamientos_por_estado = {
      registrando: method(:procesar_mensaje_de_registro)
      # TODO: Agregar más estados y sus correspondientes métodos de procesamiento
    }

    procesamientos_por_estado[usuario.estado].call(usuario, mensaje)
  end

  def procesar_mensaje_de_registro(_usuario, _mensaje)
    GeneradorMensajes.generar_mensaje_confirmacion_registro
  end
end
