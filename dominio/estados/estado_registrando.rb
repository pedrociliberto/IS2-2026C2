class EstadoRegistrando
  METODOS_ERROR = {
    EmailInvalidoError => :generar_mensaje_error_registro_email_invalido,
    NombreApellidoVacioError => :generar_mensaje_error_registro_nombre_apellido_vacio,
    NombreApellidoConNumerosError => :generar_mensaje_error_registro_nombre_apellido_con_numeros,
    EmailYaRegistradoError => :generar_mensaje_error_registro_email_ya_registrado,
    DatosRegistroNoReconocidosError => :generar_mensaje_error_registro_datos_no_reconocidos
  }.freeze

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
  rescue StandardError => e
    metodo_error = METODOS_ERROR.fetch(e.class, :generar_mensaje_error_inesperado)
    GeneradorMensajes.send(metodo_error)
  end
end
