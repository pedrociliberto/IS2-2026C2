class LoteContenidos
  attr_reader :total_esperado

  def initialize(total_esperado)
    @total_esperado = total_esperado
    @datos = []
  end

  def agregar(datos)
    @datos << datos
  end

  def each(&)
    @datos.each(&)
  end
end
