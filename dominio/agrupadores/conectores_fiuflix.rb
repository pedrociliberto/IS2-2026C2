class ConectoresFiuflix
  attr_reader :catalogo, :telegram, :clima

  def initialize(conector_catalogo, conector_telegram, conector_clima = nil)
    @catalogo = conector_catalogo
    @telegram = conector_telegram
    @clima = conector_clima
  end
end
