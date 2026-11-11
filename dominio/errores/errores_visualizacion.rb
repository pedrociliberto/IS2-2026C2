class UsuarioNoRegistradoError < StandardError
  def initialize
    super('El usuario no está registrado')
  end
end
