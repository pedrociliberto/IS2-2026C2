class MiLista
  attr_reader :usuario, :contenidos

  def initialize(usuario)
    @usuario = usuario
    @contenidos = []
  end
end
