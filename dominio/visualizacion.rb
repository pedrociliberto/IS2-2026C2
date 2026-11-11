class Visualizacion
  attr_reader :usuario, :contenido, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario, contenido)
    @usuario = usuario
    @contenido = contenido
  end
end
