require_relative '../../errores/errores_contenido'

class Episodio
  attr_reader :identificador, :numero, :nombre, :temporada
  attr_accessor :id

  def self.crear_para(identificador, numero, nombre, temporada, repositorio_contenidos)
    en_uso = repositorio_contenidos.identificador_en_uso?(identificador)
    raise EpisodioYaRegistradoError if en_uso

    new(identificador, numero, nombre, temporada)
  end

  def initialize(identificador, numero, nombre, temporada = nil)
    @identificador = identificador
    @numero = numero
    @nombre = nombre
    @temporada = temporada
  end
end
