require 'date'
require_relative '../../../dominio/novedades/novedad_pelicula'
require_relative '../../../dominio/contenido/pelicula'

describe 'NovedadPelicula' do
  it 'deberia exponer el titulo y la fecha de carga de la pelicula' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                            Date.new(2026, 11, 10))

    novedad = NovedadPelicula.new(pelicula)

    expect(novedad).to have_attributes(titulo: 'Inception', fecha_carga: Date.new(2026, 11, 10))
  end

  it 'deberia no tener datos de episodio' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                            Date.new(2026, 11, 10))

    novedad = NovedadPelicula.new(pelicula)

    expect(novedad).to have_attributes(nombre_episodio: nil, episodio: nil, temporada: nil)
  end
end
