require_relative '../../dominio/datos_registro'
require_relative '../../dominio/errores/errores_ia'

class ProveedorIAMock
  CANTIDAD_DATOS_REGISTRO = 3
  SEPARACION_DATOS_REGISTRO = ' '.freeze
  MENSAJES_NO_REGISTRO = ['¿Qué películas tienen?'].freeze
  MENSAJE_TIPOS_DE_SUGERENCIAS = '¿Qué tipos de sugerencias ofrecen?'.freeze
  MENSAJE_SUGERENCIA_SOLO_QUIERO_DISTENDER = 'Quiero distenderme'.freeze
  MENSAJE_SUGERENCIA_SALIR_DE_CONFORT = 'Quiero salir de mi zona de confort'.freeze
  MENSAJES_SUGERENCIA_JUNTARSE = ['¡Hoy mis sugerencias las elige mi pareja!',
                                  'Quiero que hoy elija @juan, porque tenemos un plan.',
                                  'Sugerime lo que quiera @NoRegistrado...',
                                  'Sugerime lo que quiera @nuevo...',
                                  'Sugerime lo que quiera @sinpeliculas...'].freeze
  MENSAJE_NOVEDADES = 'Quiero ver las novedades'.freeze
  MENSAJE_AGREGAR_A_MI_LISTA_REGEX = /\AQuiero agregar (.+) a mi lista\z/

  def parsear_datos_registro(mensaje)
    raise DatosRegistroNoReconocidosError if MENSAJES_NO_REGISTRO.include?(mensaje.strip)

    mensaje.strip.split(SEPARACION_DATOS_REGISTRO, CANTIDAD_DATOS_REGISTRO).then do |email, nombre, apellido|
      DatosRegistro.new(nombre, apellido, email)
    end
  end

  def interpretar_intencion(mensaje)
    case mensaje.strip
    when MENSAJE_TIPOS_DE_SUGERENCIAS
      :procesar_mensaje_tipos_de_sugerencias
    when MENSAJE_SUGERENCIA_SOLO_QUIERO_DISTENDER
      :procesar_mensaje_sugerencia_solo_quiero_distender
    when MENSAJE_SUGERENCIA_SALIR_DE_CONFORT
      :procesar_mensaje_sugerencia_salir_de_confort
    when *MENSAJES_SUGERENCIA_JUNTARSE
      :procesar_mensaje_sugerencia_juntarse
    when MENSAJE_NOVEDADES
      :procesar_mensaje_novedades
    when MENSAJE_AGREGAR_A_MI_LISTA_REGEX
      :procesar_mensaje_agregar_a_mi_lista
    else
      :procesar_mensaje_saludo
    end
  end

  def extraer_nombre_contenido(mensaje)
    mensaje.strip[MENSAJE_AGREGAR_A_MI_LISTA_REGEX, 1]
  end
end
