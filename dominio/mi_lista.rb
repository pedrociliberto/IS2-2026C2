class MiLista
  attr_reader :usuario, :contenidos

  def initialize(usuario)
    @usuario = usuario
    @contenidos = []
  end

  def agregar(contenido)
    @contenidos << contenido
  end
end
