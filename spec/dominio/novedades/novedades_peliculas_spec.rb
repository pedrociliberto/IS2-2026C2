require 'date'
require_relative '../../../dominio/novedades/novedades_peliculas'
require_relative '../../../dominio/contenido/pelicula'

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

  it 'deberia obtener las 10 peliculas cargadas mas recientemente si hay mas de 10' do
    cantidades_por_dia = { 8 => 5, 9 => 5, 10 => 3 }
    peliculas = cantidades_por_dia.flat_map do |dia, cantidad|
      (1..cantidad).map do |numero|
        Pelicula.new("PELI#{dia}#{numero}", "Pelicula #{dia}-#{numero}", 'Drama', 2010,
                     Date.new(2026, 11, dia))
      end
    end

    novedades = NovedadesPeliculas.new(peliculas).obtener
    cantidades_obtenidas = novedades.map { |novedad| novedad.fecha_carga.day }.tally

    expect(cantidades_obtenidas).to eq({ 10 => 3, 9 => 5, 8 => 2 })
  end

  it 'deberia lanzar SinNovedadesError si no hay peliculas' do
    expect { NovedadesPeliculas.new([]).obtener }.to raise_error(SinNovedadesError)
  end
end
