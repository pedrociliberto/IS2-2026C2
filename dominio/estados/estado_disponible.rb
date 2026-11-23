class EstadoDisponible
  def procesar(usuario, mensaje, conector_api, proveedor_ia)
    procesar_mensaje_segun_intencion(usuario, mensaje, conector_api, proveedor_ia)
  end

  private

  def procesar_mensaje_segun_intencion(usuario, mensaje, conector_api, proveedor_ia)
    procesamiento = proveedor_ia.interpretar_intencion(mensaje)
    send(procesamiento, usuario, mensaje, conector_api, proveedor_ia)
  end

  def procesar_mensaje_tipos_de_sugerencias(_usuario, _mensaje, _conector_api, _proveedor_ia)
    GeneradorMensajes.generar_mensaje_tipos_de_sugerencias
  end
end
