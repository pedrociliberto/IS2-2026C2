require_relative 'estado'

class EstadoCalificando < Estado
  NOMBRE_ESTADO = :calificando

  def initialize
    super(NOMBRE_ESTADO)
  end

  def procesar_mensaje(usuario, _mensaje, conector_api, _proveedor_ia)
    conector_api.reenviar_solicitud_de_calificacion(usuario.chat_id)
    nil
  end
end
