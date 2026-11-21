class MiLista
  attr_reader :usuario, :contenidos, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario)
    @usuario = usuario
    @contenidos = []
  end

  def agregar(contenido)
    @contenidos << contenido
  end
end
