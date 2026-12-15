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
  MENSAJE_CONSULTAR_MI_LISTA = '¿Qué tengo en mi lista?'.freeze
  MENSAJE_ELIMINAR_DE_MI_LISTA_REGEX = /\AQuiero eliminar (.+) de mi lista\z/
  MENSAJE_COMPARTIR_CONTENIDO_REGEX = /\AChe, avisale a @\w+ que vea (.+)\z/

  INTENCIONES = [
    [/\A¿Qué tipos de sugerencias ofrecen\?\z/, :procesar_mensaje_tipos_de_sugerencias],
    [/\AQuiero distenderme\z/, :procesar_mensaje_sugerencia_solo_quiero_distender],
    [/\AQuiero salir de mi zona de confort\z/, :procesar_mensaje_sugerencia_salir_de_confort],
    [/\A¡Hoy mis sugerencias las elige mi pareja!\z/, :procesar_mensaje_sugerencia_juntarse],
    [/\AQuiero que hoy elija @juan, porque tenemos un plan\.\z/, :procesar_mensaje_sugerencia_juntarse],
    [/\ASugerime lo que quiera @(NoRegistrado|nuevo|sinpeliculas)\.\.\.\z/, :procesar_mensaje_sugerencia_juntarse],
    [/\AQuiero ver las novedades\z/, :procesar_mensaje_novedades],
    [MENSAJE_AGREGAR_A_MI_LISTA_REGEX, :procesar_mensaje_agregar_a_mi_lista],
    [/\A¿Qué tengo en mi lista\?\z/, :procesar_mensaje_consultar_mi_lista],
    [MENSAJE_ELIMINAR_DE_MI_LISTA_REGEX, :procesar_mensaje_eliminar_de_mi_lista],
    [/\AQuiero sacar algo de mi lista\z/, :procesar_mensaje_eliminar_de_mi_lista],
    [MENSAJE_COMPARTIR_CONTENIDO_REGEX, :procesar_mensaje_compartir_contenido],
    [/\AQuiero compartir .+ a un amigo\z/, :procesar_mensaje_compartir_contenido],
    [/\A(hola|buenas tardes|buen día|¿qué tal\?)/i, :procesar_mensaje_saludo]
  ].freeze

  def parsear_datos_registro(mensaje)
    raise DatosRegistroNoReconocidosError if MENSAJES_NO_REGISTRO.include?(mensaje.strip)

    mensaje.strip.split(SEPARACION_DATOS_REGISTRO, CANTIDAD_DATOS_REGISTRO).then do |email, nombre, apellido|
      DatosRegistro.new(nombre, apellido, email)
    end
  end

  def interpretar_intencion(mensaje)
    texto = mensaje.strip
    _, intencion = INTENCIONES.find { |patron, _| patron.match?(texto) }
    intencion || :procesar_mensaje_no_entendido
  end

  def extraer_nombre_contenido(mensaje)
    texto = mensaje.strip
    texto[MENSAJE_AGREGAR_A_MI_LISTA_REGEX, 1] || texto[MENSAJE_ELIMINAR_DE_MI_LISTA_REGEX, 1] ||
      texto[MENSAJE_COMPARTIR_CONTENIDO_REGEX, 1]
  end
end
