require_relative '../errores/errores_api'
require_relative '../errores/errores_ia'
require_relative 'estado'
require_relative 'estado_disponible'

class EstadoRegistrando < Estado
  METODOS_ERROR = {
    EmailInvalidoError => :generar_mensaje_error_registro_email_invalido,
    NombreApellidoVacioError => :generar_mensaje_error_registro_nombre_apellido_vacio,
    NombreApellidoConNumerosError => :generar_mensaje_error_registro_nombre_apellido_con_numeros,
    EmailYaRegistradoError => :generar_mensaje_error_registro_email_ya_registrado,
    DatosRegistroNoReconocidosError => :generar_mensaje_error_registro_datos_no_reconocidos,
    RespuestaIaVaciaError => :generar_mensaje_error_inesperado
  }.freeze

  NOMBRE_ESTADO = :registrando

  def initialize
    super(NOMBRE_ESTADO)
  end

  def procesar_mensaje(usuario, mensaje, conector_api, proveedor_ia)
    datos_registro = proveedor_ia.parsear_datos_registro(mensaje)
    conector_api.registrar_datos_usuario(usuario, datos_registro)
    usuario.actualizar_estado(EstadoDisponible.new)
    conector_api.guardar_usuario(usuario)
    GeneradorMensajes.generar_mensaje_confirmacion_registro
  rescue *METODOS_ERROR.keys => e
    GeneradorMensajes.send(METODOS_ERROR.fetch(e.class))
  end
end
