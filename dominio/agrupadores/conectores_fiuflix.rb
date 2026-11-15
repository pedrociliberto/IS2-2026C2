class ConectoresFiuflix
  attr_reader :catalogo, :telegram

  def initialize(conector_catalogo, conector_telegram)
    @catalogo = conector_catalogo
    @telegram = conector_telegram
  end
end
