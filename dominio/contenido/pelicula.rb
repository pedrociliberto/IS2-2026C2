require_relative './contenido'
require_relative '../errores/errores_contenido'

class Pelicula < Contenido
  TIPO = 'pelicula'.freeze

  def self.crear_para(identificador, titulo, genero, anio, repositorio_contenidos)
    if repositorio_contenidos.buscar_por_identificador(identificador)
      raise PeliculaYaRegistradaError
    end

    new(identificador, titulo, genero, anio)
  end

  def es_individualmente_visualizable?
    true
  end
end
