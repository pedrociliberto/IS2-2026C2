require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/chat'
require_relative '../../dominio/contenido/pelicula'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'

describe 'Calificacion' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) do
    Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
  end

  it 'deberia crearse con el usuario, el contenido calificado y el puntaje' do
    calificacion = Calificacion.new(usuario, pelicula, 4)

    expect(calificacion).to have_attributes(usuario:, contenido: pelicula, puntaje: 4)
  end

  it 'deberia rechazar un puntaje fuera del rango del 1 al 5' do
    [0, 6].each do |puntaje|
      expect do
        Calificacion.new(usuario, pelicula, puntaje)
      end.to raise_error(PuntajeInvalidoError, 'La calificación debe ser un puntaje del 1 al 5')
    end
  end

  it 'deberia rechazar un puntaje que no es un número entero' do
    expect do
      Calificacion.new(usuario, pelicula, 4.5)
    end.to raise_error(PuntajeInvalidoError, 'La calificación debe ser un puntaje del 1 al 5')
  end

  it 'deberia rechazar calificar una serie completa' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    expect do
      Calificacion.new(usuario, serie, 5)
    end.to raise_error(NoCalificableError, 'Se debe calificar una película o episodio')
  end

  it 'deberia rechazar calificar una miniserie completa' do
    miniserie = Miniserie.new('MINI001', 'Chernobyl', 'Drama', 2019)
    expect do
      Calificacion.new(usuario, miniserie, 5)
    end.to raise_error(NoCalificableError, 'Se debe calificar una película o episodio')
  end
end
