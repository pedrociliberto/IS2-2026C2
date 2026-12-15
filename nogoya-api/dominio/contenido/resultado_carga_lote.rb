class ResultadoCargaLote
  attr_reader :procesados, :total_esperado, :errores

  def initialize(procesados, total_esperado, errores)
    @procesados = procesados
    @total_esperado = total_esperado
    @errores = errores
  end

  def completo?
    @errores.empty? && @procesados == @total_esperado
  end
end
