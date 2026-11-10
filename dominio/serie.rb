class Serie
  TIPO = 'serie'.freeze

  attr_reader :identificador, :titulo, :genero, :anio, :episodios, :updated_on, :created_on
  attr_accessor :id

  def initialize(identificador, titulo, genero, anio)
    @identificador = identificador
    @titulo = titulo
    @genero = genero
    @anio = anio
    @episodios = []
  end

  def tipo
    TIPO
  end

  def agregar_episodio(episodio)
    @episodios << episodio
  end
end
