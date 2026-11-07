class DatosRegistro
  attr_reader :nombre, :apellido, :email

  def initialize(nombre, apellido, email)
    @nombre = nombre
    @apellido = apellido
    @email = email
  end
end
