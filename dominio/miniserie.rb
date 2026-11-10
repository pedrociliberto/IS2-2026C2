class Miniserie
  TIPO = 'miniserie'.freeze

  attr_reader :identificador, :titulo, :genero, :anio

  def initialize(identificador, titulo, genero, anio)
    @identificador = identificador
    @titulo = titulo
    @genero = genero
    @anio = anio
  end

  def tipo
    TIPO
  end
end
