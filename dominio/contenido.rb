class Contenido
  attr_reader :identificador, :titulo, :genero, :anio, :updated_on, :created_on
  attr_accessor :id

  def initialize(identificador, titulo, genero, anio)
    @identificador = identificador
    @titulo = titulo
    @genero = genero
    @anio = anio
  end

  def tipo
    self.class::TIPO
  end
end
