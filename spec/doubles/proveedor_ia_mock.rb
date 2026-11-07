require_relative '../../dominio/datos_registro'

class ProveedorIaMock
  CANTIDAD_DATOS_REGISTRO = 3
  SEPARACION_DATOS_REGISTRO = ' '.freeze

  def parsear_datos_registro(mensaje)
    mensaje.strip.split(SEPARACION_DATOS_REGISTRO, CANTIDAD_DATOS_REGISTRO).then do |email, nombre, apellido|
      DatosRegistro.new(nombre, apellido, email)
    end
  end
end
