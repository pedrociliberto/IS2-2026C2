class EstadoRegistrando
  def procesar(usuario, mensaje, conector_api, proveedor_ia)
    procesar_mensaje_de_registro(usuario, mensaje, conector_api, proveedor_ia)
  end

  private

  def procesar_mensaje_de_registro(usuario, mensaje, conector_api, proveedor_ia)
    datos_registro = proveedor_ia.parsear_datos_registro(mensaje)
    conector_api.registrar_datos_usuario(usuario, datos_registro)
    usuario.actualizar_estado(:disponible)
    conector_api.guardar_usuario(usuario)
    GeneradorMensajes.generar_mensaje_confirmacion_registro
  end
end
