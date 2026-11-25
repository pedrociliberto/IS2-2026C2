require_relative './contenido_catalogo'
require_relative '../errores/errores_contenido'

class Pelicula < ContenidoCatalogo
  TIPO = 'pelicula'.freeze

  attr_reader :fecha_carga

  def self.crear_para(datos_contenido, fecha_carga, repositorio_contenidos)
    if repositorio_contenidos.buscar_por_identificador(datos_contenido.identificador)
      raise PeliculaYaRegistradaError
    end

    new(datos_contenido.identificador, datos_contenido.titulo, datos_contenido.genero,
        datos_contenido.anio, fecha_carga)
  end

  def initialize(identificador, titulo, genero, anio, fecha_carga)
    super(identificador, titulo, genero, anio)
    @fecha_carga = fecha_carga
  end

  def es_individualmente_visualizable?
    true
  end

  def pelicula?
    true
  end

  def visto_en?(ids_vistos)
    ids_vistos.include?(identificador)
  end

  private

  def calificaciones_para_reporte(repositorio_calificaciones)
    repositorio_calificaciones.buscar_por_contenido(self)
  end

  def puntajes_para_reporte(calificaciones)
    calificaciones.map(&:puntaje)
  end
end
