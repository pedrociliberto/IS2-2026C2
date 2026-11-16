require_relative './contenido'
require_relative '../errores/errores_contenido'
require_relative '../reportes/reporte_likes'

class Pelicula < Contenido
  TIPO = 'pelicula'.freeze

  attr_reader :fecha_carga

  # rubocop:disable Metrics/ParameterLists
  def self.crear_para(identificador, titulo, genero, anio, fecha_carga, repositorio_contenidos)
    if repositorio_contenidos.buscar_por_identificador(identificador)
      raise PeliculaYaRegistradaError
    end

    new(identificador, titulo, genero, anio, fecha_carga)
  end
  # rubocop:enable Metrics/ParameterLists

  def initialize(identificador, titulo, genero, anio, fecha_carga)
    super(identificador, titulo, genero, anio)
    @fecha_carga = fecha_carga
  end

  def es_individualmente_visualizable?
    true
  end

  def reportar_likes(repositorio_calificaciones)
    calificaciones = repositorio_calificaciones.buscar_por_contenido(self)
    ReporteLikes.crear_para_pelicula(self, calificaciones)
  end
end
