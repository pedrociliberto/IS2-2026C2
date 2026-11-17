require 'date'
require_relative '../../dominio/novedades_peliculas'
require_relative '../../dominio/contenido/pelicula'

describe 'NovedadesPeliculas' do
  it 'deberia obtener la pelicula cargada mas recientemente' do
    interstellar = Pelicula.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014,
                                Date.new(2026, 11, 8))
    inception = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                             Date.new(2026, 11, 10))

    novedades = NovedadesPeliculas.new([interstellar, inception])

    expect(novedades.obtener.titulo).to eq('Inception')
  end
end
