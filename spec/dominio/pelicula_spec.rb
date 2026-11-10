require_relative '../../dominio/pelicula'

describe 'Pelicula' do
  it 'deberia crearse con su identificador, título, género y año' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(pelicula).to have_attributes(identificador: 'PELI001', titulo: 'Inception',
                                        genero: 'Ciencia ficción', anio: 2010)
  end

  it 'deberia ser de tipo pelicula' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010)

    expect(pelicula.tipo).to eq('pelicula')
  end
end
