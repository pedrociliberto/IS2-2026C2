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

    expect(novedades.obtener.first.titulo).to eq('Inception')
  end

  it 'deberia obtener todas las peliculas si hay menos de 10' do
    peliculas = (1..4).map do |numero|
      Pelicula.new("PELI00#{numero}", "Pelicula #{numero}", 'Drama', 2010, Date.new(2026, 11, 10))
    end

    novedades = NovedadesPeliculas.new(peliculas)

    expect(novedades.obtener.size).to eq(4)
  end
end
