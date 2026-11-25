class ConectorTelegramMock
  OPCIONES_CONTENIDO_COMPARTIDO = ['Agregar', 'Ahora no'].freeze

  attr_reader :solicitudes, :opciones_de_calificacion, :contenidos_compartidos

  def initialize
    @solicitudes = Hash.new { |hash, key| hash[key] = Hash.new(0) }
    @opciones_de_calificacion = {}
    @contenidos_compartidos = Hash.new { |hash, key| hash[key] = [] }
  end

  def enviar_solicitud_de_calificacion(usuario, contenido, opciones)
    @solicitudes[usuario.email][contenido.identificador] += 1
    @opciones_de_calificacion[usuario.email] = opciones
  end

  def enviar_contenido_compartido(usuario_destino, usuario_origen, contenido)
    handle_destino = "@#{usuario_destino.chat.user_handle}"
    @contenidos_compartidos[handle_destino] << {
      titulo: contenido.titulo,
      resumen: contenido.resumen,
      compartido_por: "@#{usuario_origen.chat.user_handle}",
      email_destino: usuario_destino.email,
      opciones: OPCIONES_CONTENIDO_COMPARTIDO
    }
  end

  def contenidos_compartidos_para(user_handle)
    normalizado = user_handle.start_with?('@') ? user_handle : "@#{user_handle}"
    @contenidos_compartidos[normalizado]
  end
end
