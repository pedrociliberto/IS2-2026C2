class ConectoresFiuflix
  attr_reader :catalogo, :telegram, :clima, :fecha

  def initialize(conector_catalogo, conector_telegram, conector_clima, proveedor_fecha)
    @catalogo = conector_catalogo
    @telegram = conector_telegram
    @clima = conector_clima
    @fecha = proveedor_fecha
  end
end
