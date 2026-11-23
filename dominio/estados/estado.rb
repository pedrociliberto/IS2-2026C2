class Estado
  MSG_DE_ERROR_RESPONSABILIDAD_DE_SUBCLASE = 'Este método debe ser implementado por las subclases'.freeze

  def procesar_mensaje(usuario, mensaje, conector_api, proveedor_ia)
    raise NotImplementedError, MSG_DE_ERROR_RESPONSABILIDAD_DE_SUBCLASE
  end
end
