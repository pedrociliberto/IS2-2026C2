class Episodio
  attr_reader :identificador, :numero, :nombre, :temporada
  attr_accessor :id

  def initialize(identificador, numero, nombre, temporada)
    @identificador = identificador
    @numero = numero
    @nombre = nombre
    @temporada = temporada
  end
end
