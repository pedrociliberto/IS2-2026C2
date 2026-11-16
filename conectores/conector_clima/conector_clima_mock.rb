class ConectorClimaMock
  def initialize
    @lloviendo = false
  end

  def configurar_lluvia(lloviendo)
    @lloviendo = lloviendo
  end

  def lloviendo?
    @lloviendo
  end
end
