class UsuarioSinChatError < StandardError
  def initialize
    super('Un usuario no puede existir sin un chat')
  end
end

class MailFormatoInvalidoError < StandardError
  def initialize
    super('Formato de correo electrónico inválido')
  end
end
